--!strict

--[=[
	Definicoes declarativas exclusivas do servidor para configuracao por ambiente e feature flags
	(ARC-005 — Configuracao).

	Modulo proprietario: `ServerStorage/ServerOnlyData/ServerConfigDefinitions`.

	Fronteira de seguranca:
	- Este modulo reside em `ServerStorage/ServerOnlyData` e NUNCA e replicado ao cliente.
	- NENHUM segredo, token, senha, chave de API ou cookie de sessao (.ROBLOSECURITY) deve ser
	  armazenado aqui (regra inviolavel em AGENTS.md e docs/SECURITY.md).
	- Nenhum parametro operacional definitivo de gameplay (formulas, custos, taxas, balanceamento)
	  e definido aqui; apenas parametros tecnicos de fundacao da Fase 1.
]=]

export type LogLevelName = "Debug" | "Info" | "Warn" | "Error" | "Critical"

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
	-- PlaceIds explicitamente classificados como ambiente de Teste/QA (vazio ate existir publicacao).
	TestPlaceIds: { [number]: boolean },
	-- PlaceIds explicitamente classificados como Producao (qualquer PlaceId live fora de TestPlaceIds
	-- tambem resolve para Production por politica fail-safe).
	ProductionPlaceIds: { [number]: boolean },
}

export type FeatureFlagDefinition = {
	Name: string,
	Scope: "Shared" | "ServerOnly",
	Description: string,
	DefaultByEnvironment: {
		Development: boolean,
		Test: boolean,
		Production: boolean,
	},
}

export type ServerConfigDefinitionsTable = {
	PlaceMappings: PlaceMappings,
	Environments: {
		Development: ServerEnvironmentProfile,
		Test: ServerEnvironmentProfile,
		Production: ServerEnvironmentProfile,
	},
	FeatureFlags: { [string]: FeatureFlagDefinition },
}

type UnknownTable = { [unknown]: unknown }

local function deepFreeze<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local tbl = value :: UnknownTable
	for _, entryValue in tbl do
		if type(entryValue) == "table" and not table.isfrozen(entryValue) then
			deepFreeze(entryValue)
		end
	end
	if not table.isfrozen(tbl) then
		table.freeze(tbl)
	end
	return value
end

local ServerConfigDefinitions: ServerConfigDefinitionsTable = deepFreeze({
	PlaceMappings = {
		TestPlaceIds = {},
		ProductionPlaceIds = {},
	},
	Environments = {
		Development = {
			Logging = {
				MinLevel = "Debug" :: LogLevelName,
				MaxBufferEntries = 200,
				MaxMessageLength = 1024,
				MaxContextDepth = 4,
				MaxContextKeys = 32,
				IncludeTimestamps = true,
				MirrorToRobloxOutput = true,
			},
			Diagnostics = {
				AllowDevTools = true,
				AllowTraceRecording = true,
				MaxRecentTraces = 100,
			},
			Security = {
				DefaultDenySensitiveOperations = true,
				AllowStudioImplicitDevRole = true,
				AuditAllSensitiveOperations = true,
				AuditDeniedAccess = true,
				AuditSecurityViolations = true,
				AdminUserIds = {},
				ModeratorUserIds = {},
				DeveloperUserIds = {},
			},
			Networking = {
				RemotesFolderName = "Remotes",
				TraceIncomingRequests = true,
			},
		},
		Test = {
			Logging = {
				MinLevel = "Info" :: LogLevelName,
				MaxBufferEntries = 100,
				MaxMessageLength = 1024,
				MaxContextDepth = 4,
				MaxContextKeys = 32,
				IncludeTimestamps = true,
				MirrorToRobloxOutput = true,
			},
			Diagnostics = {
				AllowDevTools = true,
				AllowTraceRecording = true,
				MaxRecentTraces = 50,
			},
			Security = {
				DefaultDenySensitiveOperations = true,
				AllowStudioImplicitDevRole = false,
				AuditAllSensitiveOperations = true,
				AuditDeniedAccess = true,
				AuditSecurityViolations = true,
				AdminUserIds = {},
				ModeratorUserIds = {},
				DeveloperUserIds = {},
			},
			Networking = {
				RemotesFolderName = "Remotes",
				TraceIncomingRequests = true,
			},
		},
		Production = {
			Logging = {
				MinLevel = "Warn" :: LogLevelName,
				MaxBufferEntries = 50,
				MaxMessageLength = 1024,
				MaxContextDepth = 4,
				MaxContextKeys = 32,
				IncludeTimestamps = true,
				MirrorToRobloxOutput = true,
			},
			Diagnostics = {
				AllowDevTools = false,
				AllowTraceRecording = false,
				MaxRecentTraces = 0,
			},
			Security = {
				DefaultDenySensitiveOperations = true,
				AllowStudioImplicitDevRole = false,
				AuditAllSensitiveOperations = true,
				AuditDeniedAccess = true,
				AuditSecurityViolations = true,
				AdminUserIds = {},
				ModeratorUserIds = {},
				DeveloperUserIds = {},
			},
			Networking = {
				RemotesFolderName = "Remotes",
				TraceIncomingRequests = false,
			},
		},
	},
	FeatureFlags = {
		EnableDevDiagnostics = {
			Name = "EnableDevDiagnostics",
			Scope = "ServerOnly",
			Description = "Habilita ferramentas administrativas de diagnostico no servidor (desabilitado em Production).",
			DefaultByEnvironment = {
				Development = true,
				Test = true,
				Production = false,
			},
		},
		EnableOperationTracing = {
			Name = "EnableOperationTracing",
			Scope = "ServerOnly",
			Description = "Habilita gravacao de spans/rastreamento detalhado de operacoes no servidor.",
			DefaultByEnvironment = {
				Development = true,
				Test = true,
				Production = false,
			},
		},
		EnableImportantEventLogging = {
			Name = "EnableImportantEventLogging",
			Scope = "ServerOnly",
			Description = "Registra eventos marcados como Important no EventBus via logger estruturado.",
			DefaultByEnvironment = {
				Development = true,
				Test = true,
				Production = true,
			},
		},
		EnableVerboseNetworkDiagnostics = {
			Name = "EnableVerboseNetworkDiagnostics",
			Scope = "ServerOnly",
			Description = "Habilita diagnostico detalhado de requisicoes de rede no servidor em Development.",
			DefaultByEnvironment = {
				Development = true,
				Test = false,
				Production = false,
			},
		},
		EnableSecurityAuditLogging = {
			Name = "EnableSecurityAuditLogging",
			Scope = "ServerOnly",
			Description = "Habilita trilha estruturada de auditoria para operacoes sensiveis e violacoes de seguranca.",
			DefaultByEnvironment = {
				Development = true,
				Test = true,
				Production = true,
			},
		},
		AllowStudioDevAccess = {
			Name = "AllowStudioDevAccess",
			Scope = "ServerOnly",
			Description = "Permite papel implicito de desenvolvedor no Roblox Studio exclusivamente em Development.",
			DefaultByEnvironment = {
				Development = true,
				Test = false,
				Production = false,
			},
		},
		ShowClientNetworkDebug = {
			Name = "ShowClientNetworkDebug",
			Scope = "Shared",
			Description = "Habilita feedback detalhado de depuracao local de rede no cliente somente em Development.",
			DefaultByEnvironment = {
				Development = true,
				Test = false,
				Production = false,
			},
		},
	},
})

return ServerConfigDefinitions
