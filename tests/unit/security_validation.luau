--!strict

--[=[
	Testes controlados de seguranca para `tools/validation/validate_repo.luau`.
	Executavel fora do Roblox Studio via Lune (`lune run tests/unit/security_validation.luau`).
	Utiliza exclusivamente fixtures temporarias isoladas e dados sinteticos/ficticios.
]=]

local fs = require("@lune/fs")
local process = require("@lune/process")
local stdio = require("@lune/stdio")

local TMP_BASE = "build/_security_validation_fixtures"
local passed = 0
local failed = 0

local function cleanupDir(dirPath: string)
	if fs.isDir(dirPath) then
		pcall(fs.removeDir, dirPath)
	end
end

local function writeFixtureFile(rootDir: string, relPath: string, content: string)
	local parts = string.split(relPath, "/")
	local current = rootDir
	for i = 1, #parts - 1 do
		current = `{current}/{parts[i]}`
		if not fs.isDir(current) then
			fs.writeDir(current)
		end
	end
	fs.writeFile(`{rootDir}/{relPath}`, content)
end

local function runValidatorOnFixture(
	fixtureDir: string
): { ok: boolean, stdout: string, stderr: string }
	local result = process.exec("lune", {
		"run",
		"tools/validation/validate_repo.luau",
		"--",
		"--scan-dir",
		fixtureDir,
	})
	return {
		ok = result.ok,
		stdout = result.stdout,
		stderr = result.stderr,
	}
end

local function runTest(name: string, fn: (fixtureDir: string) -> ())
	local safeSlug = string.gsub(string.lower(name), "[^%w]+", "_")
	local fixtureDir = `{TMP_BASE}/{safeSlug}`
	cleanupDir(fixtureDir)
	fs.writeDir(fixtureDir)

	local ok, err = pcall(fn, fixtureDir)
	cleanupDir(fixtureDir)

	if ok then
		passed += 1
		stdio.write(`[PASS] {name}\n`)
	else
		failed += 1
		stdio.ewrite(`[FAIL] {name}: {tostring(err)}\n`)
	end
end

-- Garante que o diretorio base temporario exista dentro de build/ (ignorado no .gitignore)
if not fs.isDir("build") then
	fs.writeDir("build")
end
cleanupDir(TMP_BASE)
fs.writeDir(TMP_BASE)

runTest(".env.example sem credenciais reais e permitido", function(fixtureDir)
	writeFixtureFile(
		fixtureDir,
		".env.example",
		"ROBLOX_UNIVERSE_ID=\nROBLOX_OPEN_CLOUD_API_KEY=\n"
	)
	local res = runValidatorOnFixture(fixtureDir)
	assert(res.ok, `Esperado sucesso para .env.example limpo, mas falhou: {res.stderr}`)
end)

runTest(".env.example contendo segredo sintetico e bloqueado", function(fixtureDir)
	local fakePat = "ghp_" .. string.rep("A", 24)
	writeFixtureFile(fixtureDir, ".env.example", `GITHUB_TOKEN={fakePat}\n`)
	local res = runValidatorOnFixture(fixtureDir)
	assert(not res.ok, "Esperado bloqueio para .env.example contendo segredo sintetico")
	assert(
		string.find(res.stderr, "GitHub classic PAT", 1, true) ~= nil,
		`Saida esperada com 'GitHub classic PAT', obtido: {res.stderr}`
	)
end)

runTest(
	"Variantes proibidas de .env (.env, .env.local, .env.staging, .env.custom) sao bloqueadas",
	function(fixtureDir)
		for _, envFile in { ".env", ".env.local", ".env.staging", ".env.test", ".env.custom" } do
			writeFixtureFile(fixtureDir, envFile, "PLACEHOLDER=1\n")
		end
		local res = runValidatorOnFixture(fixtureDir)
		assert(not res.ok, "Esperado bloqueio para variantes proibidas de .env")
		for _, envFile in { ".env", ".env.local", ".env.staging", ".env.test", ".env.custom" } do
			assert(
				string.find(
					res.stderr,
					`Arquivo proibido presente no repositorio: {envFile}`,
					1,
					true
				) ~= nil,
				`Esperado alerta para {envFile}, obtido: {res.stderr}`
			)
		end
	end
)

