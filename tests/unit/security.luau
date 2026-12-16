--!strict

--[=[
	Testes unitarios da ARC-007 (Seguranca inicial: validacao de entrada, rate limiting em camadas,
	verificacao de permissoes/papeis/titularidade, protecao de operacoes sensiveis, anti-reentrancia,
	validacao de estado autoritativo, auditoria estruturada e separacao cliente/servidor).
	Executavel fora do Roblox Studio via Lune (`lune run tests/unit/security.luau`).
]=]

local fs = require("@lune/fs")
local process = require("@lune/process")
local stdio = require("@lune/stdio")

local DevDiagnostics = require("../../src/ServerScriptService/Core/DevDiagnostics")
local Logger = require("../../src/ServerScriptService/Core/Logger")
local NetworkContracts = require("../../src/ReplicatedStorage/Shared/Contracts/NetworkContracts")
local NetworkServer = require("../../src/ServerScriptService/Core/NetworkServer")
local SecurityGuard = require("../../src/ServerScriptService/Core/SecurityGuard")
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

local function createProdSetup(overrides: {
	AdminUserIds: { number }?,
	ModeratorUserIds: { number }?,
	GlobalRateLimit: SecurityGuard.GlobalRateLimitPolicy?,
	AbuseCooldown: SecurityGuard.AbuseCooldownPolicy?,
	RequireExplicitEndpointPolicy: boolean?,
	Clock: (() -> number)?,
}?): (
	ServerConfig.ServerConfigInstance,
	Logger.LoggerInstance,
	SecurityGuard.SecurityGuardInstance
)
	local cfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = false, PlaceId = 777 },
		SectionOverrides = {
			Security = {
				AdminUserIds = if overrides ~= nil and overrides.AdminUserIds ~= nil
					then overrides.AdminUserIds
					else {},
				ModeratorUserIds = if overrides ~= nil
						and overrides.ModeratorUserIds ~= nil
					then overrides.ModeratorUserIds
					else {},
			},
		},
	})
	local logger = Logger.FromConfig(cfg:GetSnapshot(), {
		MinLevel = "Info",
		MirrorToRobloxOutput = false,
	})
	local guard = SecurityGuard.new({
		Config = cfg,
		Logger = logger,
		Clock = if overrides ~= nil then overrides.Clock else nil,
		GlobalRateLimit = if overrides ~= nil then overrides.GlobalRateLimit else nil,
		AbuseCooldown = if overrides ~= nil then overrides.AbuseCooldown else nil,
		RequireExplicitEndpointPolicy = if overrides ~= nil
				and overrides.RequireExplicitEndpointPolicy ~= nil
			then overrides.RequireExplicitEndpointPolicy
			else true,
	})
	return cfg, logger, guard
end

testCase(
	"Resolve papeis exclusivamente no servidor e bloqueia privilegio implicito fora de Dev",
	function()
		-- Em Production, jogador comum so recebe papel Player (nunca Developer/Admin)
		local _, _, prodGuard = createProdSetup({
			AdminUserIds = { 9001 },
			ModeratorUserIds = { 8001 },
		})

		local regularPlayer = { UserId = 100, IsAdmin = true, Role = "Admin" }
		assert(prodGuard:HasRole(regularPlayer, "Player"), "Jogador autenticado recebe Player")
		assert(
			not prodGuard:HasRole(regularPlayer, "Admin"),
			"Campos enviados no objeto nao concedem Admin"
		)
		assert(
			not prodGuard:HasRole(regularPlayer, "Developer"),
			"Production nunca concede Developer implicito"
		)
		assert(
			not prodGuard:HasPermission(regularPlayer, "Admin.Execute"),
			"Jogador comum nao tem Admin.Execute"
		)

		assert(
			prodGuard:HasRole({ UserId = 8001 }, "Moderator"),
			"UserId em ModeratorUserIds recebe Moderator"
		)
		assert(
			prodGuard:HasPermission({ UserId = 8001 }, "Moderation.Read")
				and not prodGuard:HasPermission({ UserId = 8001 }, "Admin.Execute"),
			"Moderator tem Moderation.Read mas nao Admin.Execute"
		)
		assert(prodGuard:HasRole({ UserId = 9001 }, "Admin"), "UserId em AdminUserIds recebe Admin")
		assert(
			prodGuard:HasPermission({ UserId = 9001 }, "Admin.Execute"),
			"Admin tem Admin.Execute"
		)

		-- Em Development no Studio com dupla trava ativa, concede Developer implicito
		local devCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
		})
		local devGuard = SecurityGuard.new({ Config = devCfg })
		assert(
			devGuard:HasRole({ UserId = 55 }, "Developer"),
			"Development no Studio com flags ativas concede Developer"
		)

		-- Desativando feature flag AllowStudioDevAccess mesmo em Development, Developer nao e concedido
		local restrictedDevCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
			Runtime = { IsStudio = true, PlaceId = 0 },
			FeatureFlagOverrides = {
				AllowStudioDevAccess = false,
			},
		})
		local restrictedDevGuard = SecurityGuard.new({ Config = restrictedDevCfg })
		assert(
			not restrictedDevGuard:HasRole({ UserId = 55 }, "Developer"),
			"Sem AllowStudioDevAccess, Studio nao concede Developer"
		)

		-- Jogador simulado do Local Server no Studio (UserId negativo) so e aceito em Development+Studio
		assert(
			devGuard:ResolveIdentity({ UserId = -1 }) ~= nil,
			"UserId negativo de Local Server no Studio deve ser aceito em Development"
		)
		assert(
			devGuard:ResolveIdentity({ UserId = 0 }) == nil,
			"UserId 0 deve ser rejeitado mesmo em Development"
		)
		assert(
			devGuard:ResolveIdentity({ UserId = 1.5 }) == nil,
			"UserId nao-inteiro deve ser rejeitado em qualquer ambiente"
		)
		assert(
			prodGuard:ResolveIdentity({ UserId = -1 }) == nil,
			"UserId negativo deve ser estritamente rejeitado em Production"
		)
	end
)

