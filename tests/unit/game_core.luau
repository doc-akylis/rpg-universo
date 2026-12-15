--!strict

--[=[
	Testes unitarios da primeira entrega da ARC-002 (Game Core):
	registro de servicos, ordem explicita do ciclo de vida (Init -> Start -> Stop)
	e reporte de erros com contexto.
	Executavel fora do Roblox Studio via Lune (`lune run tests/unit/game_core.luau`).
]=]

local process = require("@lune/process")
local stdio = require("@lune/stdio")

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

local function assertSequenceEquals(actual: { string }, expected: { string }, label: string)
	assert(
		#actual == #expected,
		`{label}: tamanho esperado {#expected}, obtido {#actual} ({table.concat(actual, ", ")})`
	)
	for index, expectedValue in expected do
		assert(
			actual[index] == expectedValue,
			`{label}[{index}]: esperado '{expectedValue}', obtido '{actual[index]}'`
		)
	end
end

local function createCapturingCore(
	config: { [string]: unknown }?
): (GameCore.GameCoreInstance, { GameCore.CoreError })
	local reportedErrors: { GameCore.CoreError } = {}
	local core = GameCore.new({
		ErrorReporter = function(coreError: GameCore.CoreError)
			table.insert(reportedErrors, coreError)
		end,
		Config = config,
	})
	return core, reportedErrors
end

