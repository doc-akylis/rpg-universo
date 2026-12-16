--!strict

--[=[
	Ferramentas administrativas de diagnostico do servidor (ARC-006 — Logging e diagnostico).

	Modulo proprietario: `ServerScriptService/Core/DevDiagnostics`.

	Responsabilidades:
	- Coletar snapshot de saude e diagnostico do servidor (`GameCore`, `NetworkServer`, `EventBus`,
	  `Logger`, `ServerConfig`) somente quando habilitado pela configuracao de ambiente e
	  autorizado pela politica de acesso (ARC-007).
	- Garantir bloqueio estrito (`DIAGNOSTICS_DISABLED`) em ambiente `Production` ou quando
	  `AllowDevTools`/`EnableDevDiagnostics` estiverem desabilitados.
	- Formatar relatorio objetivo para inspecao de desenvolvimento no servidor/Roblox Studio,
	  sem expor segredos nem dados internos sensiveis ao cliente.
]=]

export type DiagnosticsErrorCode = "DIAGNOSTICS_DISABLED" | "UNAUTHORIZED" | "INVALID_QUERY"

export type DiagnosticsError = {
	Code: DiagnosticsErrorCode,
	Message: string,
	Detail: string?,
}

export type ServiceHealthEntry = {
	Name: string,
	Status: string,
}

export type HealthSnapshot = {
	Environment: string,
	IsStudio: boolean,
	PlaceId: number,
	CoreState: string,
	Services: { ServiceHealthEntry },
	NetworkState: string?,
	RegisteredEndpoints: { string },
	EventBusState: string?,
	RegisteredEvents: { string },
	ActiveEventSubscribers: number,
	LogCounts: {
		Debug: number,
		Info: number,
		Warn: number,
		Error: number,
		Critical: number,
		DroppedBelowMinLevel: number,
		SinkFailures: number,
	},
	RecentLogs: { unknown },
	RecentTraces: { unknown },
}

export type DiagnosticsResult = {
	Ok: boolean,
	Snapshot: HealthSnapshot?,
	Error: DiagnosticsError?,
}

export type DiagnosticsAuthorizer = (actor: unknown, operation: string) -> (boolean, string?)

export type ConfigLike = {
	GetEnvironment: (self: ConfigLike) -> string,
	IsStudio: (self: ConfigLike) -> boolean,
	GetPlaceId: (self: ConfigLike) -> number,
	GetSnapshot: (self: ConfigLike) -> {
		Diagnostics: {
			AllowDevTools: boolean,
		},
	},
	IsFeatureEnabled: (self: ConfigLike, flagName: string) -> boolean,
}

export type CoreLike = {
	GetState: (self: CoreLike) -> string,
	GetRegisteredOrder: (self: CoreLike) -> { string },
	GetServiceStatus: (self: CoreLike, serviceName: string) -> string?,
}

export type NetworkServerLike = {
	GetState: (self: NetworkServerLike) -> string,
	GetRegisteredEndpoints: (self: NetworkServerLike) -> { string },
}

export type EventBusLike = {
	GetState: (self: EventBusLike) -> string,
	GetRegisteredEventTypes: (self: EventBusLike) -> { string },
	GetSubscriberCount: (self: EventBusLike, eventType: string?) -> number,
}