testCase(
	"Aplica default-deny, permissoes, titularidade, estado e bloqueio de campos autoritativos",
	function()
		local _, logger, guard = createProdSetup({
			AdminUserIds = { 999 },
			RequireExplicitEndpointPolicy = true,
		})

		-- Politica Privileged sem requisitos de acesso deve ser rejeitada (default-deny)
		local validBadPriv = SecurityGuard.ValidatePolicy({
			Sensitivity = "Privileged",
		})
		assert(
			not validBadPriv,
			"Politica Privileged sem RequiredRoles/Permissions/Authorize deve falhar"
		)

		local server = NetworkServer.new(NetworkContracts, {
			SecurityGuard = (guard :: unknown) :: NetworkServer.SecurityGuardApi,
			ErrorReporter = logger:CreateNetworkErrorReporter(),
		})

		-- 1. Endpoint sem politica explicita deve ser bloqueado por default-deny
		local unlabeledCalls = 0
		assert(
			server:RegisterEndpoint({
				Name = "Test.NoPolicy",
				Kind = "RemoteEvent",
				Direction = "ClientToServer",
				RateLimit = { MaxRequests = 5, WindowSeconds = 1 },
				RequestSchema = {
					MaxFields = 0,
					MaxFieldNameLength = 0,
					MaxRequestIdLength = 16,
					Fields = {},
				},
			}, function()
				unlabeledCalls += 1
				return NetworkContracts.Ok(nil)
			end).Ok,
			"Registro Test.NoPolicy"
		)

		-- 2. Endpoint sensivel com verificacao de titularidade, estado autoritativo e campo proibido
		local sessionOpen = false
		local sensitiveCalls = 0
		assert(
			server:RegisterEndpoint({
				Name = "Account.UpdatePreference",
				Kind = "RemoteEvent",
				Direction = "Bidirectional",
				RateLimit = { MaxRequests = 10, WindowSeconds = 1 },
				RequestSchema = {
					MaxFields = 3,
					MaxFieldNameLength = 24,
					MaxRequestIdLength = 16,
					Fields = {
						OwnerUserId = {
							Type = "number",
							Required = true,
							Min = 1,
							IntegerOnly = true,
						},
						Locale = { Type = "string", Required = true, MaxLength = 8 },
						FinalDamage = { Type = "number", Required = false },
					},
				},
			}, function()
				sensitiveCalls += 1
				return NetworkContracts.Ok({ Saved = true })
			end, {
				Sensitivity = "Sensitive",
				RequireOwnershipField = "OwnerUserId",
				ValidateState = function()
					if not sessionOpen then
						return false, "Sessao do jogador ainda nao carregada."
					end
					return true, nil
				end,
			}).Ok,
			"Registro Account.UpdatePreference"
		)

		-- 3. Endpoint privilegiado exigindo Admin.Execute
		local adminCalls = 0
		assert(
			server:RegisterEndpoint({
				Name = "Admin.Inspect",
				Kind = "RemoteEvent",
				Direction = "Bidirectional",
				RateLimit = { MaxRequests = 5, WindowSeconds = 1 },
				RequestSchema = {
					MaxFields = 0,
					MaxFieldNameLength = 0,
					MaxRequestIdLength = 16,
					Fields = {},
				},
			}, function()
				adminCalls += 1
				return NetworkContracts.Ok({ Status = "ok" })
			end, {
				Sensitivity = "Privileged",
				RequiredPermissions = { "Admin.Execute" },
			}).Ok,
			"Registro Admin.Inspect"
		)

		assert(server:Init().Ok and server:Start().Ok, "Init e Start")

		local playerA = { UserId = 101 }
		local adminUser = { UserId = 999 }

		-- Endpoint sem politica -> FORBIDDEN
		local noPolicyResp = server:HandleIncoming("Test.NoPolicy", playerA, { Payload = {} })
		assert(
			not noPolicyResp.Ok
				and noPolicyResp.Error ~= nil
				and noPolicyResp.Error.Code == "FORBIDDEN",
			"Endpoint sem politica explicita deve ser bloqueado com FORBIDDEN"
		)
		assert(unlabeledCalls == 0, "Handler sem politica nunca deve executar")

		-- Tentativa de injetar campo autoritativo reservado (FinalDamage) -> INVALID_PAYLOAD
		sessionOpen = true
		local spoofResp = server:HandleIncoming("Account.UpdatePreference", playerA, {
			Payload = { OwnerUserId = 101, Locale = "pt-BR", FinalDamage = 99999 },
			RequestId = "req-spoof",
		})
		assert(
			not spoofResp.Ok
				and spoofResp.Error ~= nil
				and spoofResp.Error.Code == "INVALID_PAYLOAD"
				and spoofResp.Error.Detail == nil,
			"Campo autoritativo reservado deve ser bloqueado sem vazar detalhe interno ao cliente"
		)

		-- Jogador A tentando alterar recurso de jogador B (OwnerUserId = 202) -> FORBIDDEN
		local wrongOwnerResp = server:HandleIncoming("Account.UpdatePreference", playerA, {
			Payload = { OwnerUserId = 202, Locale = "pt-BR" },
			RequestId = "req-owner",
		})
		assert(
			not wrongOwnerResp.Ok
				and wrongOwnerResp.Error ~= nil
				and wrongOwnerResp.Error.Code == "FORBIDDEN",
			"Violacao de titularidade deve retornar FORBIDDEN"
		)

		-- Estado autoritativo invalido (sessao fechada) -> INVALID_GAME_STATE
		sessionOpen = false
		local badStateResp = server:HandleIncoming("Account.UpdatePreference", playerA, {
			Payload = { OwnerUserId = 101, Locale = "pt-BR" },
			RequestId = "req-state",
		})
		assert(
			not badStateResp.Ok
				and badStateResp.Error ~= nil
				and badStateResp.Error.Code == "INVALID_GAME_STATE",
			"Pre-condicao de estado invalida deve retornar INVALID_GAME_STATE"
		)

		-- Fluxo valido com titularidade e estado corretos
		sessionOpen = true
		local okResp = server:HandleIncoming("Account.UpdatePreference", playerA, {
			Payload = { OwnerUserId = 101, Locale = "pt-BR" },
			RequestId = "req-ok",
		})
		assert(okResp.Ok and sensitiveCalls == 1, "Operacao sensivel valida deve suceder")

		-- Jogador comum em endpoint privilegiado -> FORBIDDEN; Admin -> Ok
		local playerAdminResp = server:HandleIncoming("Admin.Inspect", playerA, { Payload = {} })
		assert(
			not playerAdminResp.Ok
				and playerAdminResp.Error ~= nil
				and playerAdminResp.Error.Code == "FORBIDDEN",
			"Jogador comum deve ser bloqueado em endpoint privilegiado"
		)
		local adminOkResp = server:HandleIncoming("Admin.Inspect", adminUser, { Payload = {} })
		assert(
			adminOkResp.Ok and adminCalls == 1,
			"Admin autorizado deve executar endpoint privilegiado"
		)

		local summary = guard:GetAuditSummary()
		assert(
			summary.AllowedCount == 2 and summary.DeniedCount >= 5 and summary.ActiveLocksCount == 0,
			"Resumo de auditoria deve contabilizar permissoes, negacoes e zero locks vazados"
		)
	end
)

