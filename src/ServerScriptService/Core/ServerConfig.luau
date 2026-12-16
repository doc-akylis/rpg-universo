--!strict

--[=[
	Gerenciador central de configuracao por ambiente e feature flags do servidor
	(ARC-005 — Configuracao).

	Modulo proprietario: `ServerScriptService/Core/ServerConfig`.

	Responsabilidades:
	- Resolver o ambiente ativo (`Development`, `Test`, `Production`) com politica fail-safe:
	  - Studio (`IsStudio == true`) resolve para `Development` (permitindo override explicito apenas
	    quando expressamente habilitado para testes controlados).
	  - Servidor publicado (`IsStudio == false`) resolve para `Test` somente se `PlaceId` constar
	    em `PlaceMappings.TestPlaceIds`; qualquer outro servidor publicado resolve para `Production`.
	- Validar todas as definicoes de perfis, feature flags e overrides sem permitir vazamento de
	  padroes literais de segredos nem mutacao acidental.
	- Expor consulta clara e imutavel (`table.freeze` profundo) para parametros centralizados e
	  feature flags (`GetEnvironment`, `GetSnapshot`, `GetSection`, `GetValue`, `IsFeatureEnabled`,
	  `GetFeatureFlagState`, `GetAllFeatureFlags`).
	- Produzir snapshot publico estritamente filtrado (`GetPublicConfig`) contendo apenas dados
	  compartilhaveis (`Scope == "Shared"`), mantendo segredos e parametros server-only fora de
	  `ReplicatedStorage`.

	Fronteira de seguranca:
	- Nunca depende de estado global (`_G`/`shared`).
	- Nunca aceita overrides de ambiente vindos do cliente.
	- Em servidor publicado (`IsStudio == false`), `ExplicitEnvironment` e bloqueado por padrao
	  para evitar downgrade acidental de `Production` para `Development`.
]=]

export type EnvironmentName = "Development" | "Test" | "Production"

export type FeatureFlagScope = "Shared" | "ServerOnly"

export type LogLevelName = "Debug" | "Info" | "Warn" | "Error" | "Critical"

