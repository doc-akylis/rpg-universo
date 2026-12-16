--!strict

--[=[
	Testes unitarios da ARC-006 (Logging estruturado, niveis de severidade, contexto de erros,
	sanitizacao, rastreamento de operacoes, integracao com GameCore/EventBus/NetworkServer e
	ferramentas administrativas de diagnostico `DevDiagnostics`).
	Executavel fora do Roblox Studio via Lune (`lune run tests/unit/logging.luau`).
]=]

local process = require("@lune/process")
local stdio = require("@lune/stdio")

local DevDiagnostics = require("../../src/ServerScriptService/Core/DevDiagnostics")
local EventBus = require("../../src/ServerScriptService/Core/EventBus")
local GameCore = require("../../src/ServerScriptService/Core/GameCore")
local Logger = require("../../src/ServerScriptService/Core/Logger")
local NetworkContracts = require("../../src/ReplicatedStorage/Shared/Contracts/NetworkContracts")
local NetworkServer = require("../../src/ServerScriptService/Core/NetworkServer")
local ServerConfig = require("../../src/ServerScriptService/Core/ServerConfig")
local ServerConfigDefinitions =
	require("../../src/ServerStorage/ServerOnlyData/ServerConfigDefinitions")
local SharedConfig = require("../../src/ReplicatedStorage/Shared/Config/SharedConfig")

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

