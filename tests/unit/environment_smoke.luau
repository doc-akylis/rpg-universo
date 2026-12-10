--!strict

--[=[
	Teste smoke minimo de infraestrutura executavel fora do Roblox Studio via Lune.
	Comando: `lune run tests/unit/environment_smoke.luau`
]=]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local ProjectInfo = require("../../src/ReplicatedStorage/Config/ProjectInfo")

local passed = 0
local failed = 0

local function testCase(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		stdio.write(`[PASS] {name}\n`)
	else
		failed += 1
		stdio.ewrite(`[FAIL] {name}: {tostring(err)}\n`)
	end
end

testCase("ProjectInfo exporta metadados congelados e tipados", function()
	assert(ProjectInfo.NAME == "rpg-universo", "NAME inesperado")
	assert(ProjectInfo.PHASE == "phase-0-environment-setup", "PHASE inesperado")
	assert(table.isfrozen(ProjectInfo), "ProjectInfo deve estar congelado com table.freeze")
end)

testCase("default.project.json declara arvore DataModel e caminhos existentes", function()
	local raw = fs.readFile("default.project.json")
	local project = serde.decode("json", raw)
	assert(project.name == "rpg-universo", "Nome do projeto Rojo incorreto")
	assert(project.tree["$className"] == "DataModel", "Raiz da arvore deve ser DataModel")

	local rep = project.tree.ReplicatedStorage
	assert(rep ~= nil, "ReplicatedStorage ausente")
	assert(fs.isDir(rep.Shared["$path"]), "Caminho ReplicatedStorage.Shared ausente")
	assert(fs.isDir(rep.Packages["$path"]), "Caminho ReplicatedStorage.Packages ausente")
	assert(fs.isDir(rep.Config["$path"]), "Caminho ReplicatedStorage.Config ausente")

	assert(
		fs.isDir(project.tree.ServerScriptService["$path"]),
		"Caminho ServerScriptService ausente"
	)
	assert(fs.isDir(project.tree.ServerStorage["$path"]), "Caminho ServerStorage ausente")
	assert(
		fs.isDir(project.tree.StarterPlayer.StarterPlayerScripts["$path"]),
		"Caminho StarterPlayerScripts ausente"
	)
end)

testCase("rokit.toml fixa todas as ferramentas obrigatorias", function()
	local rokit = serde.decode("toml", fs.readFile("rokit.toml"))
	assert(type(rokit.tools) == "table", "Secao [tools] ausente em rokit.toml")
	for _, toolName in { "rojo", "wally", "stylua", "selene", "lune" } do
		local spec = rokit.tools[toolName]
		assert(
			type(spec) == "string" and string.find(spec, "@", 1, true) ~= nil,
			`Ferramenta sem versao fixada: {toolName}`
		)
	end
end)

testCase("wally.toml valido e sem Knit ou dependencias de gameplay na Fase 0", function()
	local wally = serde.decode("toml", fs.readFile("wally.toml"))
	assert(type(wally.package) == "table", "Secao [package] ausente em wally.toml")
	assert(
		wally.package.registry == "https://github.com/UpliftGames/wally-index",
		"Registry Wally invalido"
	)
	assert(
		wally.dependencies == nil or next(wally.dependencies) == nil,
		"Fase 0 nao deve ter dependencias de gameplay"
	)
end)

stdio.write(`\nResumo smoke tests (Lune): {passed} passaram, {failed} falharam.\n`)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