testCase("Impede reentrancia em operacao sensivel e libera lock mesmo em excecao", function()
	local _, _, guard = createProdSetup({
		AdminUserIds = { 500 },
	})

	local actor = { UserId = 500 }
	local nestedBlocked = false
	local policy: SecurityGuard.EndpointSecurityPolicy = {
		Sensitivity = "Sensitive",
		PreventReentrancy = true,
	}

	local outer = guard:GuardSensitiveOperation("Economy.Commit", actor, policy, function()
		local inner = guard:GuardSensitiveOperation("Economy.Commit", actor, policy, function()
			return "nao-deveria-rodar"
		end)
		if not inner.Ok and inner.Code == "OPERATION_IN_PROGRESS" then
			nestedBlocked = true
		end
		return "outer-ok"
	end)
	assert(outer.Ok and outer.Data == "outer-ok", "Chamada externa valida deve concluir")
	assert(nestedBlocked, "Reentrancia concorrente do mesmo remetente deve ser bloqueada")
	assert(guard:GetAuditSummary().ActiveLocksCount == 0, "Lock deve ser liberado apos sucesso")

	-- Mesmo quando a operacao lanca excecao, o lock deve ser liberado
	local crashed = guard:GuardSensitiveOperation("Economy.Commit", actor, policy, function()
		error("erro-simulado")
	end)
	assert(not crashed.Ok and crashed.Code == "HANDLER_FAILED", "Excecao capturada com seguranca")
	assert(guard:GetAuditSummary().ActiveLocksCount == 0, "Lock deve ser liberado apos excecao")

	local afterCrash = guard:GuardSensitiveOperation("Economy.Commit", actor, policy, function()
		return "recuperado"
	end)
	assert(
		afterCrash.Ok and afterCrash.Data == "recuperado",
		"Nova chamada apos excecao deve passar"
	)
end)