export type FeatureFlagDefinition = {
	Name: string,
	Scope: FeatureFlagScope,
	Description: string,
	DefaultByEnvironment: {
		Development: boolean,
		Test: boolean,
		Production: boolean,
	},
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

export type SharedConfigApi = {
	DeepFreezeCopy: <T>(value: T) -> T,
	IsValidEnvironment: (value: unknown) -> boolean,
	IsValidScope: (value: unknown) -> boolean,
	ValidateFeatureFlagName: (name: unknown) -> boolean,
	ValidateFeatureFlagDefinition: (definition: unknown) -> (boolean, string?),
	BuildPublicSnapshot: (
		environment: EnvironmentName,
		sharedFlagValues: { [string]: boolean }?,
		parameterOverrides: { RemotesFolderName: string? }?
	) -> SharedConfigSnapshot,
	IsFeatureEnabled: (snapshot: SharedConfigSnapshot, flagName: string) -> boolean,
}

export type LoggingEnvironmentSettings = {
	MinLevel: LogLevelName,
	MaxBufferEntries: number,
	MaxMessageLength: number,
	MaxContextDepth: number,
	MaxContextKeys: number,
	IncludeTimestamps: boolean,
	MirrorToRobloxOutput: boolean,
}

export type DiagnosticsEnvironmentSettings = {
	AllowDevTools: boolean,
	AllowTraceRecording: boolean,
	MaxRecentTraces: number,
}

export type SecurityEnvironmentSettings = {
	DefaultDenySensitiveOperations: boolean,
	AllowStudioImplicitDevRole: boolean,
	AuditAllSensitiveOperations: boolean,
	AuditDeniedAccess: boolean,
	AuditSecurityViolations: boolean,
	AdminUserIds: { number },
	ModeratorUserIds: { number },
	DeveloperUserIds: { number },
}

export type NetworkingEnvironmentSettings = {
	RemotesFolderName: string,
	TraceIncomingRequests: boolean,
}

export type ServerEnvironmentProfile = {
	Logging: LoggingEnvironmentSettings,
	Diagnostics: DiagnosticsEnvironmentSettings,
	Security: SecurityEnvironmentSettings,
	Networking: NetworkingEnvironmentSettings,
}

export type PlaceMappings = {
	TestPlaceIds: { [number]: boolean },
	ProductionPlaceIds: { [number]: boolean },
}

export type ServerConfigDefinitions = {
	PlaceMappings: PlaceMappings,
	Environments: {
		Development: ServerEnvironmentProfile,
		Test: ServerEnvironmentProfile,
		Production: ServerEnvironmentProfile,
	},
	FeatureFlags: { [string]: FeatureFlagDefinition },
}

export type ConfigErrorCode =
	"INVALID_DEFINITIONS"
	| "INVALID_ENVIRONMENT"
	| "INVALID_OVERRIDE"
	| "INVALID_FEATURE_FLAG"
	| "UNKNOWN_FEATURE_FLAG"
	| "INVALID_PATH"
	| "SECRET_PATTERN_DETECTED"

export type ConfigError = {
	Code: ConfigErrorCode,
	Message: string,
	Detail: string?,
}

export type RuntimeEnvironmentInput = {
	IsStudio: boolean,
	PlaceId: number?,
}

export type ServerConfigOptions = {
	Runtime: RuntimeEnvironmentInput?,
	-- Override explicito para testes controlados; bloqueado em servidor live sem AllowExplicitOverride.
	ExplicitEnvironment: EnvironmentName?,
	AllowExplicitOverride: boolean?,
	-- Overrides controlados de feature flags ja declaradas nas definicoes.
	FeatureFlagOverrides: { [string]: boolean }?,
	-- Overrides parciais controlados de parametros do ambiente resolvido (validados e congelados).
	SectionOverrides: {
		Logging: { [string]: unknown }?,
		Diagnostics: { [string]: unknown }?,
		Security: { [string]: unknown }?,
		Networking: { [string]: unknown }?,
	}?,
}

export type ServerConfigSnapshot = {
	Environment: EnvironmentName,
	IsStudio: boolean,
	PlaceId: number,
	Logging: LoggingEnvironmentSettings,
	Diagnostics: DiagnosticsEnvironmentSettings,
	Security: SecurityEnvironmentSettings,
	Networking: NetworkingEnvironmentSettings,
	FeatureFlags: { [string]: boolean },
	Shared: SharedConfigSnapshot,
}

type UnknownTable = { [unknown]: unknown }

type ServerConfigFields = {
	_sharedConfig: SharedConfigApi,
	_environment: EnvironmentName,
	_isStudio: boolean,
	_placeId: number,
	_snapshot: ServerConfigSnapshot,
	_publicSnapshot: SharedConfigSnapshot,
	_flagDefinitions: { [string]: FeatureFlagDefinition },
}

local ConfigMethods = {}
ConfigMethods.__index = ConfigMethods

type InternalServerConfig = typeof(setmetatable({} :: ServerConfigFields, ConfigMethods))

export type ServerConfigInstance = InternalServerConfig

local ServerConfig = {}

local VALID_LOG_LEVELS: { [string]: boolean } = table.freeze({
	Debug = true,
	Info = true,
	Warn = true,
	Error = true,
	Critical = true,
})

local SECRET_LITERAL_PATTERNS: { { Name: string, Pattern: string } } = table.freeze({
	table.freeze({
		Name = "Roblox session cookie header",
		Pattern = "_|WARNING:%-DO%-NOT%-SHARE%-THIS%.%-%-",
	}),
	table.freeze({
		Name = "GitHub classic PAT",
		Pattern = "ghp_[%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w]",
	}),
	table.freeze({
		Name = "GitHub fine-grained PAT",
		Pattern = "github_pat_[%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_]",
	}),
	table.freeze({
		Name = "AWS Access Key ID",
		Pattern = "AKIA[0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z]",
	}),
	table.freeze({
		Name = "Private key PEM header",
		Pattern = "%-%-%-%-%-BEGIN [A-Z ]*PRIVATE KEY%-%-%-%-%-",
	}),
})

local function createError(code: ConfigErrorCode, message: string, detail: string?): ConfigError
	return table.freeze({
		Code = code,
		Message = message,
		Detail = detail,
	})
end

function ServerConfig.FormatError(configError: ConfigError): string
	local base = `[ServerConfig][{configError.Code}] {configError.Message}`
	if configError.Detail ~= nil and configError.Detail ~= "" then
		return `{base} | Detalhe: {configError.Detail}`
	end
	return base
end

local function isFiniteNumber(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isInteger(value: unknown): boolean
	if not isFiniteNumber(value) then
		return false
	end
	local num = value :: number
	return math.floor(num) == num
end

local function isNonEmptyString(value: unknown): boolean
	if type(value) ~= "string" then
		return false
	end
	return string.match(value, "%S") ~= nil
end

local function scanForSecretPatterns(
	value: unknown,
	path: string,
	visited: { [UnknownTable]: boolean }
): ConfigError?
	local valueType = type(value)
	if valueType == "string" then
		local str = value :: string
		for _, rule in SECRET_LITERAL_PATTERNS do
			if string.find(str, rule.Pattern) ~= nil then
				return createError(
					"SECRET_PATTERN_DETECTED",
					`Possivel segredo literal ({rule.Name}) detectado na configuracao em '{path}'.`,
					"Segredos nunca podem ser inseridos em modulos de configuracao."
				)
			end
		end
		return nil
	elseif valueType == "table" then
		local tbl = value :: UnknownTable
		if visited[tbl] then
			return nil
		end
		visited[tbl] = true
		for key, entry in tbl do
			local keyErr = scanForSecretPatterns(key, `{path}[key]`, visited)
			if keyErr ~= nil then
				return keyErr
			end
			local entryPath = if type(key) == "string" then `{path}.{key}` else `{path}[]`
			local valErr = scanForSecretPatterns(entry, entryPath, visited)
			if valErr ~= nil then
				return valErr
			end
		end
	end
	return nil
end

local function validateUserIdList(value: unknown, fieldPath: string): ConfigError?
	if type(value) ~= "table" then
		return createError(
			"INVALID_DEFINITIONS",
			`Campo '{fieldPath}' deve ser uma lista de UserIds inteiros positivos.`,
			`tipo recebido: {type(value)}`
		)
	end
	local list = value :: UnknownTable
	local count = 0
	for key, entry in list do
		count += 1
		if not isInteger(key) or (key :: number) < 1 then
			return createError(
				"INVALID_DEFINITIONS",
				`Lista '{fieldPath}' deve conter apenas indices inteiros sequenciais.`,
				nil
			)
		end
		if not isInteger(entry) or (entry :: number) <= 0 then
			return createError(
				"INVALID_DEFINITIONS",
				`Entrada invalida em '{fieldPath}': UserId deve ser inteiro > 0.`,
				`valor recebido: {tostring(entry)}`
			)
		end
	end
	if count ~= #(value :: { number }) then
		return createError(
			"INVALID_DEFINITIONS",
			`Lista '{fieldPath}' nao pode possuir buracos de indice.`,
			nil
		)
	end
	return nil
end

local function validateProfile(profile: unknown, envName: string): ConfigError?
	if type(profile) ~= "table" then
		return createError(
			"INVALID_DEFINITIONS",
			`Perfil de ambiente '{envName}' deve ser uma tabela.`,
			`tipo recebido: {type(profile)}`
		)
	end
	local candidate = profile :: UnknownTable

	-- Logging
	if type(candidate.Logging) ~= "table" then
		return createError(
			"INVALID_DEFINITIONS",
			`Secao 'Logging' ausente ou invalida no ambiente '{envName}'.`,
			nil
		)
	end
	local logging = candidate.Logging :: UnknownTable
	if type(logging.MinLevel) ~= "string" or not VALID_LOG_LEVELS[logging.MinLevel] then
		return createError(
			"INVALID_DEFINITIONS",
			`Logging.MinLevel invalido no ambiente '{envName}'.`,
			`valor recebido: {tostring(logging.MinLevel)}`
		)
	end
	for _, intField in
		{
			{ Name = "MaxBufferEntries", Min = 0 },
			{ Name = "MaxMessageLength", Min = 64 },
			{ Name = "MaxContextDepth", Min = 1 },
			{ Name = "MaxContextKeys", Min = 1 },
		}
	do
		local rawVal = logging[intField.Name]
		if not isInteger(rawVal) or (rawVal :: number) < intField.Min then
			return createError(
				"INVALID_DEFINITIONS",
				`Logging.{intField.Name} em '{envName}' deve ser inteiro >= {intField.Min}.`,
				`valor recebido: {tostring(rawVal)}`
			)
		end
	end
	for _, boolField in { "IncludeTimestamps", "MirrorToRobloxOutput" } do
		if type(logging[boolField]) ~= "boolean" then
			return createError(
				"INVALID_DEFINITIONS",
				`Logging.{boolField} em '{envName}' deve ser booleano.`,
				nil
			)
		end
	end

	-- Diagnostics
	if type(candidate.Diagnostics) ~= "table" then
		return createError(
			"INVALID_DEFINITIONS",
			`Secao 'Diagnostics' ausente ou invalida no ambiente '{envName}'.`,
			nil
		)
	end
	local diagnostics = candidate.Diagnostics :: UnknownTable
	for _, boolField in { "AllowDevTools", "AllowTraceRecording" } do
		if type(diagnostics[boolField]) ~= "boolean" then
			return createError(
				"INVALID_DEFINITIONS",
				`Diagnostics.{boolField} em '{envName}' deve ser booleano.`,
				nil
			)
		end
	end
	if
		not isInteger(diagnostics.MaxRecentTraces)
		or (diagnostics.MaxRecentTraces :: number) < 0
	then
		return createError(
			"INVALID_DEFINITIONS",
			`Diagnostics.MaxRecentTraces em '{envName}' deve ser inteiro >= 0.`,
			nil
		)
	end

	-- Security
	if type(candidate.Security) ~= "table" then
		return createError(
			"INVALID_DEFINITIONS",
			`Secao 'Security' ausente ou invalida no ambiente '{envName}'.`,
			nil
		)
	end
	local security = candidate.Security :: UnknownTable
	for _, boolField in
		{
			"DefaultDenySensitiveOperations",
			"AllowStudioImplicitDevRole",
			"AuditAllSensitiveOperations",
			"AuditDeniedAccess",
			"AuditSecurityViolations",
		}
	do
		if type(security[boolField]) ~= "boolean" then
			return createError(
				"INVALID_DEFINITIONS",
				`Security.{boolField} em '{envName}' deve ser booleano.`,
				nil
			)
		end
	end
	if envName == "Production" and security.AllowStudioImplicitDevRole == true then
		return createError(
			"INVALID_DEFINITIONS",
			"Security.AllowStudioImplicitDevRole nao pode ser true em Production.",
			nil
		)
	end
	if security.DefaultDenySensitiveOperations ~= true then
		return createError(
			"INVALID_DEFINITIONS",
			`Security.DefaultDenySensitiveOperations deve permanecer true em '{envName}'.`,
			nil
		)
	end
	for _, listField in { "AdminUserIds", "ModeratorUserIds", "DeveloperUserIds" } do
		local listErr = validateUserIdList(security[listField], `{envName}.Security.{listField}`)
		if listErr ~= nil then
			return listErr
		end
	end

	-- Networking
	if type(candidate.Networking) ~= "table" then
		return createError(
			"INVALID_DEFINITIONS",
			`Secao 'Networking' ausente ou invalida no ambiente '{envName}'.`,
			nil
		)
	end
	local networking = candidate.Networking :: UnknownTable
	if not isNonEmptyString(networking.RemotesFolderName) then
		return createError(
			"INVALID_DEFINITIONS",
			`Networking.RemotesFolderName em '{envName}' deve ser string nao vazia.`,
			nil
		)
	end
	if type(networking.TraceIncomingRequests) ~= "boolean" then
		return createError(
			"INVALID_DEFINITIONS",
			`Networking.TraceIncomingRequests em '{envName}' deve ser booleano.`,
			nil
		)
	end

	return nil
end

local function validatePlaceMap(mapValue: unknown, label: string): ConfigError?
	if type(mapValue) ~= "table" then
		return createError("INVALID_DEFINITIONS", `PlaceMappings.{label} deve ser uma tabela.`, nil)
	end
	for placeId, enabled in mapValue :: UnknownTable do
		if not isInteger(placeId) or (placeId :: number) <= 0 then
			return createError(
				"INVALID_DEFINITIONS",
				`Chave invalida em PlaceMappings.{label}: PlaceId deve ser inteiro > 0.`,
				`valor recebido: {tostring(placeId)}`
			)
		end
		if type(enabled) ~= "boolean" then
			return createError(
				"INVALID_DEFINITIONS",
				`Valor invalido em PlaceMappings.{label}[{tostring(placeId)}]: esperado booleano.`,
				nil
			)
		end
	end
	return nil
end

function ServerConfig.ValidateDefinitions(
	sharedConfig: SharedConfigApi,
	definitions: unknown
): (boolean, ConfigError?)
	if type(definitions) ~= "table" then
		return false,
			createError(
				"INVALID_DEFINITIONS",
				"Definicoes de configuracao do servidor devem ser uma tabela.",
				`tipo recebido: {type(definitions)}`
			)
	end

	local secretErr = scanForSecretPatterns(definitions, "Definitions", {})
	if secretErr ~= nil then
		return false, secretErr
	end

	local candidate = definitions :: UnknownTable
	if type(candidate.PlaceMappings) ~= "table" then
		return false,
			createError("INVALID_DEFINITIONS", "Campo 'PlaceMappings' obrigatorio ausente.", nil)
	end
	local placeMappings = candidate.PlaceMappings :: UnknownTable
	local testMapErr = validatePlaceMap(placeMappings.TestPlaceIds, "TestPlaceIds")
	if testMapErr ~= nil then
		return false, testMapErr
	end
	local prodMapErr = validatePlaceMap(placeMappings.ProductionPlaceIds, "ProductionPlaceIds")
	if prodMapErr ~= nil then
		return false, prodMapErr
	end

	if type(candidate.Environments) ~= "table" then
		return false,
			createError("INVALID_DEFINITIONS", "Campo 'Environments' obrigatorio ausente.", nil)
	end
	local envs = candidate.Environments :: UnknownTable
	for _, envName in { "Development", "Test", "Production" } do
		local profileErr = validateProfile(envs[envName], envName)
		if profileErr ~= nil then
			return false, profileErr
		end
	end

	if type(candidate.FeatureFlags) ~= "table" then
		return false,
			createError("INVALID_DEFINITIONS", "Campo 'FeatureFlags' obrigatorio ausente.", nil)
	end
	for flagKey, flagDef in candidate.FeatureFlags :: UnknownTable do
		local validFlag, flagReason = sharedConfig.ValidateFeatureFlagDefinition(flagDef)
		if not validFlag then
			return false,
				createError(
					"INVALID_FEATURE_FLAG",
					`Definicao invalida para feature flag '{tostring(flagKey)}'.`,
					flagReason
				)
		end
		local typedDef = flagDef :: FeatureFlagDefinition
		if flagKey ~= typedDef.Name then
			return false,
				createError(
					"INVALID_FEATURE_FLAG",
					`Chave '{tostring(flagKey)}' diverge de FeatureFlag.Name ('{typedDef.Name}').`,
					nil
				)
		end
	end

	return true, nil
end

function ServerConfig.ResolveEnvironment(
	sharedConfig: SharedConfigApi,
	placeMappings: PlaceMappings,
	runtime: RuntimeEnvironmentInput,
	explicitEnvironment: EnvironmentName?,
	allowExplicitOverride: boolean?
): (EnvironmentName?, ConfigError?)
	local isStudio = runtime.IsStudio == true
	local placeId = if runtime.PlaceId ~= nil then runtime.PlaceId else 0
	if not isInteger(placeId) or placeId < 0 then
		return nil,
			createError(
				"INVALID_ENVIRONMENT",
				"Runtime.PlaceId deve ser um inteiro >= 0.",
				`valor recebido: {tostring(runtime.PlaceId)}`
			)
	end

	if explicitEnvironment ~= nil then
		if not sharedConfig.IsValidEnvironment(explicitEnvironment) then
			return nil,
				createError(
					"INVALID_ENVIRONMENT",
					`ExplicitEnvironment invalido: '{tostring(explicitEnvironment)}'.`,
					nil
				)
		end
		if not isStudio and allowExplicitOverride ~= true then
			return nil,
				createError(
					"INVALID_OVERRIDE",
					"Override explicito de ambiente nao e permitido em servidor publicado sem AllowExplicitOverride.",
					`ambiente solicitado: {explicitEnvironment}`
				)
		end
		return explicitEnvironment, nil
	end

	if isStudio then
		return "Development", nil
	end

	if placeId > 0 and placeMappings.TestPlaceIds[placeId] == true then
		return "Test", nil
	end

	-- Politica fail-safe: qualquer servidor publicado fora de TestPlaceIds opera em Production.
	return "Production", nil
end

local function cloneTableShallow(source: UnknownTable): UnknownTable
	return table.clone(source)
end

local function mergeSectionOverrides(
	baseProfile: ServerEnvironmentProfile,
	sectionOverrides: {
		Logging: { [string]: unknown }?,
		Diagnostics: { [string]: unknown }?,
		Security: { [string]: unknown }?,
		Networking: { [string]: unknown }?,
	}?,
	environment: EnvironmentName
): (ServerEnvironmentProfile?, ConfigError?)
	local mutableProfile: { [string]: UnknownTable } = {
		Logging = cloneTableShallow(baseProfile.Logging :: UnknownTable),
		Diagnostics = cloneTableShallow(baseProfile.Diagnostics :: UnknownTable),
		Security = cloneTableShallow(baseProfile.Security :: UnknownTable),
		Networking = cloneTableShallow(baseProfile.Networking :: UnknownTable),
	}

	if sectionOverrides ~= nil then
		local secretErr = scanForSecretPatterns(sectionOverrides, "SectionOverrides", {})
		if secretErr ~= nil then
			return nil, secretErr
		end

		for sectionName, overrides in sectionOverrides :: UnknownTable do
			local targetSection = mutableProfile[sectionName :: string]
			if targetSection == nil then
				return nil,
					createError(
						"INVALID_OVERRIDE",
						`Secao desconhecida em SectionOverrides: '{tostring(sectionName)}'.`,
						nil
					)
			end
			if type(overrides) ~= "table" then
				return nil,
					createError(
						"INVALID_OVERRIDE",
						`Override da secao '{sectionName :: string}' deve ser uma tabela.`,
						nil
					)
			end
			for fieldName, overrideVal in overrides :: UnknownTable do
				if targetSection[fieldName] == nil then
					return nil,
						createError(
							"INVALID_OVERRIDE",
							`Campo desconhecido '{tostring(fieldName)}' em SectionOverrides.{sectionName :: string}.`,
							nil
						)
				end
				targetSection[fieldName] = overrideVal
			end
		end
	end

	local profileErr = validateProfile(mutableProfile, environment)
	if profileErr ~= nil then
		return nil, profileErr
	end

	return (mutableProfile :: unknown) :: ServerEnvironmentProfile, nil
end

function ConfigMethods.GetEnvironment(self: InternalServerConfig): EnvironmentName
	return self._environment
end

function ConfigMethods.IsDevelopment(self: InternalServerConfig): boolean
	return self._environment == "Development"
end

function ConfigMethods.IsTest(self: InternalServerConfig): boolean
	return self._environment == "Test"
end

function ConfigMethods.IsProduction(self: InternalServerConfig): boolean
	return self._environment == "Production"
end

function ConfigMethods.IsStudio(self: InternalServerConfig): boolean
	return self._isStudio
end

function ConfigMethods.GetPlaceId(self: InternalServerConfig): number
	return self._placeId
end

function ConfigMethods.GetSnapshot(self: InternalServerConfig): ServerConfigSnapshot
	return self._snapshot
end

function ConfigMethods.GetPublicConfig(self: InternalServerConfig): SharedConfigSnapshot
	return self._publicSnapshot
end

function ConfigMethods.GetSection(
	self: InternalServerConfig,
	sectionName: "Logging" | "Diagnostics" | "Security" | "Networking" | "FeatureFlags" | "Shared"
): { [string]: unknown }?
	local section = (self._snapshot :: UnknownTable)[sectionName]
	if type(section) == "table" then
		return section :: { [string]: unknown }
	end
	return nil
end

function ConfigMethods.GetValue(self: InternalServerConfig, path: string): (boolean, unknown)
	if not isNonEmptyString(path) then
		return false, nil
	end
	local segments = string.split(path, ".")
	local current: unknown = self._snapshot
	for _, segment in segments do
		if segment == "" or type(current) ~= "table" then
			return false, nil
		end
		current = (current :: UnknownTable)[segment]
		if current == nil then
			return false, nil
		end
	end
	return true, current
end

function ConfigMethods.HasFeatureFlag(self: InternalServerConfig, flagName: string): boolean
	if not self._sharedConfig.ValidateFeatureFlagName(flagName) then
		return false
	end
	return self._flagDefinitions[flagName] ~= nil
end

function ConfigMethods.IsFeatureEnabled(self: InternalServerConfig, flagName: string): boolean
	if not self._sharedConfig.ValidateFeatureFlagName(flagName) then
		return false
	end
	return self._snapshot.FeatureFlags[flagName] == true
end

function ConfigMethods.GetFeatureFlagState(
	self: InternalServerConfig,
	flagName: string
): (boolean, boolean?, ConfigError?)
	if not self._sharedConfig.ValidateFeatureFlagName(flagName) then
		return false,
			nil,
			createError(
				"INVALID_FEATURE_FLAG",
				`Nome de feature flag invalido: '{tostring(flagName)}'.`,
				nil
			)
	end

	if self._flagDefinitions[flagName] == nil then
		return false,
			nil,
			createError(
				"UNKNOWN_FEATURE_FLAG",
				`Feature flag nao declarada: '{flagName}'.`,
				"Consulta retorna fail-closed (false) em IsFeatureEnabled."
			)
	end

	return true, self._snapshot.FeatureFlags[flagName] == true, nil
end

function ConfigMethods.GetFeatureFlagDefinition(
	self: InternalServerConfig,
	flagName: string
): FeatureFlagDefinition?
	return self._flagDefinitions[flagName]
end

function ConfigMethods.GetAllFeatureFlags(self: InternalServerConfig): { [string]: boolean }
	return self._snapshot.FeatureFlags
end

function ServerConfig.Create(
	sharedConfig: SharedConfigApi,
	definitions: ServerConfigDefinitions,
	options: ServerConfigOptions?
): (ServerConfigInstance?, ConfigError?)
	local defsOk, defsErr = ServerConfig.ValidateDefinitions(sharedConfig, definitions)
	if not defsOk then
		return nil, defsErr
	end

	local runtime: RuntimeEnvironmentInput = {
		IsStudio = false,
		PlaceId = 0,
	}
	local explicitEnvironment: EnvironmentName? = nil
	local allowExplicitOverride: boolean? = nil
	local flagOverrides: { [string]: boolean }? = nil
	local sectionOverrides = nil

	if options ~= nil then
		if options.Runtime ~= nil then
			runtime = options.Runtime
		end
		explicitEnvironment = options.ExplicitEnvironment
		allowExplicitOverride = options.AllowExplicitOverride
		flagOverrides = options.FeatureFlagOverrides
		sectionOverrides = options.SectionOverrides
	end

	local environment, envErr = ServerConfig.ResolveEnvironment(
		sharedConfig,
		definitions.PlaceMappings,
		runtime,
		explicitEnvironment,
		allowExplicitOverride
	)
	if envErr ~= nil or environment == nil then
		return nil, envErr
	end

	local baseProfile = (definitions.Environments :: { [string]: ServerEnvironmentProfile })[environment]
	local mergedProfile, mergeErr =
		mergeSectionOverrides(baseProfile, sectionOverrides, environment)
	if mergeErr ~= nil or mergedProfile == nil then
		return nil, mergeErr
	end

	local resolvedFlags: { [string]: boolean } = {}
	local sharedFlagValues: { [string]: boolean } = {}
	for flagName, flagDef in definitions.FeatureFlags do
		local envDefault = (flagDef.DefaultByEnvironment :: { [string]: boolean })[environment]
		resolvedFlags[flagName] = envDefault
	end

	if flagOverrides ~= nil then
		if type(flagOverrides) ~= "table" then
			return nil,
				createError(
					"INVALID_OVERRIDE",
					"FeatureFlagOverrides deve ser um mapa { [string]: boolean }.",
					nil
				)
		end
		for flagName, flagValue in flagOverrides :: UnknownTable do
			if type(flagName) ~= "string" or definitions.FeatureFlags[flagName] == nil then
				return nil,
					createError(
						"UNKNOWN_FEATURE_FLAG",
						`Override para feature flag nao declarada: '{tostring(flagName)}'.`,
						nil
					)
			end
			if type(flagValue) ~= "boolean" then
				return nil,
					createError(
						"INVALID_OVERRIDE",
						`Override da feature flag '{flagName}' deve ser booleano.`,
						`tipo recebido: {type(flagValue)}`
					)
			end
			resolvedFlags[flagName] = flagValue
		end
	end

	for flagName, flagDef in definitions.FeatureFlags do
		if flagDef.Scope == "Shared" then
			sharedFlagValues[flagName] = resolvedFlags[flagName]
		end
	end

	local publicSnapshot = sharedConfig.BuildPublicSnapshot(environment, sharedFlagValues, {
		RemotesFolderName = mergedProfile.Networking.RemotesFolderName,
	})

	local resolvedPlaceId = if runtime.PlaceId ~= nil then runtime.PlaceId else 0
	local frozenSnapshot: ServerConfigSnapshot = sharedConfig.DeepFreezeCopy({
		Environment = environment,
		IsStudio = runtime.IsStudio == true,
		PlaceId = resolvedPlaceId,
		Logging = mergedProfile.Logging,
		Diagnostics = mergedProfile.Diagnostics,
		Security = mergedProfile.Security,
		Networking = mergedProfile.Networking,
		FeatureFlags = resolvedFlags,
		Shared = publicSnapshot,
	})

	local frozenFlagDefinitions = sharedConfig.DeepFreezeCopy(definitions.FeatureFlags)

	local fields: ServerConfigFields = {
		_sharedConfig = sharedConfig,
		_environment = environment,
		_isStudio = runtime.IsStudio == true,
		_placeId = resolvedPlaceId,
		_snapshot = frozenSnapshot,
		_publicSnapshot = publicSnapshot,
		_flagDefinitions = frozenFlagDefinitions,
	}

	return setmetatable(fields, ConfigMethods), nil
end

function ServerConfig.new(
	sharedConfig: SharedConfigApi,
	definitions: ServerConfigDefinitions,
	options: ServerConfigOptions?
): ServerConfigInstance
	local instance, err = ServerConfig.Create(sharedConfig, definitions, options)
	if err ~= nil or instance == nil then
		local message = if err ~= nil
			then ServerConfig.FormatError(err)
			else "[ServerConfig] Falha ao criar configuracao do servidor."
		error(message)
	end
	return instance
end

return table.freeze(ServerConfig)