testCase("Filtra por nivel de severidade, mantem ring buffer e preserva imutabilidade", function()
	local nowWall = 1735000100
	local sinkLines: { string } = {}
	local logger = Logger.new({
		Environment = "Test",
		MinLevel = "Info",
		MaxBufferEntries = 2,
		MirrorToRobloxOutput = false,
		Clock = function()
			return nowWall
		end,
		Sinks = {
			function(_entry, formattedLine)
				table.insert(sinkLines, formattedLine)
			end,
		},
	})

	assert(logger:Debug("ModA", "ignorado") == nil, "Debug abaixo de Info deve ser filtrado")
	local infoEntry = logger:Info("ModA", "inicializado", { Step = 1 }, "Init", "tr-1")
	assert(infoEntry ~= nil and infoEntry.Level == "Info", "Info deve ser emitido")
	assert(table.isfrozen(infoEntry :: Logger.LogEntry), "LogEntry deve estar congelado")
	assert(
		table.isfrozen((infoEntry :: Logger.LogEntry).Context :: { [string]: unknown }),
		"Context do LogEntry deve estar congelado"
	)

	local warnEntry = logger:Warn("ModB", "aviso", { Retry = 2 })
	local errEntry = logger:Error("ModC", "falha critica", {
		Code = "E_FAIL",
		Detail = "timeout",
	}, { Attempt = 3 }, "Save", "tr-2")

	assert(warnEntry ~= nil and errEntry ~= nil, "Warn e Error devem ser emitidos")

	-- Ring buffer de tamanho 2 deve preservar apenas os 2 ultimos (Warn e Error)
	local recent = logger:GetRecentLogs()
	assert(#recent == 2, `Ring buffer deve conter 2 entradas, obtido {#recent}`)
	assert(recent[1].Level == "Warn" and recent[2].Level == "Error", "Eviccao FIFO esperada")
	assert(table.isfrozen(recent), "Lista de logs recentes deve estar congelada")

	local errorsOnly = logger:GetRecentLogs(nil, "Error")
	assert(
		#errorsOnly == 1 and errorsOnly[1].ErrorContext ~= nil,
		"Filtro por nivel em GetRecentLogs"
	)
	assert(
		(errorsOnly[1].ErrorContext :: Logger.ErrorContext).Code == "E_FAIL",
		"ErrorContext.Code preservado"
	)

	local counts = logger:GetCounts()
	assert(
		counts.Debug == 0
			and counts.Info == 1
			and counts.Warn == 1
			and counts.Error == 1
			and counts.DroppedBelowMinLevel == 1,
		"Contadores por nivel e descartados devem conferir"
	)
	assert(#sinkLines == 3, "Sink deve ter recebido as 3 linhas emitidas")
	assert(
		string.find(sinkLines[3], "[Test][ERROR][ModC][op=Save][trace=tr-2][code=E_FAIL]", 1, true)
			~= nil,
		`Formato estruturado inesperado: {sinkLines[3]}`
	)
end)

testCase("Sanitiza chaves sensiveis, segredos literais, ciclos e mensagens longas", function()
	local fakePat = "ghp_" .. string.rep("K", 24)
	local cyclic: { [string]: unknown } = { Label = "ok" }
	cyclic.Self = cyclic

	local logger = Logger.new({
		Environment = "Development",
		MinLevel = "Debug",
		MaxMessageLength = 64,
		MaxContextDepth = 2,
		MaxContextKeys = 10,
		MirrorToRobloxOutput = false,
	})

	local entry = logger:Info("Auth", `Mensagem normal com {fakePat}`, {
		Password = "minha-senha-super-secreta",
		Api_Key = "12345",
		SessionToken = "abc",
		SafeField = "visivel",
		RawLeak = fakePat,
		Loop = cyclic,
		Fn = function() end,
	})
	assert(entry ~= nil, "Log deveria ser emitido")
	local e = entry :: Logger.LogEntry
	assert(e.Message == "[REDACTED_SECRET]", "Mensagem contendo segredo literal deve ser redigida")
	local ctx = e.Context :: { [string]: unknown }
	assert(ctx.Password == "[REDACTED]", "Chave Password deve ser redigida")
	assert(ctx.Api_Key == "[REDACTED]", "Chave Api_Key deve ser redigida")
	assert(ctx.SessionToken == "[REDACTED]", "Chave SessionToken deve ser redigida")
	assert(ctx.RawLeak == "[REDACTED_SECRET]", "Valor com segredo literal deve ser redigido")
	assert(ctx.SafeField == "visivel", "Campo seguro deve permanecer legivel")
	assert(ctx.Fn == "[function]", "Valor function deve ser convertido em marcador seguro")
	assert(
		(ctx.Loop :: { [string]: unknown }).Self == "[CYCLE]",
		"Ciclo no contexto deve ser neutralizado como [CYCLE]"
	)

	-- Mensagem longa sem segredo e truncada ao limite configurado
	local longMsg = string.rep("A", 120)
	local truncated = logger:Info("Trunc", longMsg)
	assert(truncated ~= nil and #(truncated :: Logger.LogEntry).Message == 64, "Mensagem truncada")
end)

testCase("Isola falha de sink para nunca interromper logging nem demais sinks", function()
	local goodSinkCount = 0
	local logger = Logger.new({
		Environment = "Development",
		MinLevel = "Debug",
		MirrorToRobloxOutput = false,
		Sinks = {
			function()
				error("sink-quebrado")
			end,
			function()
				goodSinkCount += 1
			end,
		},
	})

	local callOk, entry = pcall(function()
		return logger:Info("Resilience", "evento")
	end)
	assert(callOk and entry ~= nil, "Falha em sink nao deve lancar excecao")
	assert(goodSinkCount == 1, "Segundo sink saudavel deve continuar executando")
	assert(logger:GetCounts().SinkFailures == 1, "SinkFailures deve contabilizar falha")
end)

testCase("Rastreia operacoes com duracao deterministica, sucesso, falha e idempotencia", function()
	local mono = 10.0
	local wall = 1735000200
	local logger = Logger.new({
		Environment = "Development",
		MinLevel = "Debug",
		MirrorToRobloxOutput = false,
		AllowTraceRecording = true,
		MaxRecentTraces = 5,
		Clock = function()
			return wall
		end,
		MonotonicClock = function()
			return mono
		end,
	})

	local scoped = logger:ForModule("Bootstrap")
	local span = scoped.StartOperation("InitCore", { Phase = "Init" })
	assert(not span.IsClosed(), "Span ativo nao esta fechado")

	mono = 10.025
	wall = 1735000201
	local firstClose = span.Succeed({ Services = 2 })
	assert(span.IsClosed(), "Span deve ficar fechado apos Succeed")
	assert(firstClose.Status == "Succeeded", "Status Succeeded")
	assert(
		firstClose.DurationMs == 25,
		`Duracao esperada 25ms, obtido {tostring(firstClose.DurationMs)}`
	)

	-- Chamada repetida de Fail/Succeed deve ser idempotente e manter o primeiro resultado
	local secondClose = span.Fail({ Code = "LATE_FAIL" })
	assert(secondClose.Status == "Succeeded", "Fechamento do span deve ser idempotente")

	-- TraceOperation capturando excecao e gravando trace de falha
	mono = 20.0
	local okFail, errMsg, failTrace = scoped.TraceOperation("BrokenOp", function()
		mono = 20.01
		error("explosao-controlada")
	end)
	assert(not okFail, "TraceOperation deve capturar excecao e retornar false")
	assert(string.find(tostring(errMsg), "explosao-controlada", 1, true) ~= nil, "Erro retornado")
	assert(
		failTrace.Status == "Failed"
			and failTrace.ErrorCode == "OPERATION_FAILED"
			and failTrace.DurationMs == 10,
		"Trace de falha deve registrar codigo e duracao"
	)

	local traces = logger:GetRecentTraces()
	assert(#traces == 2, `Esperado 2 traces gravados, obtido {#traces}`)
end)

testCase("Integra Logger a ServerConfig, GameCore, EventBus e NetworkServer", function()
	local devConfig = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = true, PlaceId = 0 },
	})
	local logger = Logger.FromConfig(devConfig:GetSnapshot(), {
		MirrorToRobloxOutput = false,
	})

	-- 1. EventBus: erros + observador de eventos importantes
	local bus = EventBus.new({
		ErrorReporter = logger:CreateEventBusErrorReporter(),
		Observer = logger:CreateEventBusObserver(),
	})
	assert(
		bus:RegisterEvent({
			Type = "Audit.Important",
			Version = 1,
			Scope = "Server",
			Important = true,
			ValidatePayload = function(p)
				return type(p) == "table", nil
			end,
		}).Ok,
		"Registro evento importante"
	)

	-- 2. NetworkServer: erros de rate limit (Warn) e erro interno de handler (Error)
	local now = 1
	local net = NetworkServer.new(NetworkContracts, {
		Clock = function()
			return now
		end,
		ErrorReporter = logger:CreateNetworkErrorReporter(),
		OperationObserver = function(ev)
			logger:Debug("NetworkServer", `Req {ev.Endpoint}`, {
				Ok = ev.Ok,
				ErrorCode = ev.ErrorCode,
			}, ev.Endpoint, ev.RequestId)
		end,
	})
	assert(
		net:RegisterEndpoint({
			Name = "Test.Op",
			Kind = "RemoteEvent",
			Direction = "Bidirectional",
			RateLimit = { MaxRequests = 1, WindowSeconds = 10 },
			RequestSchema = {
				MaxFields = 1,
				MaxFieldNameLength = 16,
				MaxRequestIdLength = 16,
				Fields = {
					Boom = { Type = "boolean", Required = false },
				},
			},
		}, function(_sender, payload)
			if payload.Boom == true then
				error("falha-interna")
			end
			return NetworkContracts.Ok({ Done = true })
		end).Ok,
		"Registro endpoint Test.Op"
	)

	-- 3. GameCore integrando Config, Logger e servicos
	local core = GameCore.new({
		Config = (devConfig:GetSnapshot() :: unknown) :: { [string]: unknown },
		ErrorReporter = logger:CreateGameCoreErrorReporter(),
		Logger = logger,
	})
	assert(core:Register(bus:CreateService()).Ok, "Register EventBus")
	assert(core:Register(net:CreateService()).Ok, "Register NetworkServer")
	assert(core:Init().Ok and core:Start().Ok, "Init e Start")

	assert(bus:Publish("Audit.Important", "UnitTest", { Action = "test" }).Ok, "Publish importante")
	local sender = { UserId = 42 }
	assert(
		net:HandleIncoming("Test.Op", sender, { Payload = { Boom = true }, RequestId = "r1" }).Ok
			== false,
		"Excecao no handler deve retornar Ok=false"
	)
	assert(
		net:HandleIncoming("Test.Op", sender, { Payload = {}, RequestId = "r2" }).Ok == false,
		"Estouro de rate limit deve retornar Ok=false"
	)

	local logs = logger:GetRecentLogs()
	local sawImportantEvent = false
	local sawHandlerError = false
	local sawRateLimitWarn = false
	for _, entry in logs do
		if
			entry.Module == "EventBus"
			and entry.Level == "Info"
			and entry.Operation == "Audit.Important"
		then
			sawImportantEvent = true
		elseif
			entry.Module == "NetworkServer"
			and entry.Level == "Error"
			and entry.ErrorContext ~= nil
			and entry.ErrorContext.Code == "HANDLER_FAILED"
		then
			sawHandlerError = true
		elseif
			entry.Module == "NetworkServer"
			and entry.Level == "Warn"
			and entry.ErrorContext ~= nil
			and entry.ErrorContext.Code == "RATE_LIMITED"
		then
			sawRateLimitWarn = true
		end
	end
	assert(sawImportantEvent, "Observer do EventBus deve registrar evento importante no Logger")
	assert(sawHandlerError, "Excecao de handler deve logar Error com HANDLER_FAILED")
	assert(sawRateLimitWarn, "Estouro de rate limit deve logar Warn com RATE_LIMITED")

	-- 4. DevDiagnostics em Development gera relatorio completo e congelado
	local diag = DevDiagnostics.new({
		Config = devConfig,
		Logger = logger,
		GameCore = core,
		NetworkServer = net,
		EventBus = bus,
		Authorizer = function(actor)
			return type(actor) == "table" and (actor :: { Role: string? }).Role == "Developer",
				"Somente Developer"
		end,
	})
	assert(diag:IsEnabled() == true, "DevDiagnostics deve estar habilitado em Development")

	local denied = diag:GetHealthSnapshot({ Role = "Player" })
	assert(
		not denied.Ok and denied.Error ~= nil and denied.Error.Code == "UNAUTHORIZED",
		"DevDiagnostics deve respeitar Authorizer e bloquear ator sem permissao"
	)

	local allowed = diag:GetHealthSnapshot({ Role = "Developer" }, { MaxLogs = 5 })
	assert(allowed.Ok and allowed.Snapshot ~= nil, "Developer autorizado deve receber snapshot")
	local snap = allowed.Snapshot :: DevDiagnostics.HealthSnapshot
	assert(
		snap.Environment == "Development" and snap.CoreState == "Running",
		"Snapshot consistente"
	)
	assert(#snap.RegisteredEndpoints == 1 and #snap.RegisteredEvents == 1, "Contagens no snapshot")
	assert(table.isfrozen(snap), "Snapshot de diagnostico deve estar congelado")
	local report = DevDiagnostics.FormatReport(snap)
	assert(
		string.find(report, "[DevDiagnostics] Environment=Development", 1, true) ~= nil,
		"Relatorio"
	)

	assert(core:Stop().Ok, "Stop limpo")
end)

testCase("Desabilita DevDiagnostics e gravacao de traces em Production", function()
	local prodConfig = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = false, PlaceId = 555 },
	})
	local prodLogger = Logger.FromConfig(prodConfig:GetSnapshot(), {
		MirrorToRobloxOutput = false,
	})

	assert(prodLogger:GetMinLevel() == "Warn", "Production deve usar MinLevel Warn")
	assert(prodLogger:Info("Prod", "nao deve gravar") == nil, "Info filtrado em Production")

	local span = prodLogger:StartOperation("ProdOp", "Work")
	span.Succeed()
	assert(
		#prodLogger:GetRecentTraces() == 0,
		"Gravacao de traces deve ficar desligada em Production"
	)

	local prodDiag = DevDiagnostics.new({
		Config = prodConfig,
		Logger = prodLogger,
	})
	assert(prodDiag:IsEnabled() == false, "DevDiagnostics deve ficar desabilitado em Production")
	local res = prodDiag:GetHealthSnapshot({ Role = "Developer" })
	assert(
		not res.Ok and res.Error ~= nil and res.Error.Code == "DIAGNOSTICS_DISABLED",
		"Consulta de diagnostico em Production deve falhar com DIAGNOSTICS_DISABLED"
	)
end)

stdio.write(
	`\nResumo testes unitarios Logging e Diagnostico (Lune): {passed} passaram, {failed} falharam.\n`
)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