testCase(
	"Aplica rate limit global por remetente, cooldown configuravel e limpeza ao desconectar",
	function()
		local now = 100
		local _, logger, guard = createProdSetup({
			Clock = function()
				return now
			end,
			GlobalRateLimit = {
				MaxRequests = 2,
				WindowSeconds = 10,
			},
			AbuseCooldown = {
				ViolationThreshold = 2,
				WindowSeconds = 30,
				CooldownSeconds = 15,
			},
		})

		local server = NetworkServer.new(NetworkContracts, {
			Clock = function()
				return now
			end,
			SecurityGuard = (guard :: unknown) :: NetworkServer.SecurityGuardApi,
			ErrorReporter = logger:CreateNetworkErrorReporter(),
		})

		local function registerSimple(name: string)
			assert(
				server:RegisterEndpoint({
					Name = name,
					Kind = "RemoteEvent",
					Direction = "ClientToServer",
					RateLimit = { MaxRequests = 10, WindowSeconds = 10 },
					RequestSchema = {
						MaxFields = 0,
						MaxFieldNameLength = 0,
						MaxRequestIdLength = 16,
						Fields = {},
					},
				}, function()
					return NetworkContracts.Ok(nil)
				end, {
					Sensitivity = "Standard",
				}).Ok,
				`Registro {name}`
			)
		end

		registerSimple("Ep.One")
		registerSimple("Ep.Two")
		registerSimple("Ep.Three")
		assert(server:Init().Ok and server:Start().Ok, "Init e Start")

		local spammer = { UserId = 303 }
		assert(server:HandleIncoming("Ep.One", spammer, { Payload = {} }).Ok, "1a chamada global")
		assert(server:HandleIncoming("Ep.Two", spammer, { Payload = {} }).Ok, "2a chamada global")

		-- 3a chamada em endpoint diferente estoura rate limit GLOBAL (1a violacao)
		local hit1 = server:HandleIncoming("Ep.Three", spammer, { Payload = {} })
		assert(
			not hit1.Ok and hit1.Error ~= nil and hit1.Error.Code == "RATE_LIMITED",
			"3a chamada entre endpoints diferentes deve ser barrada pelo rate limit global"
		)

		-- 4a chamada (2a violacao -> ativa cooldown de 15s)
		local hit2 = server:HandleIncoming("Ep.Three", spammer, { Payload = {} })
		assert(
			not hit2.Ok and hit2.Error ~= nil and hit2.Error.Code == "RATE_LIMITED",
			"2a violacao"
		)

		-- Mesmo apos expirar a janela de 10s do rate limit, cooldown de 15s ainda bloqueia (now = 112)
		now = 112
		local duringCooldown = server:HandleIncoming("Ep.One", spammer, { Payload = {} })
		assert(
			not duringCooldown.Ok
				and duringCooldown.Error ~= nil
				and duringCooldown.Error.Code == "RATE_LIMITED",
			"Cooldown temporario deve continuar bloqueando ate expirar"
		)

		-- Apos expirar cooldown (now = 116), chamadas voltam a ser permitidas (sem banimento automatico)
		now = 116
		assert(
			server:HandleIncoming("Ep.One", spammer, { Payload = {} }).Ok,
			"Apos fim do cooldown temporario, remetente volta a operar normalmente"
		)

		-- ClearSenderRateLimit limpa tambem estado no SecurityGuard
		server:ClearSenderRateLimit(spammer)
		assert(
			server:HandleIncoming("Ep.Two", spammer, { Payload = {} }).Ok,
			"Limpeza ao desconectar zera rate limit global e cooldown"
		)
	end
)

