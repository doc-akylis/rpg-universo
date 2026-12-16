--!strict

--[=[
	Testes unitarios da ARC-005 (Configuracao centralizada, ambientes, feature flags e imutabilidade):
	resolucao fail-safe de ambientes (`Development`, `Test`, `Production`), consulta de parametros
	centralizados e feature flags, fronteira entre `ReplicatedStorage/Shared/Config` e dados
	exclusivos do servidor (`ServerStorage/ServerOnlyData`), rejeicao de segredos literais,
	protecao profunda contra mutacao acidental e integracao ao `GameCore`.
	Executavel fora do Roblox Studio via Lune (`lune run tests/unit/configuration.luau`).
]=]

local process = require("@lune/process")
local stdio = require("@lune/stdio")

local GameCore = require("../../src/ServerScriptService/Core/GameCore")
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

local function cloneDefinitionsWithTestPlace(placeId: number): ServerConfig.ServerConfigDefinitions
	local copy: { [string]: unknown } = {
		PlaceMappings = {
			TestPlaceIds = { [placeId] = true },
			ProductionPlaceIds = {},
		},
		Environments = ServerConfigDefinitions.Environments,
		FeatureFlags = ServerConfigDefinitions.FeatureFlags,
	}
	return (copy :: unknown) :: ServerConfig.ServerConfigDefinitions
end

testCase("Resolve ambientes Development, Test e Production com politica fail-safe", function()
	-- 1. Roblox Studio -> Development
	local devCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = true, PlaceId = 0 },
	})
	assert(devCfg:GetEnvironment() == "Development", "Studio deve resolver para Development")
	assert(
		devCfg:IsDevelopment() and not devCfg:IsTest() and not devCfg:IsProduction(),
		"Helpers Dev"
	)
	assert(devCfg:IsStudio() == true, "IsStudio deve ser true")

	-- 2. Servidor publicado sem PlaceId mapeado -> Production (fail-safe)
	local prodCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = false, PlaceId = 999999 },
	})
	assert(
		prodCfg:GetEnvironment() == "Production",
		"Live sem mapeamento deve resolver para Production"
	)
	assert(prodCfg:IsProduction() and not prodCfg:IsDevelopment(), "Helpers Prod")

	-- 3. Servidor publicado com PlaceId listado em TestPlaceIds -> Test
	local defsWithTestPlace = cloneDefinitionsWithTestPlace(123456)
	local testCfg = ServerConfig.new(SharedConfig, defsWithTestPlace, {
		Runtime = { IsStudio = false, PlaceId = 123456 },
	})
	assert(
		testCfg:GetEnvironment() == "Test",
		"PlaceId cadastrado em TestPlaceIds deve resolver para Test"
	)
	assert(testCfg:IsTest(), "Helper IsTest")

	-- 4. Em servidor publicado, override explicito sem AllowExplicitOverride e bloqueado
	local blockedInstance, blockedErr = ServerConfig.Create(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = false, PlaceId = 999999 },
		ExplicitEnvironment = "Development",
	})
	assert(
		blockedInstance == nil and blockedErr ~= nil and blockedErr.Code == "INVALID_OVERRIDE",
		"Downgrade de Production para Development sem AllowExplicitOverride deve falhar"
	)

	-- 5. Em testes controlados (AllowExplicitOverride = true), override e aceito
	local explicitTest = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = false, PlaceId = 0 },
		ExplicitEnvironment = "Test",
		AllowExplicitOverride = true,
	})
	assert(explicitTest:GetEnvironment() == "Test", "Override autorizado deve resolver para Test")
end)

testCase(
	"Centraliza parametros distintos para Development, Test e Production com GetValue",
	function()
		local devCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
		})
		local testCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
			ExplicitEnvironment = "Test",
		})
		local prodCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = false, PlaceId = 42 },
		})

		local okDevLog, devMinLevel = devCfg:GetValue("Logging.MinLevel")
		local okTestLog, testMinLevel = testCfg:GetValue("Logging.MinLevel")
		local okProdLog, prodMinLevel = prodCfg:GetValue("Logging.MinLevel")
		assert(okDevLog and devMinLevel == "Debug", "Development deve usar MinLevel Debug")
		assert(okTestLog and testMinLevel == "Info", "Test deve usar MinLevel Info")
		assert(okProdLog and prodMinLevel == "Warn", "Production deve usar MinLevel Warn")

		local okProdDevTools, prodAllowDevTools = prodCfg:GetValue("Diagnostics.AllowDevTools")
		assert(okProdDevTools and prodAllowDevTools == false, "Production deve bloquear DevTools")

		local okProdStudioRole, prodStudioRole =
			prodCfg:GetValue("Security.AllowStudioImplicitDevRole")
		assert(
			okProdStudioRole and prodStudioRole == false,
			"Production nao pode permitir papel implicito de Studio"
		)

		local okMissing, missingVal = prodCfg:GetValue("Logging.CampoInexistente")
		assert(not okMissing and missingVal == nil, "Caminho inexistente deve retornar false, nil")

		local okEmpty, emptyVal = prodCfg:GetValue("   ")
		assert(not okEmpty and emptyVal == nil, "Caminho vazio deve retornar false, nil")
	end
)