runTest("Extensoes sensiveis e nomes proibidos continuam bloqueados", function(fixtureDir)
	writeFixtureFile(fixtureDir, "certs/server.pem", "dummy\n")
	writeFixtureFile(fixtureDir, "secrets/private.key", "dummy\n")
	writeFixtureFile(fixtureDir, "session.cookie", "dummy\n")
	writeFixtureFile(fixtureDir, "credentials.json", "{}\n")
	writeFixtureFile(fixtureDir, ".robloxrc", "{}\n")
	local res = runValidatorOnFixture(fixtureDir)
	assert(not res.ok, "Esperado bloqueio para extensoes sensiveis e nomes proibidos")
	assert(string.find(res.stderr, "certs/server.pem", 1, true) ~= nil, "server.pem nao detectado")
	assert(
		string.find(res.stderr, "secrets/private.key", 1, true) ~= nil,
		"private.key nao detectado"
	)
	assert(
		string.find(res.stderr, "session.cookie", 1, true) ~= nil,
		"session.cookie nao detectado"
	)
	assert(
		string.find(res.stderr, "credentials.json", 1, true) ~= nil,
		"credentials.json nao detectado"
	)
	assert(string.find(res.stderr, ".robloxrc", 1, true) ~= nil, ".robloxrc nao detectado")
end)

runTest("Diretorios homonimos fora dos caminhos autorizados sao inspecionados", function(fixtureDir)
	-- Caminho autorizado na raiz (build/) e em src/ReplicatedStorage/Packages/ deve ser ignorado
	writeFixtureFile(fixtureDir, "build/descartavel.secret", "ignorado\n")
	writeFixtureFile(fixtureDir, "src/ReplicatedStorage/Packages/dep.luau", "return {}\n")
	-- Diretorios homonimos fora dos caminhos autorizados DEVEM ser inspecionados
	writeFixtureFile(fixtureDir, "docs/Packages/.env.staging", "LEAK=1\n")
	writeFixtureFile(fixtureDir, "src/ServerScriptService/Core/build/leak.key", "dummy\n")

	local res = runValidatorOnFixture(fixtureDir)
	assert(
		not res.ok,
		"Esperado bloqueio para arquivos sensiveis em diretorios homonimos nao autorizados"
	)
	assert(
		string.find(res.stderr, "docs/Packages/.env.staging", 1, true) ~= nil,
		`docs/Packages/.env.staging nao detectado: {res.stderr}`
	)
	assert(
		string.find(res.stderr, "src/ServerScriptService/Core/build/leak.key", 1, true) ~= nil,
		`src/ServerScriptService/Core/build/leak.key nao detectado: {res.stderr}`
	)
	assert(
		string.find(res.stderr, "build/descartavel.secret", 1, true) == nil,
		"build/ na raiz nao deveria disparar alerta"
	)
end)

runTest("Todos os padroes sinteticos de segredo suportados sao detectados", function(fixtureDir)
	local fakeCookie = "_|WARNING:" .. "-DO-NOT-SHARE-THIS.--fake"
	local fakeClassicPat = "ghp_" .. string.rep("B", 22)
	local fakeFinePat = "github_pat_" .. string.rep("C", 24)
	local fakeAws = "AKIA" .. string.rep("9", 16)
	local fakePem = "-----BEGIN " .. "RSA PRIVATE KEY-----"

	writeFixtureFile(fixtureDir, "a_cookie.txt", fakeCookie)
	writeFixtureFile(fixtureDir, "b_classic.txt", fakeClassicPat)
	writeFixtureFile(fixtureDir, "c_fine.txt", fakeFinePat)
	writeFixtureFile(fixtureDir, "d_aws.txt", fakeAws)
	writeFixtureFile(fixtureDir, "e_pem.txt", fakePem)

	local res = runValidatorOnFixture(fixtureDir)
	assert(not res.ok, "Esperado bloqueio para padroes sinteticos de segredo")
	for _, expectedLabel in
		{
			"Roblox session cookie header",
			"GitHub classic PAT",
			"GitHub fine-grained PAT",
			"AWS Access Key ID",
			"Private key PEM header",
		}
	do
		assert(
			string.find(res.stderr, expectedLabel, 1, true) ~= nil,
			`Padrao '{expectedLabel}' nao foi detectado: {res.stderr}`
		)
	end
end)

runTest(
	"Arquivos legitimos de documentacao e configuracao nao geram falso positivo",
	function(fixtureDir)
		writeFixtureFile(fixtureDir, ".env.example", "ROBLOX_UNIVERSE_ID=\n")
		writeFixtureFile(fixtureDir, ".luaurc", '{"languageMode": "strict"}\n')
		writeFixtureFile(fixtureDir, "README.md", "# Projeto RPG Universo\n")
		writeFixtureFile(fixtureDir, "docs/ENVIRONMENT_SETUP_REPORT.md", "Relatorio de ambiente.\n")
		writeFixtureFile(
			fixtureDir,
			"src/ReplicatedStorage/Config/ProjectInfo.luau",
			"return { Name = 'rpg-universo' }\n"
		)

		local res = runValidatorOnFixture(fixtureDir)
		assert(res.ok, `Falso positivo detectado em arquivos legitimos: {res.stderr}`)
	end
)

cleanupDir(TMP_BASE)

stdio.write(`\nResumo testes de seguranca (Lune): {passed} passaram, {failed} falharam.\n`)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