testCase("Integra CreateDiagnosticsAuthorizer ao DevDiagnostics", function()
	local devCfg = ServerConfig.new(SharedConfig, ServerConfigDefinitions, {
		Runtime = { IsStudio = true, PlaceId = 0 },
		FeatureFlagOverrides = {
			AllowStudioDevAccess = false,
		},
		SectionOverrides = {
			Security = {
				AdminUserIds = { 777 },
			},
		},
	})
	local logger = Logger.FromConfig(devCfg:GetSnapshot(), { MirrorToRobloxOutput = false })
	local guard = SecurityGuard.new({ Config = devCfg, Logger = logger })
	local diag = DevDiagnostics.new({
		Config = devCfg,
		Logger = logger,
		Authorizer = guard:CreateDiagnosticsAuthorizer(),
	})

	local denied = diag:GetHealthSnapshot({ UserId = 100 })
	assert(
		not denied.Ok and denied.Error ~= nil and denied.Error.Code == "UNAUTHORIZED",
		"Jogador sem Diagnostics.Read deve ser negado"
	)

	local allowed = diag:GetHealthSnapshot({ UserId = 777 })
	assert(allowed.Ok and allowed.Snapshot ~= nil, "Admin com Diagnostics.Read deve ser autorizado")
end)

testCase(
	"validate_repo bloqueia codigo cliente/Shared que referencia servicos exclusivos do servidor",
	function()
		local fixtureBase = "build/_boundary_validation_fixture"
		if not fs.isDir("build") then
			fs.writeDir("build")
		end
		if fs.isDir(fixtureBase) then
			fs.removeDir(fixtureBase)
		end
		fs.writeDir(`{fixtureBase}/src/StarterPlayer/StarterPlayerScripts`)
		fs.writeDir(`{fixtureBase}/src/ReplicatedStorage/Shared`)

		-- Comentario mencionando ServerStorage NAO deve gerar falso positivo
		fs.writeFile(
			`{fixtureBase}/src/ReplicatedStorage/Shared/CleanShared.luau`,
			"--!strict\n-- Comentario: ServerStorage e DataStoreService ficam apenas no servidor.\nreturn {}\n"
		)
		local cleanRes = process.exec("lune", {
			"run",
			"tools/validation/validate_repo.luau",
			"--",
			"--scan-dir",
			fixtureBase,
		})
		assert(
			cleanRes.ok,
			`Comentario em Shared nao deveria gerar falso positivo: {cleanRes.stderr}`
		)

		-- Codigo real no cliente referenciando DataStoreService DEVE ser bloqueado
		fs.writeFile(
			`{fixtureBase}/src/StarterPlayer/StarterPlayerScripts/BadClient.luau`,
			'--!strict\nlocal ds = game:GetService("DataStoreService")\nreturn ds\n'
		)
		local badRes = process.exec("lune", {
			"run",
			"tools/validation/validate_repo.luau",
			"--",
			"--scan-dir",
			fixtureBase,
		})
		fs.removeDir(fixtureBase)
		assert(
			not badRes.ok,
			"Referencia a DataStoreService no cliente deve falhar em validate_repo"
		)
		assert(
			string.find(badRes.stderr, "Violacao de separacao cliente/servidor", 1, true) ~= nil,
			`Mensagem esperada de violacao de fronteira, obtido: {badRes.stderr}`
		)
	end
)

stdio.write(`\nResumo testes unitarios Seguranca (Lune): {passed} passaram, {failed} falharam.\n`)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