testCase(
	"Gerencia feature flags com consulta clara, overrides e fail-closed para desconhecidas",
	function()
		local devCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
		})
		local prodCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = false, PlaceId = 100 },
		})

		assert(devCfg:HasFeatureFlag("EnableDevDiagnostics"), "Flag declarada deve existir")
		assert(
			devCfg:IsFeatureEnabled("EnableDevDiagnostics") == true,
			"DevDiagnostics ativo em Dev"
		)
		assert(
			prodCfg:IsFeatureEnabled("EnableDevDiagnostics") == false,
			"DevDiagnostics desativado em Prod"
		)
		assert(
			prodCfg:IsFeatureEnabled("EnableSecurityAuditLogging") == true,
			"Auditoria de seguranca ativa em Prod"
		)

		-- Flag desconhecida retorna fail-closed (false) em IsFeatureEnabled e erro estruturado em GetFeatureFlagState
		assert(
			prodCfg:IsFeatureEnabled("NonExistentFlag") == false,
			"Flag desconhecida deve retornar false (fail-closed)"
		)
		local stateOk, stateVal, stateErr = prodCfg:GetFeatureFlagState("NonExistentFlag")
		assert(
			not stateOk
				and stateVal == nil
				and stateErr ~= nil
				and stateErr.Code == "UNKNOWN_FEATURE_FLAG",
			"GetFeatureFlagState deve reportar UNKNOWN_FEATURE_FLAG"
		)

		-- Override valido de flag declarada
		local overriddenCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
			FeatureFlagOverrides = {
				EnableOperationTracing = false,
				ShowClientNetworkDebug = false,
			},
		})
		assert(
			overriddenCfg:IsFeatureEnabled("EnableOperationTracing") == false,
			"Override valido deve prevalecer"
		)
		assert(
			SharedConfig.IsFeatureEnabled(overriddenCfg:GetPublicConfig(), "ShowClientNetworkDebug")
				== false,
			"Override de flag Shared deve refletir no snapshot publico"
		)

		-- Override de flag nao declarada deve falhar
		local badOverride, badErr = ServerConfig.Create(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
			FeatureFlagOverrides = { FlagFantasma = true },
		})
		assert(
			badOverride == nil and badErr ~= nil and badErr.Code == "UNKNOWN_FEATURE_FLAG",
			"Override para flag nao declarada deve ser rejeitado"
		)
	end
)

testCase(
	"Mantem valores server-only fora do snapshot publico e bloqueia segredos literais",
	function()
		local devCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
			SectionOverrides = {
				Security = {
					AdminUserIds = { 777 },
				},
			},
		})

		local publicSnap = devCfg:GetPublicConfig()
		assert(publicSnap.Environment == "Development", "Snapshot publico expoe ambiente")
		assert(publicSnap.Parameters.ProjectName == "rpg-universo", "ProjectName publico")
		assert(publicSnap.Parameters.RemotesFolderName == "Remotes", "RemotesFolderName publico")
		assert(
			#publicSnap.Parameters.SupportedLocales == 3,
			"SupportedLocales publico (pt-BR, en, es)"
		)

		-- Flags ServerOnly NAO podem vazar para publicSnap.FeatureFlags
		assert(
			publicSnap.FeatureFlags["EnableDevDiagnostics"] == nil,
			"Flag ServerOnly nao pode vazar para snapshot publico"
		)
		assert(
			publicSnap.FeatureFlags["AllowStudioDevAccess"] == nil,
			"AllowStudioDevAccess nao pode vazar para snapshot publico"
		)
		assert(
			publicSnap.FeatureFlags["ShowClientNetworkDebug"] == true,
			"Flag Shared deve existir no snapshot publico"
		)
		assert(
			(publicSnap :: { [string]: unknown })["Security"] == nil,
			"Secao Security nao pode existir no snapshot publico"
		)
		assert(
			(publicSnap :: { [string]: unknown })["AdminUserIds"] == nil,
			"AdminUserIds nao pode existir no snapshot publico"
		)

		-- Rejeita padrao literal de segredo em overrides ou definicoes
		local fakeToken = "ghp_" .. string.rep("Z", 24)
		local leakCfg, leakErr = ServerConfig.Create(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
			SectionOverrides = {
				Networking = {
					RemotesFolderName = fakeToken,
				},
			},
		})
		assert(
			leakCfg == nil and leakErr ~= nil and leakErr.Code == "SECRET_PATTERN_DETECTED",
			"Configuracao contendo padrao literal de segredo deve ser bloqueada"
		)

		-- Nao permite AllowStudioImplicitDevRole = true em Production
		local unsafeProd, unsafeErr = ServerConfig.Create(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = false, PlaceId = 1 },
			SectionOverrides = {
				Security = {
					AllowStudioImplicitDevRole = true,
				},
			},
		})
		assert(
			unsafeProd == nil and unsafeErr ~= nil and unsafeErr.Code == "INVALID_DEFINITIONS",
			"Production nunca pode aceitar AllowStudioImplicitDevRole = true"
		)
	end
)

