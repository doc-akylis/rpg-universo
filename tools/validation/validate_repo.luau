--!strict

--[=[
	Script de validacao de estrutura, configuracoes, arquivos proibidos e segredos.
	Executavel fora do Roblox Studio via Lune (`lune run tools/validation/validate_repo.luau`).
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

local IGNORED_SCAN_DIRS: { [string]: boolean } = {
	[".git"] = true,
	["build"] = true,
	["dist"] = true,
	["Packages"] = true,
	["ServerPackages"] = true,
	["DevPackages"] = true,
}

local FORBIDDEN_FILENAMES: { [string]: boolean } = {
	[".env"] = true,
	[".env.local"] = true,
	[".env.production"] = true,
	[".env.development"] = true,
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

local function scanDirectory(dirPath: string)
	local entries = fs.readDir(dirPath)
	for _, entryName in entries do
		local fullPath = if dirPath == "." then entryName else `{dirPath}/{entryName}`
		if fs.isDir(fullPath) then
			if not IGNORED_SCAN_DIRS[entryName] then
				scanDirectory(fullPath)
			end
		elseif fs.isFile(fullPath) then
			if FORBIDDEN_FILENAMES[entryName] then
				recordFailure(`Arquivo proibido presente no repositorio: {fullPath}`)
			end
			for _, ext in FORBIDDEN_EXTENSIONS do
				if endsWith(string.lower(entryName), ext) then
					recordFailure(`Extensao proibida presente no repositorio: {fullPath}`)
				end
			end

			-- Nao escanear este proprio arquivo de definicao de padroes de segredo
			if fullPath ~= "tools/validation/validate_repo.luau" then
				local ok, content = pcall(fs.readFile, fullPath)
				if ok and type(content) == "string" then
					for _, rule in SECRET_PATTERNS do
						if string.find(content, rule.pattern) ~= nil then
							recordFailure(`Possivel segredo ({rule.name}) detectado em: {fullPath}`)
						end
					end
				end
			end
		end
	end
end

checkStructure()
checkConfigFiles()
scanDirectory(".")

if #failures > 0 then
	stdio.ewrite(`\nValidacao falhou com {#failures} problema(s).\n`)
	process.exit(1)
end

stdio.write(
	"[OK] Estrutura, configuracoes, arquivos proibidos e verificacao de segredos aprovados.\n"
)
process.exit(0)
