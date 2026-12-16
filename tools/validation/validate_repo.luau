--!strict

--[=[
	Script de validacao de estrutura, configuracoes, arquivos proibidos e segredos.
	Executavel fora do Roblox Studio via Lune (`lune run tools/validation/validate_repo.luau`).
	Suporta modo isolado para testes de seguranca:
	`lune run tools/validation/validate_repo.luau -- --scan-dir <diretorio>`
]=]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local REQUIRED_DIRS: { string } = {
	".github/workflows",
	".vscode",
	"docs",
	"docs/decisions",
	"src/ReplicatedStorage/Shared",
	"src/ReplicatedStorage/Packages",
	"src/ReplicatedStorage/Config",
	"src/ServerScriptService/Core",
	"src/ServerScriptService/Character",
	"src/ServerScriptService/Personality",
	"src/ServerScriptService/NPC",
	"src/ServerScriptService/World",
	"src/ServerScriptService/Economy",
	"src/ServerScriptService/Combat",
	"src/ServerScriptService/Quest",
	"src/ServerScriptService/Dungeon",
	"src/ServerScriptService/Social",
	"src/ServerScriptService/Persistence",
	"src/ServerStorage",
	"src/StarterPlayer/StarterPlayerScripts",
	"assets/concepts",
	"assets/characters",
	"assets/environments",
	"assets/audio",
	"assets/animations",
	"assets/models",
	"assets/references",
	"tests/unit",
	"tests/integration",
	"tests/scenarios",
	"tools/blender",
	"tools/generation",
	"tools/validation",
}

local REQUIRED_FILES: { string } = {
	"default.project.json",
	"rokit.toml",
	"wally.toml",
	"selene.toml",
	".stylua.toml",
	".luaurc",
	".gitignore",
	".env.example",
	"README.md",
	"AGENTS.md",
	"GEMINI.md",
	".vscode/extensions.json",
	".vscode/settings.json",
	".github/workflows/validate.yml",
	".github/workflows/build.yml",
	"docs/GDD.md",
	"docs/DEVELOPMENT_ROADMAP.md",
	"docs/TECHNICAL_DESIGN.md",
	"docs/ARCHITECTURE.md",
	"docs/DEVELOPMENT_RULES.md",
	"docs/DEPENDENCIES.md",
	"docs/ASSET_PIPELINE.md",
	"docs/TEST_STRATEGY.md",
	"docs/SECURITY.md",
	"docs/decisions/README.md",
}

-- Exclusoes por caminho relativo exato a partir da raiz do repositorio.
-- Diretorios homonimos em outros caminhos (ex.: docs/Packages, src/Core/build) continuam sendo inspecionados.
local IGNORED_SCAN_PATHS: { [string]: boolean } = {
	[".git"] = true,
	["build"] = true,
	["dist"] = true,
	["Packages"] = true,
	["src/ReplicatedStorage/Packages"] = true,
	["ServerPackages"] = true,
	["DevPackages"] = true,
}

local FORBIDDEN_FILENAMES: { [string]: boolean } = {
	[".robloxrc"] = true,
	["credentials.json"] = true,
}

local FORBIDDEN_EXTENSIONS: { string } = {
	".pem",
	".key",
	".p12",
	".pfx",
	".jks",
	".cookie",
	".cookies",
	".secret",
	".secrets",
}

local SECRET_PATTERNS: { { name: string, pattern: string } } = {
	{ name = "Roblox session cookie header", pattern = "_|WARNING:%-DO%-NOT%-SHARE%-THIS%.%-%-" },
	{
		name = "GitHub classic PAT",
		pattern = "ghp_[%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w]",
	},
	{
		name = "GitHub fine-grained PAT",
		pattern = "github_pat_[%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_]",
	},
	{
		name = "AWS Access Key ID",
		pattern = "AKIA[0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z]",
	},
	{ name = "Private key PEM header", pattern = "%-%-%-%-%-BEGIN [A-Z ]*PRIVATE KEY%-%-%-%-%-" },
}

