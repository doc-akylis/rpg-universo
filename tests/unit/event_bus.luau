--!strict

--[=[
	Testes unitarios da ARC-004 (Sistema de eventos interno — EventBus):
	contratos, publicacao, multiplos assinantes, cancelamento idempotente, erros de assinantes,
	observador opcional de eventos importantes, ciclo de vida integrado ao GameCore,
	metadados do envelope (TDD §17) e validacao de payload.
	Executavel fora do Roblox Studio via Lune (`lune run tests/unit/event_bus.luau`).
]=]

local process = require("@lune/process")
local stdio = require("@lune/stdio")

local EventBus = require("../../src/ServerScriptService/Core/EventBus")
local GameCore = require("../../src/ServerScriptService/Core/GameCore")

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

local function createCapturingBus(
	options: EventBus.EventBusOptions?
): (EventBus.EventBusInstance, { EventBus.EventError })
	local reportedErrors: { EventBus.EventError } = {}
	local merged: EventBus.EventBusOptions = {
		Clock = if options ~= nil then options.Clock else nil,
		IdGenerator = if options ~= nil then options.IdGenerator else nil,
		Observer = if options ~= nil then options.Observer else nil,
		ObserveAll = if options ~= nil then options.ObserveAll else nil,
		ErrorReporter = function(err: EventBus.EventError)
			table.insert(reportedErrors, err)
		end,
	}
	return EventBus.new(merged), reportedErrors
end

local function acceptAllTables(payload: { [string]: unknown }): (boolean, string?)
	return type(payload) == "table", nil
end