testCase("Registra servicos e executa Init, Start em ordem e Stop em ordem reversa", function()
	local core, reportedErrors = createCapturingCore()
	local events: { string } = {}

	local function makeService(name: string): GameCore.ServiceDefinition
		return {
			Name = name,
			Init = function()
				table.insert(events, `Init:{name}`)
			end,
			Start = function()
				table.insert(events, `Start:{name}`)
			end,
			Stop = function()
				table.insert(events, `Stop:{name}`)
			end,
		}
	end

	assert(core:GetState() == "Idle", "Estado inicial deve ser Idle")
	assert(core:Register(makeService("Alpha")).Ok, "Registro de Alpha deve suceder")
	assert(core:Register(makeService("Beta")).Ok, "Registro de Beta deve suceder")
	assert(core:Register(makeService("Gamma")).Ok, "Registro de Gamma deve suceder")

	assertSequenceEquals(
		core:GetRegisteredOrder(),
		{ "Alpha", "Beta", "Gamma" },
		"Ordem de registro"
	)
	assert(core:GetServiceStatus("Alpha") == "Registered", "Status apos Register")

	local initResult = core:Init()
	assert(initResult.Ok, "Init deve suceder")
	assert(core:GetState() == "Initialized", "Estado apos Init deve ser Initialized")
	assert(core:GetServiceStatus("Gamma") == "Initialized", "Status apos Init")

	local startResult = core:Start()
	assert(startResult.Ok, "Start deve suceder")
	assert(core:GetState() == "Running", "Estado apos Start deve ser Running")
	assert(core:GetServiceStatus("Beta") == "Started", "Status apos Start")

	local stopResult = core:Stop()
	assert(stopResult.Ok, "Stop deve suceder")
	assert(#stopResult.Errors == 0, "Stop nao deve retornar erros")
	assert(core:GetState() == "Stopped", "Estado apos Stop deve ser Stopped")
	assert(core:GetServiceStatus("Alpha") == "Stopped", "Status apos Stop")

	assertSequenceEquals(events, {
		"Init:Alpha",
		"Init:Beta",
		"Init:Gamma",
		"Start:Alpha",
		"Start:Beta",
		"Start:Gamma",
		"Stop:Gamma",
		"Stop:Beta",
		"Stop:Alpha",
	}, "Sequencia do ciclo de vida")

	assert(#reportedErrors == 0, "Nenhum erro deveria ter sido reportado")
end)

testCase("Respeita ordem explicita passada em Init diferente da ordem de registro", function()
	local core, reportedErrors = createCapturingCore()
	local events: { string } = {}

	for _, name in { "Primeiro", "Segundo", "Terceiro" } do
		local reg = core:Register({
			Name = name,
			Init = function()
				table.insert(events, `Init:{name}`)
			end,
			Start = function()
				table.insert(events, `Start:{name}`)
			end,
			Stop = function()
				table.insert(events, `Stop:{name}`)
			end,
		})
		assert(reg.Ok, `Falha ao registrar {name}`)
	end

	local explicitOrder = { "Terceiro", "Primeiro", "Segundo" }
	assert(core:Init(explicitOrder).Ok, "Init com ordem explicita deve suceder")
	assertSequenceEquals(core:GetExecutionOrder(), explicitOrder, "Ordem efetiva")
	assert(core:Start().Ok, "Start deve suceder")
	assert(core:Stop().Ok, "Stop deve suceder")

	assertSequenceEquals(events, {
		"Init:Terceiro",
		"Init:Primeiro",
		"Init:Segundo",
		"Start:Terceiro",
		"Start:Primeiro",
		"Start:Segundo",
		"Stop:Segundo",
		"Stop:Primeiro",
		"Stop:Terceiro",
	}, "Sequencia com ordem explicita")
	assert(#reportedErrors == 0, "Nenhum erro esperado")
end)

testCase("Valida registro invalido, servico duplicado e registro fora do estado Idle", function()
	local core, reportedErrors = createCapturingCore()

	local invalidName = core:Register({ Name = "   " })
	assert(not invalidName.Ok, "Nome vazio/espacos deve falhar")
	assert(
		invalidName.Error ~= nil and invalidName.Error.Code == "INVALID_SERVICE",
		"Codigo esperado INVALID_SERVICE"
	)

	local invalidHook = core:Register(({
		Name = "BadHook",
		Init = "nao-funcao",
	} :: unknown) :: GameCore.ServiceDefinition)
	assert(not invalidHook.Ok, "Hook nao-funcao deve falhar")
	assert(
		invalidHook.Error ~= nil and invalidHook.Error.Code == "INVALID_SERVICE",
		"Codigo esperado INVALID_SERVICE para hook invalido"
	)

	assert(core:Register({ Name = "CoreService" }).Ok, "Registro valido deve suceder")

	local duplicate = core:Register({ Name = "CoreService" })
	assert(not duplicate.Ok, "Servico duplicado deve falhar")
	assert(
		duplicate.Error ~= nil
			and duplicate.Error.Code == "DUPLICATE_SERVICE"
			and duplicate.Error.ServiceName == "CoreService",
		"Erro contextual esperado para servico duplicado"
	)

	assert(core:Init().Ok, "Init deve suceder")

	local lateRegister = core:Register({ Name = "LateService" })
	assert(not lateRegister.Ok, "Registro apos Init deve falhar")
	assert(
		lateRegister.Error ~= nil and lateRegister.Error.Code == "INVALID_STATE",
		"Codigo esperado INVALID_STATE para registro tardio"
	)
	assert(#reportedErrors == 4, `Esperado 4 erros reportados, obtido {#reportedErrors}`)
end)

testCase("Valida ordem explicita com duplicata, servico desconhecido ou omissoes", function()
	local core, reportedErrors = createCapturingCore()
	assert(core:Register({ Name = "A" }).Ok, "Registro A")
	assert(core:Register({ Name = "B" }).Ok, "Registro B")

	local duplicateOrder = core:Init({ "A", "A" })
	assert(not duplicateOrder.Ok, "Ordem com duplicata deve falhar")
	assert(
		duplicateOrder.Error ~= nil and duplicateOrder.Error.Code == "DUPLICATE_ORDER_ENTRY",
		"Codigo esperado DUPLICATE_ORDER_ENTRY"
	)
	assert(core:GetState() == "Idle", "Estado deve permanecer Idle apos erro de ordem")

	local unknownOrder = core:Init({ "A", "Inexistente" })
	assert(not unknownOrder.Ok, "Ordem com servico desconhecido deve falhar")
	assert(
		unknownOrder.Error ~= nil and unknownOrder.Error.Code == "UNKNOWN_SERVICE_IN_ORDER",
		"Codigo esperado UNKNOWN_SERVICE_IN_ORDER"
	)

	local missingOrder = core:Init({ "A" })
	assert(not missingOrder.Ok, "Ordem omitindo servico registrado deve falhar")
	assert(
		missingOrder.Error ~= nil
			and missingOrder.Error.Code == "MISSING_ORDER_ENTRY"
			and missingOrder.Error.ServiceName == "B",
		"Codigo esperado MISSING_ORDER_ENTRY apontando para B"
	)

	assert(#reportedErrors == 3, `Esperado 3 erros reportados, obtido {#reportedErrors}`)
end)

testCase("Bloqueia transicoes invalidas de ciclo de vida com erro contextual", function()
	local core, reportedErrors = createCapturingCore()

	local startEarly = core:Start()
	assert(not startEarly.Ok, "Start antes de Init deve falhar")
	assert(startEarly.Error ~= nil and startEarly.Error.Code == "INVALID_STATE", "INVALID_STATE")

	local stopEarly = core:Stop()
	assert(not stopEarly.Ok, "Stop em Idle deve falhar")
	assert(
		#stopEarly.Errors == 1 and stopEarly.Errors[1].Code == "INVALID_STATE",
		"Stop em Idle deve retornar INVALID_STATE"
	)

	assert(core:Init().Ok, "Init vazio deve suceder")

	local initTwice = core:Init()
	assert(not initTwice.Ok, "Init repetido deve falhar")
	assert(initTwice.Error ~= nil and initTwice.Error.Code == "INVALID_STATE", "INVALID_STATE")

	assert(core:Start().Ok, "Start deve suceder")
	assert(core:Stop().Ok, "Stop deve suceder")

	local stopTwice = core:Stop()
	assert(not stopTwice.Ok, "Stop repetido deve falhar")
	assert(#reportedErrors == 4, `Esperado 4 erros reportados, obtido {#reportedErrors}`)
end)

testCase("Falha em Init interrompe cadeia e Stop encerra apenas servicos inicializados", function()
	local core, reportedErrors = createCapturingCore()
	local events: { string } = {}

	assert(
		core:Register({
			Name = "A",
			Init = function()
				table.insert(events, "Init:A")
			end,
			Stop = function()
				table.insert(events, "Stop:A")
			end,
		}).Ok,
		"Registro A"
	)
	assert(
		core:Register({
			Name = "B",
			Init = function()
				table.insert(events, "Init:B")
				error("boom-init-b")
			end,
			Stop = function()
				table.insert(events, "Stop:B")
			end,
		}).Ok,
		"Registro B"
	)
	assert(
		core:Register({
			Name = "C",
			Init = function()
				table.insert(events, "Init:C")
			end,
			Stop = function()
				table.insert(events, "Stop:C")
			end,
		}).Ok,
		"Registro C"
	)

	local initResult = core:Init()
	assert(not initResult.Ok, "Init deve falhar quando B lanca erro")
	assert(core:GetState() == "Failed", "Estado deve ser Failed")
	assert(core:GetServiceStatus("A") == "Initialized", "A deve estar Initialized")
	assert(core:GetServiceStatus("B") == "Failed", "B deve estar Failed")
	assert(core:GetServiceStatus("C") == "Registered", "C nao deve ter inicializado")
	assert(
		initResult.Error ~= nil
			and initResult.Error.Code == "SERVICE_INIT_FAILED"
			and initResult.Error.Phase == "Init"
			and initResult.Error.ServiceName == "B"
			and initResult.Error.Detail ~= nil
			and string.find(initResult.Error.Detail, "boom-init-b", 1, true) ~= nil,
		"Erro de Init deve carregar fase, servico e detalhe"
	)

	local stopResult = core:Stop()
	assert(stopResult.Ok, "Stop de limpeza apos falha parcial em Init deve suceder")
	assert(core:GetState() == "Stopped", "Estado apos limpeza deve ser Stopped")
	assertSequenceEquals(events, { "Init:A", "Init:B", "Stop:A" }, "Limpeza apos falha em Init")
	assert(#reportedErrors == 1, "Deve haver exatamente 1 erro reportado")
end)

testCase("Falha em Start interrompe cadeia e Stop encerra todos os inicializados", function()
	local core, reportedErrors = createCapturingCore()
	local events: { string } = {}

	assert(
		core:Register({
			Name = "A",
			Start = function()
				table.insert(events, "Start:A")
			end,
			Stop = function()
				table.insert(events, "Stop:A")
			end,
		}).Ok,
		"Registro A"
	)
	assert(
		core:Register({
			Name = "B",
			Start = function()
				table.insert(events, "Start:B")
				error("boom-start-b")
			end,
			Stop = function()
				table.insert(events, "Stop:B")
			end,
		}).Ok,
		"Registro B"
	)
	assert(
		core:Register({
			Name = "C",
			Start = function()
				table.insert(events, "Start:C")
			end,
			Stop = function()
				table.insert(events, "Stop:C")
			end,
		}).Ok,
		"Registro C"
	)

	assert(core:Init().Ok, "Init deve suceder")
	local startResult = core:Start()
	assert(not startResult.Ok, "Start deve falhar em B")
	assert(core:GetState() == "Failed", "Estado deve ser Failed")
	assert(
		startResult.Error ~= nil
			and startResult.Error.Code == "SERVICE_START_FAILED"
			and startResult.Error.Phase == "Start"
			and startResult.Error.ServiceName == "B",
		"Erro de Start deve identificar servico B"
	)

	local stopResult = core:Stop()
	assert(stopResult.Ok, "Stop de limpeza apos falha em Start deve suceder")
	assertSequenceEquals(
		events,
		{ "Start:A", "Start:B", "Stop:C", "Stop:B", "Stop:A" },
		"Limpeza em ordem reversa de todos os inicializados"
	)
	assert(#reportedErrors == 1, "Deve haver 1 erro reportado")
end)

testCase("Falha em Stop coleta erros e continua encerrando demais servicos", function()
	local core, reportedErrors = createCapturingCore()
	local stopped: { string } = {}

	assert(
		core:Register({
			Name = "A",
			Stop = function()
				table.insert(stopped, "A")
			end,
		}).Ok,
		"Registro A"
	)
	assert(
		core:Register({
			Name = "B",
			Stop = function()
				table.insert(stopped, "B")
				error("boom-stop-b")
			end,
		}).Ok,
		"Registro B"
	)
	assert(
		core:Register({
			Name = "C",
			Stop = function()
				table.insert(stopped, "C")
			end,
		}).Ok,
		"Registro C"
	)

	assert(core:Init().Ok, "Init")
	assert(core:Start().Ok, "Start")

	local stopResult = core:Stop()
	assert(not stopResult.Ok, "Stop deve sinalizar falha quando B falha")
	assert(core:GetState() == "Failed", "Estado final deve ser Failed quando Stop falha")
	assertSequenceEquals(
		stopped,
		{ "C", "B", "A" },
		"Stop deve tentar encerrar todos em ordem reversa"
	)
	assert(#stopResult.Errors == 1, "Deve retornar o erro de B")
	assert(
		stopResult.Errors[1].Code == "SERVICE_STOP_FAILED"
			and stopResult.Errors[1].ServiceName == "B",
		"Erro de Stop deve identificar B"
	)
	assert(core:GetServiceStatus("A") == "Stopped", "A deve estar Stopped")
	assert(core:GetServiceStatus("B") == "Failed", "B deve estar Failed")
	assert(core:GetServiceStatus("C") == "Stopped", "C deve estar Stopped")
	assert(#reportedErrors == 1, "Reporter deve ter recebido o erro de Stop")
end)

testCase("Fornece ServiceContext com GetService, Config congelada e FormatError", function()
	local core, reportedErrors = createCapturingCore({ Environment = "unit-test" })
	local resolvedName: string? = nil
	local configFrozen = false
	local configEnv: unknown = nil

	assert(core:Register({ Name = "Dependency" }).Ok, "Registro Dependency")
	assert(
		core:Register({
			Name = "Consumer",
			Init = function(context: GameCore.ServiceContext)
				local dep = context.GetService("Dependency")
				resolvedName = if dep ~= nil then dep.Name else nil
				if context.Config ~= nil then
					configFrozen = table.isfrozen(context.Config)
					configEnv = context.Config.Environment
				end
			end,
		}).Ok,
		"Registro Consumer"
	)

	assert(core:Init().Ok, "Init deve suceder")
	assert(resolvedName == "Dependency", "GetService deve resolver servico registrado")
	assert(configFrozen, "Config exposta no ServiceContext deve estar congelada")
	assert(configEnv == "unit-test", "Config deve preservar valor fornecido")
	assert(#reportedErrors == 0, "Nenhum erro esperado")

	local formatted = GameCore.FormatError({
		Code = "SERVICE_INIT_FAILED",
		Phase = "Init",
		ServiceName = "Consumer",
		Message = "Erro de teste",
		Detail = "causa-raiz",
	})
	assert(
		formatted
			== "[GameCore][Init][Consumer][SERVICE_INIT_FAILED] Erro de teste | Detalhe: causa-raiz",
		`Formato inesperado: {formatted}`
	)
end)

testCase(
	"Config congela tabela externa e aninhadas sem alterar ou depender da tabela original",
	function()
		local callback = function(): string
			return "ok"
		end
		local list = { "a", "b" }
		local level2 = {
			Value = 42,
			List = list,
		}
		local nested = {
			Level2 = level2,
		}
		local originalConfig: { [string]: unknown } = {
			Title = "inicial",
			Enabled = true,
			Count = 7,
			Callback = callback,
			Nested = nested,
		}

		local core, reportedErrors = createCapturingCore(originalConfig)

		-- A tabela fornecida pelo chamador nao deve ser congelada nem alterada.
		assert(not table.isfrozen(originalConfig), "Tabela externa original nao deve ser congelada")
		assert(not table.isfrozen(nested), "Tabela aninhada original nao deve ser congelada")
		assert(not table.isfrozen(level2), "Tabela de nivel 2 original nao deve ser congelada")
		assert(not table.isfrozen(list), "Lista original nao deve ser congelada")

		-- Muta a configuracao original depois de criar o GameCore.
		originalConfig.Title = "mutado"
		level2.Value = 999
		table.insert(list, "c")

		local inspected = false
		assert(
			core:Register({
				Name = "ConfigReader",
				Init = function(context: GameCore.ServiceContext)
					local cfg = context.Config
					assert(cfg ~= nil, "Config deve existir no ServiceContext")
					assert(table.isfrozen(cfg), "Tabela externa da Config deve estar congelada")
					assert(cfg.Title == "inicial", "Mutacao externa nao deve afetar campo raiz")
					assert(cfg.Enabled == true, "Booleano deve permanecer inalterado")
					assert(cfg.Count == 7, "Numero deve permanecer inalterado")
					assert(cfg.Callback == callback, "Funcao nao-tabela deve permanecer inalterada")

					local cfgNested = cfg.Nested :: { [string]: unknown }
					assert(cfgNested ~= nested, "Tabela aninhada deve ser copia distinta")
					assert(table.isfrozen(cfgNested), "Tabela aninhada deve estar congelada")

					local cfgLevel2 = cfgNested.Level2 :: { [string]: unknown }
					assert(cfgLevel2 ~= level2, "Tabela nivel 2 deve ser copia distinta")
					assert(table.isfrozen(cfgLevel2), "Tabela nivel 2 deve estar congelada")
					assert(
						cfgLevel2.Value == 42,
						"Mutacao externa em tabela aninhada nao deve afetar copia interna"
					)

					local cfgList = cfgLevel2.List :: { string }
					assert(cfgList ~= list, "Lista aninhada deve ser copia distinta")
					assert(table.isfrozen(cfgList), "Lista aninhada deve estar congelada")
					assertSequenceEquals(cfgList, { "a", "b" }, "Lista congelada na Config")

					local okRoot = pcall(function()
						cfg.Title = "hack"
					end)
					assert(not okRoot, "Servico nao pode alterar tabela externa da Config")

					local okNested = pcall(function()
						cfgNested.Extra = true
					end)
					assert(not okNested, "Servico nao pode alterar tabela aninhada da Config")

					local okDeep = pcall(function()
						cfgLevel2.Value = 0
					end)
					assert(not okDeep, "Servico nao pode alterar tabela profunda da Config")

					local okList = pcall(function()
						cfgList[1] = "z"
					end)
					assert(not okList, "Servico nao pode alterar lista aninhada da Config")

					inspected = true
				end,
			}).Ok,
			"Registro ConfigReader"
		)

		assert(core:Init().Ok, "Init deve suceder")
		assert(inspected, "ConfigReader.Init deveria ter sido executado")
		assert(#reportedErrors == 0, "Nenhum erro esperado")
	end
)

testCase(
	"Config preserva referencias repetidas e trata referencias ciclicas com seguranca",
	function()
		local sharedSubtable: { [string]: unknown } = {
			Tag = "compartilhada",
		}
		local nodeA: { [string]: unknown } = {
			Name = "A",
		}
		local nodeB: { [string]: unknown } = {
			Name = "B",
			Peer = nodeA,
		}
		nodeA.Peer = nodeB

		local originalConfig: { [string]: unknown } = {
			FirstRef = sharedSubtable,
			SecondRef = sharedSubtable,
			NodeA = nodeA,
			NodeB = nodeB,
		}
		originalConfig.Self = originalConfig

		local core, reportedErrors = createCapturingCore(originalConfig)

		-- Muta referencias originais apos criar o GameCore.
		sharedSubtable.Tag = "alterada"
		nodeA.Name = "A-mutado"

		local inspected = false
		assert(
			core:Register({
				Name = "GraphReader",
				Init = function(context: GameCore.ServiceContext)
					local cfg = context.Config
					assert(cfg ~= nil, "Config ciclica deve existir")
					assert(table.isfrozen(cfg), "Raiz ciclica deve estar congelada")
					assert(cfg.Self == cfg, "Auto-referencia deve apontar para a propria copia")
					assert(cfg ~= originalConfig, "Copia raiz deve ser distinta da original")

					local firstRef = cfg.FirstRef :: { [string]: unknown }
					local secondRef = cfg.SecondRef :: { [string]: unknown }
					assert(
						firstRef == secondRef,
						"Referencias repetidas devem preservar identidade na copia"
					)
					assert(firstRef ~= sharedSubtable, "Subtabela compartilhada deve ser copiada")
					assert(table.isfrozen(firstRef), "Subtabela compartilhada deve estar congelada")
					assert(
						firstRef.Tag == "compartilhada",
						"Mutacao externa em tabela compartilhada nao deve afetar copia"
					)

					local copyA = cfg.NodeA :: { [string]: unknown }
					local copyB = cfg.NodeB :: { [string]: unknown }
					assert(copyA ~= nodeA and copyB ~= nodeB, "Nos do ciclo devem ser copiados")
					assert(table.isfrozen(copyA) and table.isfrozen(copyB), "Nos devem congelar")
					assert(copyA.Peer == copyB and copyB.Peer == copyA, "Ciclo mutuo preservado")
					assert(copyA.Name == "A", "Mutacao externa no ciclo nao deve afetar copia")

					local okMutateShared = pcall(function()
						firstRef.Tag = "novo"
					end)
					assert(not okMutateShared, "Tabela compartilhada congelada nao pode ser mutada")

					local okMutateCycle = pcall(function()
						copyA.Name = "X"
					end)
					assert(not okMutateCycle, "Tabela ciclica congelada nao pode ser mutada")

					inspected = true
				end,
			}).Ok,
			"Registro GraphReader"
		)

		assert(core:Init().Ok, "Init com Config ciclica deve suceder sem recursao infinita")
		assert(inspected, "GraphReader.Init deveria ter sido executado")
		assert(#reportedErrors == 0, "Nenhum erro esperado")
	end
)

testCase("Instancias distintas de GameCore nao compartilham estado global", function()
	local coreA = createCapturingCore()
	local coreB = createCapturingCore()

	assert(coreA:Register({ Name = "OnlyInA" }).Ok, "Registro em coreA")
	assert(coreA:GetService("OnlyInA") ~= nil, "coreA deve conter OnlyInA")
	assert(coreB:GetService("OnlyInA") == nil, "coreB nao deve enxergar servicos de coreA")
end)

stdio.write(`\nResumo testes unitarios GameCore (Lune): {passed} passaram, {failed} falharam.\n`)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