-- Referencias proibidas em codigo replicado ou do cliente (ARC-007 — separacao cliente/servidor).
local SERVER_ONLY_REFERENCE_PATTERNS: { { name: string, pattern: string } } = {
	{ name = "ServerScriptService", pattern = "ServerScriptService" },
	{ name = "ServerStorage", pattern = "ServerStorage" },
	{ name = "ServerOnlyData", pattern = "ServerOnlyData" },
	{ name = "ServerConfigDefinitions", pattern = "ServerConfigDefinitions" },
	{ name = "DataStoreService", pattern = "DataStoreService" },
	{ name = "MemoryStoreService", pattern = "MemoryStoreService" },
	{ name = "MessagingService", pattern = "MessagingService" },
	{ name = "TeleportService", pattern = "TeleportService" },
	{ name = "MarketplaceService.ProcessReceipt", pattern = "ProcessReceipt" },
}

local CLIENT_ONLY_REFERENCE_PATTERNS: { { name: string, pattern: string } } = {
	{ name = "StarterPlayerScripts", pattern = "StarterPlayerScripts" },
}

local failures: { string } = {}

local function recordFailure(message: string)
	table.insert(failures, message)
	stdio.ewrite(`[FAIL] {message}\n`)
end

local function endsWith(text: string, suffix: string): boolean
	if #suffix > #text then
		return false
	end
	return string.sub(text, #text - #suffix + 1) == suffix
end

local function startsWith(text: string, prefix: string): boolean
	if #prefix > #text then
		return false
	end
	return string.sub(text, 1, #prefix) == prefix
end

local function stripLuauComments(source: string): string
	-- Remove comentarios de bloco --[=[ ... ]=] e --[[ ... ]] e comentarios de linha -- ...
	local withoutBlock = string.gsub(source, "%-%-%[(=*)%[.-%]%1%]", "")
	return string.gsub(withoutBlock, "%-%-[^\r\n]*", "")
end

local function checkClientServerBoundary(relPath: string, content: string)
	if not endsWith(string.lower(relPath), ".luau") then
		return
	end
	local isReplicated = startsWith(relPath, "src/ReplicatedStorage/")
	local isClient = startsWith(relPath, "src/StarterPlayer/")
	if not isReplicated and not isClient then
		return
	end

	local codeOnly = stripLuauComments(content)
	for _, rule in SERVER_ONLY_REFERENCE_PATTERNS do
		if string.find(codeOnly, rule.pattern, 1, true) ~= nil then
			recordFailure(
				`Violacao de separacao cliente/servidor ({rule.name} referenciado fora do servidor) em: {relPath}`
			)
		end
	end

	if startsWith(relPath, "src/ReplicatedStorage/Shared/") then
		for _, rule in CLIENT_ONLY_REFERENCE_PATTERNS do
			if string.find(codeOnly, rule.pattern, 1, true) ~= nil then
				recordFailure(
					`Violacao de fronteira Shared ({rule.name} referenciado em Shared) em: {relPath}`
				)
			end
		end
	end
end

local function isForbiddenEnvFilename(entryName: string): boolean
	local lower = string.lower(entryName)
	if lower == ".env.example" then
		return false
	end
	if lower == ".env" then
		return true
	end
	return string.sub(lower, 1, 5) == ".env."
end

local function checkStructure()
	for _, dirPath in REQUIRED_DIRS do
		if not fs.isDir(dirPath) then
			recordFailure(`Diretorio obrigatorio ausente: {dirPath}`)
		end
	end

	for _, filePath in REQUIRED_FILES do
		if not fs.isFile(filePath) then
			recordFailure(`Arquivo obrigatorio ausente: {filePath}`)
		end
	end
end

local function checkConfigFiles()
	if fs.isFile("default.project.json") then
		local ok, err = pcall(function()
			local raw = fs.readFile("default.project.json")
			local parsed = serde.decode("json", raw)
			assert(type(parsed) == "table", "default.project.json deve ser um objeto JSON")
			assert(
				type(parsed.name) == "string" and #parsed.name > 0,
				"default.project.json sem campo 'name'"
			)
			assert(type(parsed.tree) == "table", "default.project.json sem campo 'tree'")
		end)
		if not ok then
			recordFailure(`default.project.json invalido: {tostring(err)}`)
		end
	end

	for _, tomlFile in { "rokit.toml", "wally.toml", "selene.toml", ".stylua.toml" } do
		if fs.isFile(tomlFile) then
			local ok, err = pcall(function()
				local raw = fs.readFile(tomlFile)
				local parsed = serde.decode("toml", raw)
				assert(type(parsed) == "table", `{tomlFile} deve ser uma tabela TOML`)
			end)
			if not ok then
				recordFailure(`{tomlFile} invalido: {tostring(err)}`)
			end
		end
	end

	if fs.isFile("wally.toml") then
		local wallyData = serde.decode("toml", fs.readFile("wally.toml"))
		for _, section in { "dependencies", "server-dependencies", "dev-dependencies" } do
			local deps = wallyData[section]
			if type(deps) == "table" then
				for alias, spec in deps do
					local lowerAlias = string.lower(tostring(alias))
					local lowerSpec = string.lower(tostring(spec))
					if lowerAlias == "knit" or string.find(lowerSpec, "/knit@", 1, true) ~= nil then
						recordFailure(
							`Dependencia proibida detectada em wally.toml [{section}]: {alias} = {spec}`
						)
					end
				end
			end
		end
	end
end

local function scanDirectory(baseRoot: string, relDir: string)
	local currentFsDir = if relDir == "" then baseRoot else `{baseRoot}/{relDir}`
	local entries = fs.readDir(currentFsDir)
	for _, entryName in entries do
		local relPath = if relDir == "" then entryName else `{relDir}/{entryName}`
		local fsPath = if baseRoot == "." then relPath else `{baseRoot}/{relPath}`

		if fs.isDir(fsPath) then
			if not IGNORED_SCAN_PATHS[relPath] then
				scanDirectory(baseRoot, relPath)
			end
		elseif fs.isFile(fsPath) then
			local lowerName = string.lower(entryName)
			if isForbiddenEnvFilename(entryName) or FORBIDDEN_FILENAMES[lowerName] then
				recordFailure(`Arquivo proibido presente no repositorio: {relPath}`)
			end
			for _, ext in FORBIDDEN_EXTENSIONS do
				if endsWith(lowerName, ext) then
					recordFailure(`Extensao proibida presente no repositorio: {relPath}`)
				end
			end

			-- Nao escanear este proprio arquivo de definicao de padroes de segredo
			if relPath ~= "tools/validation/validate_repo.luau" then
				local ok, content = pcall(fs.readFile, fsPath)
				if ok and type(content) == "string" then
					for _, rule in SECRET_PATTERNS do
						if string.find(content, rule.pattern) ~= nil then
							recordFailure(`Possivel segredo ({rule.name}) detectado em: {relPath}`)
						end
					end
					checkClientServerBoundary(relPath, content)
				end
			end
		end
	end
end

local scanOnlyDir: string? = nil
local args = process.args
for idx = 1, #args do
	if args[idx] == "--scan-dir" then
		scanOnlyDir = args[idx + 1]
		if scanOnlyDir == nil or scanOnlyDir == "" then
			recordFailure("Parametro --scan-dir exige um caminho de diretorio valido.")
		end
		break
	end
end

if scanOnlyDir ~= nil then
	if not fs.isDir(scanOnlyDir) then
		recordFailure(`Diretorio informado em --scan-dir nao existe: {scanOnlyDir}`)
	else
		scanDirectory(scanOnlyDir, "")
	end
else
	checkStructure()
	checkConfigFiles()
	scanDirectory(".", "")
end

if #failures > 0 then
	stdio.ewrite(`\nValidacao falhou com {#failures} problema(s).\n`)
	process.exit(1)
end

stdio.write(
	"[OK] Estrutura, configuracoes, arquivos proibidos e verificacao de segredos aprovados.\n"
)
process.exit(0)
