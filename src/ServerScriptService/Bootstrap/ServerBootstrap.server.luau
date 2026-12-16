--!strict

--[=[
	Ponto de entrada do servidor (Fase 1 completa:
	ARC-002 GameCore + ARC-003 Networking + ARC-004 EventBus +
	ARC-005 Configuracao + ARC-006 Logging + ARC-007 Seguranca inicial).

	Responsabilidades:
	- Resolver e congelar a configuracao central do servidor (`ServerConfig`, ARC-005) a partir
	  das definicoes server-only em `ServerStorage/ServerOnlyData/ServerConfigDefinitions`.
	- Inicializar o logger estruturado (`Logger`, ARC-006) e o guarda autoritativo de seguranca
	  (`SecurityGuard`, ARC-007) integrando reporters, observadores e politicas de fronteira.
	- Instanciar `EventBus`, `NetworkServer`, `GameCore` e `DevDiagnostics` (com autorizador
	  server-side da ARC-007 e bloqueio estrito em `Production`).
	- Registrar os servicos do servidor em ordem explicita e executar `Init` -> `Start` sob
	  rastreamento de operacoes, interrompendo o boot com erro contextual em caso de falha.
	- Vincular `Stop` ao encerramento do servidor via `game:BindToClose`.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local SharedConfigFolder = SharedFolder:WaitForChild("Config")
local SharedConfig = require(SharedConfigFolder:WaitForChild("SharedConfig") :: ModuleScript)
local ContractsFolder = SharedFolder:WaitForChild("Contracts")
local NetworkContracts = require(ContractsFolder:WaitForChild("NetworkContracts") :: ModuleScript)

local ServerOnlyDataFolder = ServerStorage:WaitForChild("ServerOnlyData")
local ServerConfigDefinitions =
	require(ServerOnlyDataFolder:WaitForChild("ServerConfigDefinitions") :: ModuleScript)

local CoreFolder = ServerScriptService:WaitForChild("Core")
local DevDiagnostics = require(CoreFolder:WaitForChild("DevDiagnostics") :: ModuleScript)
local EventBus = require(CoreFolder:WaitForChild("EventBus") :: ModuleScript)
local GameCore = require(CoreFolder:WaitForChild("GameCore") :: ModuleScript)
local Logger = require(CoreFolder:WaitForChild("Logger") :: ModuleScript)
local NetworkServer = require(CoreFolder:WaitForChild("NetworkServer") :: ModuleScript)
local RobloxNetworkTransport =
	require(CoreFolder:WaitForChild("RobloxNetworkTransport") :: ModuleScript)
local SecurityGuard = require(CoreFolder:WaitForChild("SecurityGuard") :: ModuleScript)
local ServerConfig = require(CoreFolder:WaitForChild("ServerConfig") :: ModuleScript)

local serverConfig = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
	Runtime = {
		IsStudio = RunService:IsStudio(),
		PlaceId = game.PlaceId,
	},
})
local configSnapshot = serverConfig:GetSnapshot()

local logger = Logger.FromConfig(configSnapshot)
local bootstrapLog = logger:ForModule("ServerBootstrap")

local securityGuard = SecurityGuard.new({
	Config = serverConfig,
	Logger = logger,
	RequireExplicitEndpointPolicy = configSnapshot.Security.DefaultDenySensitiveOperations,
})

local eventBus = EventBus.new({
	ErrorReporter = logger:CreateEventBusErrorReporter(),
	Observer = if serverConfig:IsFeatureEnabled("EnableImportantEventLogging")
		then logger:CreateEventBusObserver()
		else nil,
})

-- Nenhum contrato de evento ficticio de gameplay e registrado nesta etapa.
-- Contratos de eventos reais deverao ser registrados via `eventBus:RegisterEvent(...)` antes de `core:Init()`.

local networkTransport = RobloxNetworkTransport.new(configSnapshot.Networking.RemotesFolderName)
local traceNetworkRequests = configSnapshot.Networking.TraceIncomingRequests
	and serverConfig:IsFeatureEnabled("EnableVerboseNetworkDiagnostics")

