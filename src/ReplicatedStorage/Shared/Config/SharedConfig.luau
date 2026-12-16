--!strict

--[=[
	Contratos e parametros publicos compartilhados de configuracao (ARC-005 — Configuracao).

	Modulo proprietario: `ReplicatedStorage/Shared/Config/SharedConfig`.

	Responsabilidades:
	- Definir tipos publicos (`export type`) de ambientes (`Development`, `Test`, `Production`),
	  definicoes de feature flags e snapshot publico compartilhavel.
	- Centralizar exclusivamente metadados e parametros publicos nao sensiveis que podem ser
	  lidos tanto pelo servidor quanto pelo cliente.
	- Fornecer utilitarios puros de validacao (`IsValidEnvironment`, `ValidateFeatureFlagName`,
	  `ValidateFeatureFlagDefinition`), consulta clara de feature flags (`IsFeatureEnabled`) e
	  protecao contra mutacao acidental (`DeepFreezeCopy`).

	Fronteira de seguranca:
	- Este modulo reside em `ReplicatedStorage/Shared/Config` e e replicado ao cliente.
	- NUNCA deve conter segredos, credenciais, listas de administradores, PlaceIds internos
	  de teste ou parametros exclusivos do servidor (que residem em `ServerStorage/ServerOnlyData`
	  e `ServerScriptService/Core`).
]=]

export type EnvironmentName = "Development" | "Test" | "Production"

export type FeatureFlagScope = "Shared" | "ServerOnly"

export type EnvironmentBooleanMap = {
	Development: boolean,
	Test: boolean,
	Production: boolean,
}

export type FeatureFlagDefinition = {
	Name: string,
	Scope: FeatureFlagScope,
	Description: string,
	DefaultByEnvironment: EnvironmentBooleanMap,
}

export type SharedParameters = {
	ProjectName: string,
	Runtime: string,
	RemotesFolderName: string,
	SupportedLocales: { string },
}

export type SharedConfigSnapshot = {
	Environment: EnvironmentName,
	Parameters: SharedParameters,
	FeatureFlags: { [string]: boolean },
}

type UnknownTable = { [unknown]: unknown }

local VALID_ENVIRONMENTS: { [string]: boolean } = table.freeze({
	Development = true,
	Test = true,
	Production = true,
})

local VALID_SCOPES: { [string]: boolean } = table.freeze({
	Shared = true,
	ServerOnly = true,
})

local function deepCloneValue(
	value: unknown,
	visited: { [UnknownTable]: UnknownTable },
	createdTables: { UnknownTable }
): unknown
	if type(value) ~= "table" then
		return value
	end

	local sourceTable = value :: UnknownTable
	local existingCopy = visited[sourceTable]
	if existingCopy ~= nil then
		return existingCopy
	end

	local copy: UnknownTable = {}
	visited[sourceTable] = copy
	table.insert(createdTables, copy)

	for key, entryValue in sourceTable do
		local clonedKey = deepCloneValue(key, visited, createdTables)
		local clonedValue = deepCloneValue(entryValue, visited, createdTables)
		copy[clonedKey] = clonedValue
	end

	return copy
end

local function deepFreezeCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end

	local visited: { [UnknownTable]: UnknownTable } = {}
	local createdTables: { UnknownTable } = {}
	local cloned = deepCloneValue(value, visited, createdTables)

	for _, createdTable in createdTables do
		table.freeze(createdTable)
	end

	return cloned :: T
end

local function isNonEmptyString(value: unknown): boolean
	if type(value) ~= "string" then
		return false
	end
	return string.match(value, "%S") ~= nil
end

local SharedConfig = {}

SharedConfig.ENVIRONMENTS = table.freeze({
	Development = "Development" :: EnvironmentName,
	Test = "Test" :: EnvironmentName,
	Production = "Production" :: EnvironmentName,
})

-- Parametros publicos e nao sensiveis da fundacao arquitetural (alinhados a DEC-020 / ADR 0021).
SharedConfig.DEFAULT_PARAMETERS = deepFreezeCopy({
	ProjectName = "rpg-universo",
	Runtime = "Roblox-Luau",
	RemotesFolderName = "Remotes",
	SupportedLocales = { "pt-BR", "en", "es" },
}) :: SharedParameters

-- Definicoes de feature flags explicitamente marcadas como `Shared` (nao sensiveis).
SharedConfig.SHARED_FEATURE_FLAGS = deepFreezeCopy({
	ShowClientNetworkDebug = {
		Name = "ShowClientNetworkDebug",
		Scope = "Shared" :: FeatureFlagScope,
		Description = "Habilita feedback detalhado de depuracao local de rede no cliente somente em Development.",
		DefaultByEnvironment = {
			Development = true,
			Test = false,
			Production = false,
		},
	},
}) :: { [string]: FeatureFlagDefinition }

