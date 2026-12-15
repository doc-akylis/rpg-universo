--!strict

--[=[
	Ponto de entrada do servidor (ARC-002 — Game Core + ARC-003 — Networking + ARC-004 — EventBus).

	Responsabilidades:
	- Instanciar o `GameCore`, o `EventBus` (ARC-004) e a infraestrutura de `NetworkServer` (ARC-003).
	- Registrar os servicos do servidor em ordem explicita.
	- Executar o ciclo de vida `Init` -> `Start`, interrompendo o boot com erro contextual em caso de falha.
	- Vincular `Stop` ao encerramento do servidor via `game:BindToClose`.

	Divisao de responsabilidades com tarefas futuras (nao implementadas nesta entrega):
	- ARC-003 (integrada): contratos compartilhados, registro explicito de remotes, validacao de formato,
	  respostas padronizadas e mecanismo generico configuravel de frequencia por endpoint.
	- ARC-004 (integrada): barramento interno sincrono em memoria com contratos e ciclo de vida.
	- ARC-005: configuracao central por ambiente e feature flags.
	- ARC-006: logging estruturado (atualmente usa o reporter padrao do GameCore, EventBus e NetworkServer).
	- ARC-007: politicas especificas de seguranca, autorizacao/permissoes e regras especificas de gameplay.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local ContractsFolder = SharedFolder:WaitForChild("Contracts")
local NetworkContracts = require(ContractsFolder:WaitForChild("NetworkContracts") :: ModuleScript)

local CoreFolder = ServerScriptService:WaitForChild("Core")
local EventBus = require(CoreFolder:WaitForChild("EventBus") :: ModuleScript)
local GameCore = require(CoreFolder:WaitForChild("GameCore") :: ModuleScript)
local NetworkServer = require(CoreFolder:WaitForChild("NetworkServer") :: ModuleScript)
local RobloxNetworkTransport =
	require(CoreFolder:WaitForChild("RobloxNetworkTransport") :: ModuleScript)

local eventBus = EventBus.new()

-- Nenhum contrato de evento ficticio de gameplay e registrado nesta etapa.
-- Contratos de eventos reais deverao ser registrados via `eventBus:RegisterEvent(...)` antes de `core:Init()`.

local networkTransport = RobloxNetworkTransport.new("Remotes")
local networkServer = NetworkServer.new(NetworkContracts, {
	Transport = networkTransport,
})

-- Nenhum endpoint de gameplay ficticio e registrado nesta etapa.
-- Endpoints reais deverao ser registrados explicitamente aqui (ou na composicao da respectiva fase)
-- antes de `core:Init()`, sempre com `RateLimit` e `RequestSchema` explicitos no contrato.

-- Lista explicita e ordenada de servicos a registrar na inicializacao do servidor.
-- `EventBus` inicializa antes de `NetworkServer` e encerra depois no `Stop()` (ordem reversa).
local ORDERED_SERVICES: { GameCore.ServiceDefinition } = {
	eventBus:CreateService(),
	networkServer:CreateService(),
}

local core = GameCore.new()

for _, service in ORDERED_SERVICES do
	local registerResult = core:Register(service)
	if not registerResult.Ok then
		local message = if registerResult.Error ~= nil
			then GameCore.FormatError(registerResult.Error)
			else "[ServerBootstrap] Falha ao registrar servico no GameCore."
		error(message)
	end
end

local initResult = core:Init()
if not initResult.Ok then
	core:Stop()
	local message = if initResult.Error ~= nil
		then GameCore.FormatError(initResult.Error)
		else "[ServerBootstrap] Falha ao inicializar o GameCore."
	error(message)
end

local startResult = core:Start()
if not startResult.Ok then
	core:Stop()
	local message = if startResult.Error ~= nil
		then GameCore.FormatError(startResult.Error)
		else "[ServerBootstrap] Falha ao iniciar o GameCore."
	error(message)
end

game:BindToClose(function()
	local currentState = core:GetState()
	if currentState == "Running" or currentState == "Initialized" or currentState == "Failed" then
		core:Stop()
	end
end)
