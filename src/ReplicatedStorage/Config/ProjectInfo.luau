--!strict

--[=[
	Metadados minimos de infraestrutura do projeto (Fase 0).
	Nao contem mecanicas de gameplay.
]=]

export type ProjectInfoType = {
	NAME: string,
	PHASE: string,
	RUNTIME: string,
}

local ProjectInfo: ProjectInfoType = table.freeze({
	NAME = "rpg-universo",
	PHASE = "phase-0-environment-setup",
	RUNTIME = "Roblox-Luau",
})

return ProjectInfo