function SharedConfig.DeepFreezeCopy<T>(value: T): T
	return deepFreezeCopy(value)
end

function SharedConfig.IsValidEnvironment(value: unknown): boolean
	return type(value) == "string" and VALID_ENVIRONMENTS[value] == true
end

function SharedConfig.IsValidScope(value: unknown): boolean
	return type(value) == "string" and VALID_SCOPES[value] == true
end

function SharedConfig.ValidateFeatureFlagName(name: unknown): boolean
	if type(name) ~= "string" or #name == 0 or #name > 64 then
		return false
	end
	return string.match(name, "^[%a][%w_%-%.]*$") ~= nil
end

function SharedConfig.ValidateFeatureFlagDefinition(definition: unknown): (boolean, string?)
	if type(definition) ~= "table" then
		return false, "Definicao de feature flag deve ser uma tabela."
	end

	local candidate = definition :: UnknownTable
	if not SharedConfig.ValidateFeatureFlagName(candidate.Name) then
		return false,
			"Campo 'Name' da feature flag deve ser identificador valido [A-Za-z][A-Za-z0-9_.-]* (max 64 chars)."
	end

	if not SharedConfig.IsValidScope(candidate.Scope) then
		return false, "Campo 'Scope' da feature flag deve ser 'Shared' ou 'ServerOnly'."
	end

	if not isNonEmptyString(candidate.Description) then
		return false, "Campo 'Description' da feature flag deve ser uma string nao vazia."
	end

	if type(candidate.DefaultByEnvironment) ~= "table" then
		return false, "Campo 'DefaultByEnvironment' da feature flag deve ser uma tabela."
	end

	local defaults = candidate.DefaultByEnvironment :: UnknownTable
	for _, envName in { "Development", "Test", "Production" } do
		if type(defaults[envName]) ~= "boolean" then
			return false,
				`Valor padrao para ambiente '{envName}' na feature flag '{candidate.Name :: string}' deve ser booleano.`
		end
	end

	return true, nil
end

function SharedConfig.BuildPublicSnapshot(
	environment: EnvironmentName,
	sharedFlagValues: { [string]: boolean }?,
	parameterOverrides: { RemotesFolderName: string? }?
): SharedConfigSnapshot
	if not SharedConfig.IsValidEnvironment(environment) then
		error(`[SharedConfig] Ambiente invalido para snapshot publico: '{tostring(environment)}'.`)
	end

	local remotesFolderName = SharedConfig.DEFAULT_PARAMETERS.RemotesFolderName
	if parameterOverrides ~= nil and parameterOverrides.RemotesFolderName ~= nil then
		if not isNonEmptyString(parameterOverrides.RemotesFolderName) then
			error("[SharedConfig] 'RemotesFolderName' deve ser uma string nao vazia.")
		end
		remotesFolderName = parameterOverrides.RemotesFolderName
	end

	local resolvedFlags: { [string]: boolean } = {}
	for flagName, definition in SharedConfig.SHARED_FEATURE_FLAGS do
		if definition.Scope == "Shared" then
			local defaultValue = (definition.DefaultByEnvironment :: { [string]: boolean })[environment]
			resolvedFlags[flagName] = defaultValue
		end
	end

	if sharedFlagValues ~= nil then
		for flagName, flagValue in sharedFlagValues do
			local definition = SharedConfig.SHARED_FEATURE_FLAGS[flagName]
			if
				definition ~= nil
				and definition.Scope == "Shared"
				and type(flagValue) == "boolean"
			then
				resolvedFlags[flagName] = flagValue
			end
		end
	end

	return deepFreezeCopy({
		Environment = environment,
		Parameters = {
			ProjectName = SharedConfig.DEFAULT_PARAMETERS.ProjectName,
			Runtime = SharedConfig.DEFAULT_PARAMETERS.Runtime,
			RemotesFolderName = remotesFolderName,
			SupportedLocales = SharedConfig.DEFAULT_PARAMETERS.SupportedLocales,
		},
		FeatureFlags = resolvedFlags,
	})
end

function SharedConfig.IsFeatureEnabled(snapshot: SharedConfigSnapshot, flagName: string): boolean
	if type(snapshot) ~= "table" or type(snapshot.FeatureFlags) ~= "table" then
		return false
	end
	if not SharedConfig.ValidateFeatureFlagName(flagName) then
		return false
	end
	return snapshot.FeatureFlags[flagName] == true
end

return table.freeze(SharedConfig)