export type LoggerLike = {
	Warn: (
		self: LoggerLike,
		moduleName: string,
		message: string,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> unknown,
	GetCounts: (
		self: LoggerLike
	) -> {
		Debug: number,
		Info: number,
		Warn: number,
		Error: number,
		Critical: number,
		DroppedBelowMinLevel: number,
		SinkFailures: number,
	},
	GetRecentLogs: (self: LoggerLike, limit: number?, minLevel: any?) -> { unknown },
	GetRecentTraces: (self: LoggerLike, limit: number?) -> { unknown },
}

export type DevDiagnosticsOptions = {
	Config: ConfigLike,
	Logger: LoggerLike,
	GameCore: CoreLike?,
	NetworkServer: NetworkServerLike?,
	EventBus: EventBusLike?,
	Authorizer: DiagnosticsAuthorizer?,
}

export type SnapshotQuery = {
	MaxLogs: number?,
	MaxTraces: number?,
}

type DevDiagnosticsFields = {
	_config: ConfigLike,
	_logger: LoggerLike,
	_core: CoreLike?,
	_networkServer: NetworkServerLike?,
	_eventBus: EventBusLike?,
	_authorizer: DiagnosticsAuthorizer?,
}

local DiagnosticsMethods = {}
DiagnosticsMethods.__index = DiagnosticsMethods

type InternalDiagnostics = typeof(setmetatable({} :: DevDiagnosticsFields, DiagnosticsMethods))

export type DevDiagnosticsInstance = InternalDiagnostics

local DevDiagnostics = {}

local function createError(
	code: DiagnosticsErrorCode,
	message: string,
	detail: string?
): DiagnosticsError
	return table.freeze({
		Code = code,
		Message = message,
		Detail = detail,
	})
end

function DiagnosticsMethods.IsEnabled(self: InternalDiagnostics): boolean
	local snapshot = self._config:GetSnapshot()
	if snapshot.Diagnostics.AllowDevTools ~= true then
		return false
	end
	if not self._config:IsFeatureEnabled("EnableDevDiagnostics") then
		return false
	end
	return self._config:GetEnvironment() ~= "Production"
end

function DiagnosticsMethods.GetHealthSnapshot(
	self: InternalDiagnostics,
	actor: unknown?,
	query: SnapshotQuery?
): DiagnosticsResult
	if not self:IsEnabled() then
		self._logger:Warn(
			"DevDiagnostics",
			"Acesso a diagnostico bloqueado: ferramentas de desenvolvimento desabilitadas neste ambiente.",
			{
				Environment = self._config:GetEnvironment(),
			},
			"GetHealthSnapshot",
			nil
		)
		return table.freeze({
			Ok = false,
			Snapshot = nil,
			Error = createError(
				"DIAGNOSTICS_DISABLED",
				"Ferramentas de diagnostico desabilitadas neste ambiente.",
				`ambiente={self._config:GetEnvironment()}`
			),
		})
	end

	if self._authorizer ~= nil then
		local callOk, authorized, reason = pcall(self._authorizer, actor, "Diagnostics.Read")
		if not callOk or authorized ~= true then
			local denyReason = if not callOk
				then tostring(authorized)
				elseif type(reason) == "string" then reason
				else "Permissao negada."
			self._logger:Warn(
				"DevDiagnostics",
				"Tentativa nao autorizada de leitura de diagnostico do servidor.",
				{
					Reason = denyReason,
				},
				"GetHealthSnapshot",
				nil
			)
			return table.freeze({
				Ok = false,
				Snapshot = nil,
				Error = createError(
					"UNAUTHORIZED",
					"Ator sem permissao para consultar diagnostico do servidor.",
					denyReason
				),
			})
		end
	end

	local maxLogs: number? = if query ~= nil then query.MaxLogs else nil
	local maxTraces: number? = if query ~= nil then query.MaxTraces else nil
	if
		maxLogs ~= nil
		and (type(maxLogs) ~= "number" or maxLogs < 0 or math.floor(maxLogs) ~= maxLogs)
	then
		return table.freeze({
			Ok = false,
			Snapshot = nil,
			Error = createError("INVALID_QUERY", "MaxLogs deve ser um inteiro >= 0.", nil),
		})
	end
	if
		maxTraces ~= nil
		and (type(maxTraces) ~= "number" or maxTraces < 0 or math.floor(maxTraces) ~= maxTraces)
	then
		return table.freeze({
			Ok = false,
			Snapshot = nil,
			Error = createError("INVALID_QUERY", "MaxTraces deve ser um inteiro >= 0.", nil),
		})
	end

	local services: { ServiceHealthEntry } = {}
	local coreState = "Unavailable"
	if self._core ~= nil then
		coreState = self._core:GetState()
		for _, serviceName in self._core:GetRegisteredOrder() do
			local status = self._core:GetServiceStatus(serviceName) or "Unknown"
			table.insert(
				services,
				table.freeze({
					Name = serviceName,
					Status = status,
				})
			)
		end
	end

	local networkState: string? = nil
	local endpoints: { string } = {}
	if self._networkServer ~= nil then
		networkState = self._networkServer:GetState()
		endpoints = self._networkServer:GetRegisteredEndpoints()
	end

	local eventBusState: string? = nil
	local events: { string } = {}
	local activeSubscribers = 0
	if self._eventBus ~= nil then
		eventBusState = self._eventBus:GetState()
		events = self._eventBus:GetRegisteredEventTypes()
		activeSubscribers = self._eventBus:GetSubscriberCount(nil)
	end

	local health: HealthSnapshot = table.freeze({
		Environment = self._config:GetEnvironment(),
		IsStudio = self._config:IsStudio(),
		PlaceId = self._config:GetPlaceId(),
		CoreState = coreState,
		Services = table.freeze(services),
		NetworkState = networkState,
		RegisteredEndpoints = table.freeze(endpoints),
		EventBusState = eventBusState,
		RegisteredEvents = table.freeze(events),
		ActiveEventSubscribers = activeSubscribers,
		LogCounts = self._logger:GetCounts(),
		RecentLogs = self._logger:GetRecentLogs(maxLogs, nil),
		RecentTraces = self._logger:GetRecentTraces(maxTraces),
	})

	return table.freeze({
		Ok = true,
		Snapshot = health,
		Error = nil,
	})
end

function DevDiagnostics.FormatReport(snapshot: HealthSnapshot): string
	local serviceParts: { string } = {}
	for _, entry in snapshot.Services do
		table.insert(serviceParts, `{entry.Name}={entry.Status}`)
	end

	local lines: { string } = {
		`[DevDiagnostics] Environment={snapshot.Environment} IsStudio={tostring(snapshot.IsStudio)} PlaceId={snapshot.PlaceId}`,
		`  Core={snapshot.CoreState} Services=[{table.concat(serviceParts, ", ")}]`,
		`  Network={snapshot.NetworkState or "N/A"} Endpoints={#snapshot.RegisteredEndpoints}`,
		`  EventBus={snapshot.EventBusState or "N/A"} Events={#snapshot.RegisteredEvents} Subscribers={snapshot.ActiveEventSubscribers}`,
		`  Logs: Debug={snapshot.LogCounts.Debug} Info={snapshot.LogCounts.Info} Warn={snapshot.LogCounts.Warn} Error={snapshot.LogCounts.Error} Critical={snapshot.LogCounts.Critical} Dropped={snapshot.LogCounts.DroppedBelowMinLevel}`,
		`  Buffered: Logs={#snapshot.RecentLogs} Traces={#snapshot.RecentTraces}`,
	}
	return table.concat(lines, "\n")
end

function DevDiagnostics.new(options: DevDiagnosticsOptions): DevDiagnosticsInstance
	local fields: DevDiagnosticsFields = {
		_config = options.Config,
		_logger = options.Logger,
		_core = options.GameCore,
		_networkServer = options.NetworkServer,
		_eventBus = options.EventBus,
		_authorizer = options.Authorizer,
	}
	return setmetatable(fields, DiagnosticsMethods)
end

return table.freeze(DevDiagnostics)