testCase(
	"Protege todas as configuracoes e snapshots contra mutacao acidental (deep freeze)",
	function()
		assert(
			table.isfrozen(ServerConfigDefinitions),
			"ServerConfigDefinitions raiz deve estar congelada"
		)
		assert(
			table.isfrozen(ServerConfigDefinitions.Environments.Production.Security),
			"Subtabelas de ServerConfigDefinitions devem estar congeladas"
		)
		assert(
			table.isfrozen(SharedConfig.DEFAULT_PARAMETERS),
			"SharedConfig.DEFAULT_PARAMETERS congelado"
		)
		assert(
			table.isfrozen(SharedConfig.DEFAULT_PARAMETERS.SupportedLocales),
			"Lista SupportedLocales congelada"
		)

		local mutableAdminIds = { 101 }
		local cfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
			SectionOverrides = {
				Security = {
					AdminUserIds = mutableAdminIds,
				},
			},
		})

		-- Mutar a tabela de entrada apos construir nao afeta a configuracao congelada
		table.insert(mutableAdminIds, 999)
		local snap = cfg:GetSnapshot()
		assert(
			#snap.Security.AdminUserIds == 1 and snap.Security.AdminUserIds[1] == 101,
			"Copia isolada"
		)
		assert(table.isfrozen(snap), "Snapshot raiz congelado")
		assert(table.isfrozen(snap.Logging), "Secao Logging congelada")
		assert(table.isfrozen(snap.Security), "Secao Security congelada")
		assert(table.isfrozen(snap.Security.AdminUserIds), "Lista AdminUserIds congelada")
		assert(table.isfrozen(snap.FeatureFlags), "FeatureFlags congelado")
		assert(table.isfrozen(cfg:GetPublicConfig()), "PublicConfig congelado")
		assert(
			table.isfrozen(cfg:GetPublicConfig().FeatureFlags),
			"PublicConfig.FeatureFlags congelado"
		)

		local okMutateRoot = pcall(function()
			(snap :: { [string]: unknown }).Environment = "Development"
		end)
		assert(not okMutateRoot, "Nao pode mutar raiz do snapshot")

		local okMutateFlag = pcall(function()
			(snap.FeatureFlags :: { [string]: boolean }).EnableDevDiagnostics = false
		end)
		assert(not okMutateFlag, "Nao pode mutar feature flag em runtime")

		local okMutateAdminList = pcall(function()
			table.insert(snap.Security.AdminUserIds, 555)
		end)
		assert(not okMutateAdminList, "Nao pode mutar lista AdminUserIds")

		local okMutatePublic = pcall(function()
			(cfg:GetPublicConfig().Parameters :: { [string]: unknown }).RemotesFolderName = "Hacked"
		end)
		assert(not okMutatePublic, "Nao pode mutar snapshot publico")
	end
)

testCase("Integra ServerConfig congelada ao ServiceContext do GameCore", function()
	local serverCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = true, PlaceId = 0 },
	})
	local core = GameCore.new({
		Config = (serverCfg:GetSnapshot() :: unknown) :: { [string]: unknown },
		ErrorReporter = function() end,
	})

	local seenEnv: unknown = nil
	local seenFrozen = false
	assert(
		core:Register({
			Name = "ConfigConsumer",
			Init = function(context: GameCore.ServiceContext)
				assert(context.Config ~= nil, "ServiceContext.Config deve estar preenchida")
				seenEnv = context.Config.Environment
				seenFrozen = table.isfrozen(context.Config)
					and table.isfrozen(context.Config.FeatureFlags :: { [string]: unknown })
			end,
		}).Ok,
		"Registro ConfigConsumer"
	)

	assert(core:Init().Ok, "GameCore Init")
	assert(seenEnv == "Development", "Servico deve ler ambiente resolvido do ServiceContext.Config")
	assert(seenFrozen, "ServiceContext.Config e subtabelas devem estar congeladas")
	assert(core:Start().Ok and core:Stop().Ok, "Start e Stop limpos")
end)

stdio.write(
	`\nResumo testes unitarios Configuracao (Lune): {passed} passaram, {failed} falharam.\n`
)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