testCase("Valida registro explicito de contratos, duplicatas e estado Idle", function()
	local bus, reportedErrors = createCapturingBus()

	local validContract: EventBus.EventContract = {
		Type = "System.SampleEvent",
		Version = 1,
		Scope = "Server",
		Important = true,
		ValidatePayload = acceptAllTables,
	}

	assert(bus:RegisterEvent(validContract).Ok, "Contrato valido deve registrar")
	local stored = bus:GetContract("System.SampleEvent")
	assert(stored ~= nil and table.isfrozen(stored), "Contrato armazenado deve estar congelado")
	assert(stored.Version == 1 and stored.Scope == "Server", "Metadados do contrato preservados")

	local duplicate = bus:RegisterEvent(validContract)
	assert(
		not duplicate.Ok
			and duplicate.Error ~= nil
			and duplicate.Error.Code == "DUPLICATE_EVENT_TYPE",
		"Tipo duplicado deve falhar com DUPLICATE_EVENT_TYPE"
	)

	local invalidType = bus:RegisterEvent({
		Type = "invalid name with spaces",
		Version = 1,
		Scope = "Server",
		ValidatePayload = acceptAllTables,
	})
	assert(
		not invalidType.Ok
			and invalidType.Error ~= nil
			and invalidType.Error.Code == "INVALID_CONTRACT",
		"Type com espacos deve falhar com INVALID_CONTRACT"
	)

	local invalidVersion = bus:RegisterEvent({
		Type = "System.BadVersion",
		Version = 0,
		Scope = "Server",
		ValidatePayload = acceptAllTables,
	})
	assert(
		not invalidVersion.Ok
			and invalidVersion.Error ~= nil
			and invalidVersion.Error.Code == "INVALID_CONTRACT",
		"Version < 1 deve falhar com INVALID_CONTRACT"
	)

	local invalidScope = bus:RegisterEvent(({
		Type = "System.BadScope",
		Version = 1,
		Scope = "UnknownScope",
		ValidatePayload = acceptAllTables,
	} :: unknown) :: EventBus.EventContract)
	assert(
		not invalidScope.Ok
			and invalidScope.Error ~= nil
			and invalidScope.Error.Code == "INVALID_CONTRACT",
		"Scope invalido deve falhar com INVALID_CONTRACT"
	)

	local missingValidator = bus:RegisterEvent(({
		Type = "System.NoValidator",
		Version = 1,
		Scope = "Session",
	} :: unknown) :: EventBus.EventContract)
	assert(
		not missingValidator.Ok
			and missingValidator.Error ~= nil
			and missingValidator.Error.Code == "INVALID_CONTRACT",
		"Contrato sem ValidatePayload deve falhar com INVALID_CONTRACT"
	)

	assert(bus:Init().Ok, "Init deve suceder")
	local lateRegister = bus:RegisterEvent({
		Type = "System.Late",
		Version = 1,
		Scope = "Server",
		ValidatePayload = acceptAllTables,
	})
	assert(
		not lateRegister.Ok
			and lateRegister.Error ~= nil
			and lateRegister.Error.Code == "INVALID_STATE",
		"Registro apos Init deve falhar com INVALID_STATE"
	)
	assert(#reportedErrors == 6, `Esperado 6 erros reportados, obtido {#reportedErrors}`)
end)

testCase("Constroi envelope TDD §17 com metadados injetaveis e payload congelado", function()
	local currentTime = 1735000000
	local seq = 0
	local bus, reportedErrors = createCapturingBus({
		Clock = function()
			return currentTime
		end,
		IdGenerator = function()
			seq += 1
			return `custom-id-{seq}`
		end,
	})

	assert(
		bus:RegisterEvent({
			Type = "Test.Metadata",
			Version = 2,
			Scope = "Individual",
			ValidatePayload = function(payload)
				return type(payload.Name) == "string", "Name obrigatorio"
			end,
		}).Ok,
		"Registro Test.Metadata"
	)
	assert(bus:Init().Ok and bus:Start().Ok, "Init e Start")

	local receivedEnvelope: EventBus.EventEnvelope? = nil
	local sub = bus:Subscribe("Test.Metadata", function(envelope)
		receivedEnvelope = envelope
		assert(table.isfrozen(envelope), "Envelope deve estar congelado")
		assert(table.isfrozen(envelope.Payload), "Payload raiz deve estar congelado")
		local nested = envelope.Payload.Nested :: { [string]: unknown }
		assert(table.isfrozen(nested), "Subtabela do payload deve estar congelada")
		local okMutate = pcall(function()
			nested.Flag = false
		end)
		assert(not okMutate, "Assinante nao pode mutar payload recebido")
	end, "MetadataListener")
	assert(sub.Ok, "Subscribe deve suceder")

	local nestedSource = { Flag = true }
	local sourcePayload: { [string]: unknown } = {
		Name = "original",
		Nested = nestedSource,
	}

	local result = bus:Publish("Test.Metadata", "TestOriginService", sourcePayload)
	assert(
		result.Ok and result.DeliveredCount == 1 and result.FailedCount == 0,
		"Publish deve suceder"
	)

	-- Mutar payload original apos publicar nao deve alterar o envelope congelado.
	assert(not table.isfrozen(sourcePayload), "Payload do publicador nao deve ser congelado")
	sourcePayload.Name = "alterado"
	nestedSource.Flag = false

	assert(receivedEnvelope ~= nil, "Assinante deve ter recebido o envelope")
	local env = receivedEnvelope :: EventBus.EventEnvelope
	assert(env.Id == "custom-id-1", "Id deve vir do IdGenerator injetavel")
	assert(env.Type == "Test.Metadata", "Type deve corresponder ao contrato")
	assert(env.Version == 2, "Version deve corresponder ao contrato")
	assert(env.Origin == "TestOriginService", "Origin deve corresponder ao publicador")
	assert(env.Timestamp == 1735000000, "Timestamp deve vir do Clock injetavel")
	assert(env.Scope == "Individual", "Scope deve corresponder ao contrato")
	assert(env.Payload.Name == "original", "Copia do payload deve ficar isolada de mutacao externa")
	assert(
		(env.Payload.Nested :: { Flag: boolean }).Flag == true,
		"Subtabela congelada deve permanecer imutavel"
	)
	assert(#reportedErrors == 0, "Nenhum erro esperado")
end)

testCase("Valida payload, origem e metadados rejeitando entregas invalidas", function()
	local badClock = false
	local badId = false
	local bus, reportedErrors = createCapturingBus({
		Clock = function()
			if badClock then
				return 0 / 0
			end
			return 1000
		end,
		IdGenerator = function()
			if badId then
				return "   "
			end
			return "id-1"
		end,
	})

	assert(
		bus:RegisterEvent({
			Type = "Test.Strict",
			Version = 1,
			Scope = "Session",
			ValidatePayload = function(payload)
				if payload.Crash == true then
					error("validator-crash")
				end
				if type(payload.Value) ~= "number" or (payload.Value :: number) <= 0 then
					return false, "Value deve ser numero > 0"
				end
				return true, nil
			end,
		}).Ok,
		"Registro Test.Strict"
	)
	assert(bus:Init().Ok and bus:Start().Ok, "Init e Start")

	local callCount = 0
	assert(
		bus:Subscribe("Test.Strict", function()
			callCount += 1
		end).Ok,
		"Subscribe"
	)

	local unknownResp = bus:Publish("Test.Unknown", "Origin", {})
	assert(
		not unknownResp.Ok and unknownResp.Errors[1].Code == "UNKNOWN_EVENT_TYPE",
		"Evento nao registrado deve falhar com UNKNOWN_EVENT_TYPE"
	)

	local badOrigin = bus:Publish("Test.Strict", "   ", { Value = 1 })
	assert(
		not badOrigin.Ok and badOrigin.Errors[1].Code == "INVALID_ORIGIN",
		"Origem vazia deve falhar com INVALID_ORIGIN"
	)

	local nonTablePayload =
		bus:Publish("Test.Strict", "Origin", ("nao-tabela" :: unknown) :: { [string]: unknown })
	assert(
		not nonTablePayload.Ok and nonTablePayload.Errors[1].Code == "INVALID_PAYLOAD",
		"Payload nao-tabela deve falhar com INVALID_PAYLOAD"
	)

	local rejectedPayload = bus:Publish("Test.Strict", "Origin", { Value = -5 })
	assert(
		not rejectedPayload.Ok
			and rejectedPayload.Errors[1].Code == "INVALID_PAYLOAD"
			and rejectedPayload.Errors[1].Detail == "Value deve ser numero > 0",
		"Payload rejeitado pelo contrato deve reportar INVALID_PAYLOAD com motivo"
	)

	local crashingValidator = bus:Publish("Test.Strict", "Origin", { Crash = true })
	assert(
		not crashingValidator.Ok and crashingValidator.Errors[1].Code == "INVALID_PAYLOAD",
		"Excecao no validador deve ser capturada como INVALID_PAYLOAD"
	)

	badClock = true
	local badClockResp = bus:Publish("Test.Strict", "Origin", { Value = 10 })
	assert(
		not badClockResp.Ok and badClockResp.Errors[1].Code == "INVALID_METADATA",
		"Timestamp NaN deve falhar com INVALID_METADATA"
	)
	badClock = false

	badId = true
	local badIdResp = bus:Publish("Test.Strict", "Origin", { Value = 10 })
	assert(
		not badIdResp.Ok and badIdResp.Errors[1].Code == "INVALID_METADATA",
		"ID vazio deve falhar com INVALID_METADATA"
	)
	badId = false

	assert(callCount == 0, "Assinante nao deve ser chamado quando publicacao falha na validacao")
	assert(#reportedErrors == 7, `Esperado 7 erros reportados, obtido {#reportedErrors}`)
end)

testCase("Entrega para multiplos assinantes e suporta cancelamento idempotente", function()
	local bus, reportedErrors = createCapturingBus()
	assert(
		bus:RegisterEvent({
			Type = "Test.Multi",
			Version = 1,
			Scope = "Server",
			ValidatePayload = acceptAllTables,
		}).Ok,
		"Registro Test.Multi"
	)
	assert(bus:Init().Ok and bus:Start().Ok, "Init e Start")

	local order: { string } = {}
	local unsubThird: (() -> ())? = nil

	local sub1 = bus:Subscribe("Test.Multi", function(env)
		table.insert(order, `sub1:{env.Id}`)
		-- Cancela sub3 durante a entrega para verificar seguranca de cancelamento em voo.
		if env.Payload.CancelThird == true and unsubThird ~= nil then
			local detachThird = unsubThird
			detachThird()
		end
	end, "Sub1")
	local sub2 = bus:Subscribe("Test.Multi", function(env)
		table.insert(order, `sub2:{env.Id}`)
	end, "Sub2")
	local sub3 = bus:Subscribe("Test.Multi", function(env)
		table.insert(order, `sub3:{env.Id}`)
	end, "Sub3")

	assert(sub1.Ok and sub2.Ok and sub3.Ok, "Todas as inscricoes devem suceder")
	assert(bus:GetSubscriberCount("Test.Multi") == 3, "Deve haver 3 assinantes")
	unsubThird = sub3.Unsubscribe

	local pub1 = bus:Publish("Test.Multi", "Publisher", {})
	assert(pub1.Ok and pub1.DeliveredCount == 3, "1a publicacao deve entregar aos 3 assinantes")

	-- Cancelamento idempotente do sub2.
	local detach2 = sub2.Unsubscribe :: () -> ()
	detach2()
	detach2()
	assert(
		bus:GetSubscriberCount("Test.Multi") == 2,
		"Cancelamento idempotente remove apenas 1 vez"
	)

	-- Na 2a publicacao, sub1 cancela sub3 durante o disparo; apenas sub1 deve receber.
	local pub2 = bus:Publish("Test.Multi", "Publisher", { CancelThird = true })
	assert(pub2.Ok and pub2.DeliveredCount == 1, "sub3 cancelado durante disparo nao deve executar")
	assert(bus:GetSubscriberCount("Test.Multi") == 1, "Deve restar apenas sub1")

	assert(
		#order == 4
			and order[1] == "sub1:evt-1"
			and order[2] == "sub2:evt-1"
			and order[3] == "sub3:evt-1"
			and order[4] == "sub1:evt-2",
		"Ordem de entrega e cancelamento em voo inesperada"
	)
	assert(#reportedErrors == 0, "Nenhum erro esperado")
end)

testCase("Isola falha de assinante e reporta erro com contexto sem interromper demais", function()
	local bus, reportedErrors = createCapturingBus()
	assert(
		bus:RegisterEvent({
			Type = "Test.Fault",
			Version = 1,
			Scope = "Group",
			ValidatePayload = acceptAllTables,
		}).Ok,
		"Registro Test.Fault"
	)
	assert(bus:Init().Ok and bus:Start().Ok, "Init e Start")

	local calls: { string } = {}
	assert(
		bus:Subscribe("Test.Fault", function()
			table.insert(calls, "first")
		end, "First").Ok,
		"Sub First"
	)
	assert(
		bus:Subscribe("Test.Fault", function()
			table.insert(calls, "broken")
			error("falha-assinante-meio")
		end, "Broken").Ok,
		"Sub Broken"
	)
	assert(
		bus:Subscribe("Test.Fault", function()
			table.insert(calls, "last")
		end, "Last").Ok,
		"Sub Last"
	)

	local pub = bus:Publish("Test.Fault", "Origin", {})
	assert(not pub.Ok, "Publish deve sinalizar Ok=false quando um assinante falha")
	assert(pub.DeliveredCount == 2 and pub.FailedCount == 1, "Deve entregar a 2 e falhar em 1")
	assert(
		#calls == 3 and calls[1] == "first" and calls[2] == "broken" and calls[3] == "last",
		"Falha no assinante do meio nao deve impedir entrega ao ultimo"
	)
	assert(#reportedErrors == 1 and #pub.Errors == 1, "Erro deve ser reportado e retornado")
	local err = reportedErrors[1]
	assert(
		err.Code == "SUBSCRIBER_FAILED"
			and err.EventType == "Test.Fault"
			and err.EventId == "evt-1"
			and err.SubscriberId ~= nil
			and string.find(err.SubscriberId, "Broken", 1, true) ~= nil
			and err.Detail ~= nil
			and string.find(err.Detail, "falha-assinante-meio", 1, true) ~= nil,
		"Erro de assinante deve conter tipo, ID do evento, assinante e detalhe"
	)
end)

testCase("Rastreia eventos importantes via Observer opcional sem bloquear assinantes", function()
	local observedIds: { string } = {}
	local failObserver = false

	local bus, reportedErrors = createCapturingBus({
		Observer = function(envelope)
			if failObserver then
				error("observer-boom")
			end
			table.insert(observedIds, `{envelope.Type}:{envelope.Id}`)
		end,
	})

	assert(
		bus:RegisterEvent({
			Type = "Test.Regular",
			Version = 1,
			Scope = "Session",
			Important = false,
			ValidatePayload = acceptAllTables,
		}).Ok,
		"Registro Regular"
	)
	assert(
		bus:RegisterEvent({
			Type = "Test.Important",
			Version = 1,
			Scope = "Regional",
			Important = true,
			ValidatePayload = acceptAllTables,
		}).Ok,
		"Registro Important"
	)
	assert(bus:Init().Ok and bus:Start().Ok, "Init e Start")

	local deliveredImportant = 0
	assert(
		bus:Subscribe("Test.Important", function()
			deliveredImportant += 1
		end).Ok,
		"Sub Important"
	)

	assert(bus:Publish("Test.Regular", "Origin", {}).Ok, "Publish Regular")
	assert(#observedIds == 0, "Observer padrao nao deve rastrear evento nao importante")

	assert(bus:Publish("Test.Important", "Origin", {}).Ok, "Publish Important")
	assert(
		#observedIds == 1 and observedIds[1] == "Test.Important:evt-2",
		"Observer deve rastrear evento marcado como Important"
	)

	failObserver = true
	local pubObsFail = bus:Publish("Test.Important", "Origin", {})
	assert(
		pubObsFail.Ok == true,
		"Falha apenas no Observer nao deve marcar falha de entrega (Ok deve permanecer true)"
	)
	assert(
		pubObsFail.ObserverOk == false,
		"Falha no Observer deve sinalizar ObserverOk = false separadamente da entrega"
	)
	assert(
		pubObsFail.DeliveredCount == 1 and pubObsFail.FailedCount == 0,
		"Entrega ao assinante deve contabilizar sucesso mesmo com falha no Observer"
	)
	assert(deliveredImportant == 2, "Falha no Observer nao deve interromper entrega aos assinantes")
	assert(
		#pubObsFail.Errors == 1 and pubObsFail.Errors[1].Code == "OBSERVER_FAILED",
		"OBSERVER_FAILED deve continuar presente em Errors"
	)
	assert(
		#reportedErrors == 1 and reportedErrors[1].Code == "OBSERVER_FAILED",
		"Falha no Observer deve reportar OBSERVER_FAILED ao ErrorReporter"
	)

	-- Quando Observer e um assinante falham juntos, Ok=false e ObserverOk=false.
	assert(
		bus:Subscribe("Test.Important", function()
			error("assinante-falhou-junto")
		end, "BrokenWithObs").Ok,
		"Sub BrokenWithObs"
	)
	local pubBothFail = bus:Publish("Test.Important", "Origin", {})
	assert(
		not pubBothFail.Ok
			and not pubBothFail.ObserverOk
			and pubBothFail.DeliveredCount == 1
			and pubBothFail.FailedCount == 1
			and #pubBothFail.Errors == 2,
		"Falha combinada deve reportar Ok=false, ObserverOk=false e ambos os erros"
	)
end)

testCase("Protege chamadas ao ErrorReporter para que excecoes nao interrompam entregas", function()
	local reporterCalls = 0
	local bus = EventBus.new({
		Observer = function()
			error("observer-falhou")
		end,
		ErrorReporter = function()
			reporterCalls += 1
			error("reporter-quebrado")
		end,
	})

	assert(
		bus:RegisterEvent({
			Type = "Test.Resilient",
			Version = 1,
			Scope = "Server",
			Important = true,
			ValidatePayload = acceptAllTables,
		}).Ok,
		"Registro Test.Resilient"
	)

	-- Mesmo em erro de RegisterEvent (duplicata), excecao no ErrorReporter nao deve derrubar a chamada.
	local dupOk, dupResult = pcall(function()
		return bus:RegisterEvent({
			Type = "Test.Resilient",
			Version = 1,
			Scope = "Server",
			ValidatePayload = acceptAllTables,
		})
	end)
	assert(dupOk and not dupResult.Ok, "Falha no ErrorReporter em RegisterEvent deve ser contida")

	assert(bus:Init().Ok and bus:Start().Ok, "Init e Start")

	local received: { string } = {}
	assert(
		bus:Subscribe("Test.Resilient", function()
			table.insert(received, "sub1-broken")
			error("assinante-1-falhou")
		end, "Sub1").Ok,
		"Sub1"
	)
	assert(
		bus:Subscribe("Test.Resilient", function()
			table.insert(received, "sub2-ok")
		end, "Sub2").Ok,
		"Sub2"
	)
	assert(
		bus:Subscribe("Test.Resilient", function()
			table.insert(received, "sub3-ok")
		end, "Sub3").Ok,
		"Sub3"
	)

	local callOk, pub = pcall(function()
		return bus:Publish("Test.Resilient", "Origin", {})
	end)
	assert(callOk, "Publish nao deve lancar excecao mesmo quando ErrorReporter falha")
	assert(
		not pub.Ok
			and not pub.ObserverOk
			and pub.DeliveredCount == 2
			and pub.FailedCount == 1
			and #pub.Errors == 2,
		"Todos os assinantes saudaveis devem receber o evento apesar das falhas no ErrorReporter"
	)
	assert(
		#received == 3
			and received[1] == "sub1-broken"
			and received[2] == "sub2-ok"
			and received[3] == "sub3-ok",
		"Assinantes subsequentes nao devem ser interrompidos por falha no ErrorReporter"
	)
	assert(
		reporterCalls == 3,
		`ErrorReporter deveria ter sido acionado 3 vezes, obtido {reporterCalls}`
	)
end)

testCase(
	"Integra ciclo de vida ao GameCore, limpa inscricoes no Stop e isola instancias",
	function()
		local busA, errorsA = createCapturingBus()
		local busB = createCapturingBus()

		assert(
			busA:RegisterEvent({
				Type = "Lifecycle.Event",
				Version = 1,
				Scope = "Server",
				ValidatePayload = acceptAllTables,
			}).Ok,
			"Registro Lifecycle.Event em busA"
		)

		-- Instancia busB nao compartilha estado global com busA.
		assert(
			busB:GetContract("Lifecycle.Event") == nil,
			"Instancias nao devem compartilhar estado"
		)

		-- Inscricao e publicacao em Idle devem ser rejeitadas.
		local subIdle = busA:Subscribe("Lifecycle.Event", function() end)
		assert(
			not subIdle.Ok and subIdle.Error ~= nil and subIdle.Error.Code == "INVALID_STATE",
			"Idle"
		)
		local pubIdle = busA:Publish("Lifecycle.Event", "Origin", {})
		assert(not pubIdle.Ok and pubIdle.Errors[1].Code == "INVALID_STATE", "Publish em Idle")

		local core = GameCore.new({ ErrorReporter = function() end })
		assert(core:Register(busA:CreateService()).Ok, "Registro EventBus no GameCore")
		assert(core:Init().Ok, "GameCore Init")
		assert(
			busA:GetState() == "Initialized",
			"EventBus deve estar Initialized apos GameCore.Init"
		)

		-- Inscricao e permitida em Initialized, mas publicacao exige Running.
		local received = 0
		local subInInit = busA:Subscribe("Lifecycle.Event", function()
			received += 1
		end, "InitListener")
		assert(
			subInInit.Ok and busA:GetSubscriberCount() == 1,
			"Subscribe permitido em Initialized"
		)

		local pubInInit = busA:Publish("Lifecycle.Event", "Origin", {})
		assert(
			not pubInInit.Ok and pubInInit.Errors[1].Code == "INVALID_STATE",
			"Publish em Initialized"
		)

		assert(core:Start().Ok, "GameCore Start")
		assert(busA:GetState() == "Running", "EventBus deve estar Running apos GameCore.Start")
		assert(
			busA:Publish("Lifecycle.Event", "Origin", {}).Ok and received == 1,
			"Publish em Running"
		)

		-- Stop via GameCore limpa todas as inscricoes e impede novas operacoes.
		assert(core:Stop().Ok, "GameCore Stop")
		assert(busA:GetState() == "Stopped", "EventBus deve estar Stopped apos GameCore.Stop")
		assert(
			busA:GetSubscriberCount() == 0,
			"Stop deve limpar todas as inscricoes prevenindo vazamento"
		)

		-- Chamar unsubscribe antigo apos Stop continua seguro e idempotente.
		local detachOld = subInInit.Unsubscribe :: () -> ()
		detachOld()

		local subAfterStop = busA:Subscribe("Lifecycle.Event", function() end)
		assert(
			not subAfterStop.Ok
				and subAfterStop.Error ~= nil
				and subAfterStop.Error.Code == "INVALID_STATE",
			"Subscribe apos Stop deve falhar"
		)
		local pubAfterStop = busA:Publish("Lifecycle.Event", "Origin", {})
		assert(
			not pubAfterStop.Ok and pubAfterStop.Errors[1].Code == "INVALID_STATE",
			"Publish apos Stop"
		)
		assert(#errorsA == 5, `Esperado 5 erros de estado capturados, obtido {#errorsA}`)
	end
)

stdio.write(`\nResumo testes unitarios EventBus (Lune): {passed} passaram, {failed} falharam.\n`)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