local networkServer = NetworkServer.new(NetworkContracts, {
	Transport = networkTransport,
	ErrorReporter = logger:CreateNetworkErrorReporter(),
	SecurityGuard = (securityGuard :: unknown) :: NetworkServer.SecurityGuardApi,
	OperationObserver = if traceNetworkRequests
		then function(traceEvent)
			logger:Debug("NetworkServer", `Requisicao processada: {traceEvent.Endpoint}`, {
				Endpoint = traceEvent.Endpoint,
				SenderKey = traceEvent.SenderKey,
				Ok = traceEvent.Ok,
				ErrorCode = traceEvent.ErrorCode,
				DurationMs = traceEvent.DurationMs,
			}, traceEvent.Endpoint, traceEvent.RequestId)
		end
		else nil,
})

-- Nenhum endpoint de gameplay ficticio e registrado nesta etapa.
-- Endpoints reais deverao ser registrados explicitamente aqui (ou na composicao da respectiva fase)
-- antes de `core:Init()`, sempre com `RateLimit`, `RequestSchema` e `EndpointSecurityPolicy` explicitos.

-- Lista explicita e ordenada de servicos a registrar na inicializacao do servidor.
-- `EventBus` inicializa antes de `NetworkServer` e encerra depois no `Stop()` (ordem reversa).
local ORDERED_SERVICES: { GameCore.ServiceDefinition } = {
	eventBus:CreateService(),
	networkServer:CreateService(),
}

local core = GameCore.new({
	Config = (configSnapshot :: unknown) :: { [string]: unknown },
	ErrorReporter = logger:CreateGameCoreErrorReporter(),
	Logger = logger,
})

local diagnostics = DevDiagnostics.new({
	Config = serverConfig,
	Logger = logger,
	GameCore = core,
	NetworkServer = networkServer,
	EventBus = eventBus,
	Authorizer = securityGuard:CreateDiagnosticsAuthorizer(),
})

local bootSpan = bootstrapLog.StartOperation("ServerBoot", {
	Environment = serverConfig:GetEnvironment(),
	IsStudio = serverConfig:IsStudio(),
	ServicesCount = #ORDERED_SERVICES,
})

for _, service in ORDERED_SERVICES do
	local registerResult = core:Register(service)
	if not registerResult.Ok then
		local message = if registerResult.Error ~= nil
			then GameCore.FormatError(registerResult.Error)
			else "[ServerBootstrap] Falha ao registrar servico no GameCore."
		bootSpan.Fail({
			Code = "BOOTSTRAP_REGISTER_FAILED",
			Module = "ServerBootstrap",
			Operation = "Register",
			Detail = message,
		})
		error(message)
	end
end

local initResult = core:Init()
if not initResult.Ok then
	core:Stop()
	local message = if initResult.Error ~= nil
		then GameCore.FormatError(initResult.Error)
		else "[ServerBootstrap] Falha ao inicializar o GameCore."
	bootSpan.Fail({
		Code = "BOOTSTRAP_INIT_FAILED",
		Module = "ServerBootstrap",
		Operation = "Init",
		Detail = message,
	})
	error(message)
end

local startResult = core:Start()
if not startResult.Ok then
	core:Stop()
	local message = if startResult.Error ~= nil
		then GameCore.FormatError(startResult.Error)
		else "[ServerBootstrap] Falha ao iniciar o GameCore."
	bootSpan.Fail({
		Code = "BOOTSTRAP_START_FAILED",
		Module = "ServerBootstrap",
		Operation = "Start",
		Detail = message,
	})
	error(message)
end

local bootTrace = bootSpan.Succeed({
	CoreState = core:GetState(),
})

bootstrapLog.Info("Bootstrap do servidor concluido.", {
	Environment = serverConfig:GetEnvironment(),
	CoreState = core:GetState(),
	ServicesCount = #ORDERED_SERVICES,
	DiagnosticsEnabled = diagnostics:IsEnabled(),
	DefaultDenyEnabled = configSnapshot.Security.DefaultDenySensitiveOperations,
	DurationMs = bootTrace.DurationMs,
}, "ServerBoot", bootTrace.TraceId)

game:BindToClose(function()
	local currentState = core:GetState()
	if currentState == "Running" or currentState == "Initialized" or currentState == "Failed" then
		local stopSpan = bootstrapLog.StartOperation("ServerShutdown", {
			StateBeforeStop = currentState,
		})
		local stopResult = core:Stop()
		if stopResult.Ok then
			stopSpan.Succeed({
				StateAfterStop = core:GetState(),
			})
		else
			stopSpan.Fail({
				Code = "BOOTSTRAP_STOP_FAILED",
				Module = "ServerBootstrap",
				Operation = "Stop",
				Detail = `Falhas ao encerrar servicos: {#stopResult.Errors}`,
			})
		end
	end
end)
