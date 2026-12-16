--!strict

--[=[
	Guarda autoritativo de seguranca inicial no servidor (ARC-007 — Seguranca inicial).

	Modulo proprietario: `ServerScriptService/Core/SecurityGuard`.

	Responsabilidades:
	- Manter a autoridade de identidade, papeis, permissoes e operacoes sensiveis exclusivamente
	  no servidor (TDD §14.3 e §19): o cliente nunca pode definir resultados, papeis ou contornar
	  validacoes.
	- Aplicar politica `default-deny` para operacoes sensiveis e privilegiadas (`Sensitive`,
	  `Privileged`), verificacao de papeis/permissoes, verificacao de titularidade (`Ownership`),
	  bloqueio contra injecao de campos autoritativos, verificacao de estado autoritativo do jogo
	  (`ValidateState`) e protecao contra reentrancia/execucao concorrente (`PreventReentrancy`).
	- Aplicar rate limiting global configuravel por remetente (complementando o rate limit por
	  endpoint da ARC-003) e rastreamento auditado de violacoes (com cooldown temporario opcional
	  configuravel, sem banimento automatico nem regras inventadas de moderacao/DEC-019).
	- Registrar trilha de auditoria estruturada via `Logger` (ARC-006) sem vazar detalhes internos
	  ou credenciais.

	Fronteira de seguranca:
	- Reside exclusivamente em `ServerScriptService/Core`.
	- Nunca usa `_G` ou `shared`.
	- Papel implicito de `Developer` em Studio so pode ser concedido em `Development` quando
	  `Security.AllowStudioImplicitDevRole == true` E feature flag `AllowStudioDevAccess == true`.
]=]

export type RoleName = "Player" | "Moderator" | "Admin" | "Developer"

export type SensitivityLevel = "Standard" | "Sensitive" | "Privileged"

export type SecurityErrorCode =
	"UNAUTHORIZED"
	| "FORBIDDEN"
	| "RATE_LIMITED"
	| "INVALID_PAYLOAD"
	| "INVALID_GAME_STATE"
	| "OPERATION_IN_PROGRESS"
	| "HANDLER_FAILED"

export type SenderIdentity = {
	SenderKey: string,
	UserId: number?,
	IsStudio: boolean,
}

export type GlobalRateLimitPolicy = {
	MaxRequests: number,
	WindowSeconds: number,
}

export type AbuseCooldownPolicy = {
	ViolationThreshold: number,
	WindowSeconds: number,
	CooldownSeconds: number,
}

export type SecurityCheckContext = {
	Operation: string,
	Sender: unknown,
	Identity: SenderIdentity,
	Roles: { RoleName },
	Payload: { [string]: unknown }?,
	RequestId: string?,
}

export type EndpointSecurityPolicy = {
	Sensitivity: SensitivityLevel,
	RequiredRoles: { RoleName }?,
	RequiredPermissions: { string }?,
	-- Quando definido, valida que payload[RequireOwnershipField] == Identity.UserId (ou ator privilegiado se permitido).
	RequireOwnershipField: string?,
	AllowPrivilegedBypassOwnership: boolean?,
	-- Campos autoritativos adicionais que o cliente nunca pode fornecer neste endpoint.
	ForbidAuthoritativeFields: { string }?,
	-- Padrao true para Sensitive/Privileged: impede execucao concorrente do mesmo remetente na operacao.
	PreventReentrancy: boolean?,
	-- Passo 6 do TDD §14.3: verificacao autoritativa do estado atual do jogo antes do handler.
	ValidateState: ((context: SecurityCheckContext) -> (boolean, string?))?,
	-- Regra adicional de autorizacao de dominio executada exclusivamente no servidor.
	Authorize: ((context: SecurityCheckContext) -> (boolean, string?))?,
}

export type SecurityDecision = {
	Allowed: boolean,
	Code: SecurityErrorCode?,
	PublicMessage: string?,
	InternalReason: string?,
	ReleaseLock: (() -> ())?,
}

export type SensitiveOperationResult<T> = {
	Ok: boolean,
	Data: T?,
	Code: SecurityErrorCode?,
	Message: string?,
}

export type SecurityAuditSummary = {
	TotalEvaluations: number,
	AllowedCount: number,
	DeniedCount: number,
	ViolationsCount: number,
	ActiveLocksCount: number,
}

export type ConfigLike = {
	GetEnvironment: (self: ConfigLike) -> string,
	IsDevelopment: (self: ConfigLike) -> boolean,
	IsStudio: (self: ConfigLike) -> boolean,
	GetSnapshot: (
		self: ConfigLike
	) -> {
		Security: {
			DefaultDenySensitiveOperations: boolean,
			AllowStudioImplicitDevRole: boolean,
			AuditAllSensitiveOperations: boolean,
			AuditDeniedAccess: boolean,
			AuditSecurityViolations: boolean,
			AdminUserIds: { number },
			ModeratorUserIds: { number },
			DeveloperUserIds: { number },
		},
	},
	IsFeatureEnabled: (self: ConfigLike, flagName: string) -> boolean,
}

export type LoggerLike = {
	Info: (
		self: LoggerLike,
		moduleName: string,
		message: string,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> unknown,
	Warn: (
		self: LoggerLike,
		moduleName: string,
		message: string,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> unknown,
	Error: (
		self: LoggerLike,
		moduleName: string,
		message: string,
		errorContext: {
			Code: string,
			Module: string?,
			Operation: string?,
			Detail: string?,
			TraceId: string?,
		}?,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> unknown,
}

export type SecurityGuardOptions = {
	Config: ConfigLike,
	Logger: LoggerLike?,
	Clock: (() -> number)?,
	-- Opcional: provedor server-only adicional de papeis (ex.: futura integracao com Group Ranks).
	RoleResolver: ((userId: number) -> { RoleName })?,
	-- Opcional: limite global explicito por remetente (nenhum numero magico de gameplay e inventado).
	GlobalRateLimit: GlobalRateLimitPolicy?,
	-- Opcional: cooldown temporario configuravel apos violacoes repetidas (nunca aplica banimento automatico).
	AbuseCooldown: AbuseCooldownPolicy?,
	-- Quando true, endpoints sem politica explicita sao negados por padrao (default-deny).
	RequireExplicitEndpointPolicy: boolean?,
}

type UnknownTable = { [unknown]: unknown }

type SecurityGuardFields = {
	_config: ConfigLike,
	_logger: LoggerLike?,
	_clock: () -> number,
	_roleResolver: ((userId: number) -> { RoleName })?,
	_globalRateLimit: GlobalRateLimitPolicy?,
	_abuseCooldown: AbuseCooldownPolicy?,
	_requireExplicitEndpointPolicy: boolean,
	_adminSet: { [number]: boolean },
	_moderatorSet: { [number]: boolean },
	_developerSet: { [number]: boolean },
	_endpointPolicies: { [string]: EndpointSecurityPolicy },
	_globalRateBuckets: { [string]: { number } },
	_violationBuckets: { [string]: { number } },
	_cooldownUntil: { [string]: number },
	_activeLocks: { [string]: boolean },
	_activeLocksCount: number,
	_totalEvaluations: number,
	_allowedCount: number,
	_deniedCount: number,
	_violationsCount: number,
}

local GuardMethods = {}
GuardMethods.__index = GuardMethods

type InternalSecurityGuard = typeof(setmetatable({} :: SecurityGuardFields, GuardMethods))

export type SecurityGuardInstance = InternalSecurityGuard

local SecurityGuard = {}

local VALID_ROLES: { [string]: boolean } = table.freeze({
	Player = true,
	Moderator = true,
	Admin = true,
	Developer = true,
})

local VALID_SENSITIVITIES: { [string]: boolean } = table.freeze({
	Standard = true,
	Sensitive = true,
	Privileged = true,
})

local ROLE_PERMISSIONS: { [RoleName]: { [string]: boolean } } = table.freeze({
	Player = table.freeze({
		["Gameplay.Standard"] = true,
	}),
	Moderator = table.freeze({
		["Gameplay.Standard"] = true,
		["Moderation.Read"] = true,
		["Security.Audit.Read"] = true,
	}),
	Admin = table.freeze({
		["Gameplay.Standard"] = true,
		["Moderation.Read"] = true,
		["Security.Audit.Read"] = true,
		["Diagnostics.Read"] = true,
		["Admin.Execute"] = true,
	}),
	Developer = table.freeze({
		["Gameplay.Standard"] = true,
		["Moderation.Read"] = true,
		["Security.Audit.Read"] = true,
		["Diagnostics.Read"] = true,
		["Admin.Execute"] = true,
		["Dev.Tools"] = true,
	}),
})

-- Campos autoritativos reservados que o cliente nunca pode fornecer em operacoes sensiveis/privilegiadas.
local RESERVED_AUTHORITATIVE_FIELDS: { [string]: boolean } = table.freeze({
	isadmin = true,
	isdeveloper = true,
	ismoderator = true,
	role = true,
	roles = true,
	permissions = true,
	serverauthorized = true,
	bypassvalidation = true,
	forcedresult = true,
	finaldamage = true,
	grantitems = true,
	setbalance = true,
	setreputation = true,
})

local function isFiniteNumber(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isPositiveInteger(value: unknown): boolean
	if not isFiniteNumber(value) then
		return false
	end
	local num = value :: number
	return num >= 1 and math.floor(num) == num
end

local function isNonEmptyString(value: unknown): boolean
	if type(value) ~= "string" then
		return false
	end
	return string.match(value, "%S") ~= nil
end

local function buildUserIdSet(ids: { number }): { [number]: boolean }
	local set: { [number]: boolean } = {}
	for _, userId in ids do
		if isPositiveInteger(userId) then
			set[userId] = true
		end
	end
	return table.freeze(set)
end

local function shouldAudit(self: InternalSecurityGuard): boolean
	if self._logger == nil then
		return false
	end
	return self._config:IsFeatureEnabled("EnableSecurityAuditLogging")
end

local function auditInfo(
	self: InternalSecurityGuard,
	message: string,
	operation: string,
	context: { [string]: unknown },
	traceId: string?
)
	if not shouldAudit(self) then
		return
	end
	local logger = self._logger :: LoggerLike
	pcall(logger.Info, logger, "SecurityGuard", message, context, operation, traceId)
end

local function auditWarn(
	self: InternalSecurityGuard,
	message: string,
	operation: string,
	context: { [string]: unknown },
	traceId: string?
)
	if not shouldAudit(self) then
		return
	end
	local logger = self._logger :: LoggerLike
	pcall(logger.Warn, logger, "SecurityGuard", message, context, operation, traceId)
end

local function pruneWindow(timestamps: { number }, now: number, windowSeconds: number)
	local windowStart = now - windowSeconds
	local writeIndex = 1
	for readIndex = 1, #timestamps do
		local recordedAt = timestamps[readIndex]
		if recordedAt > windowStart and recordedAt <= now then
			timestamps[writeIndex] = recordedAt
			writeIndex += 1
		end
	end
	for clearIndex = writeIndex, #timestamps do
		timestamps[clearIndex] = nil
	end
end

local function deny(
	self: InternalSecurityGuard,
	code: SecurityErrorCode,
	publicMessage: string,
	internalReason: string,
	operation: string,
	identity: SenderIdentity?,
	traceId: string?,
	recordAsViolation: boolean
): SecurityDecision
	self._deniedCount += 1

	local senderKey = if identity ~= nil then identity.SenderKey else "unknown"
	local userId = if identity ~= nil then identity.UserId else nil

	if recordAsViolation and identity ~= nil then
		self:RecordViolation(identity.SenderKey, operation, code, internalReason)
	end

	local securityCfg = self._config:GetSnapshot().Security
	if securityCfg.AuditDeniedAccess then
		auditWarn(self, `Acesso/operacao negada ({code}) em '{operation}'.`, operation, {
			Code = code,
			SenderKey = senderKey,
			UserId = userId,
			Reason = internalReason,
		}, traceId)
	end

	return table.freeze({
		Allowed = false,
		Code = code,
		PublicMessage = publicMessage,
		InternalReason = internalReason,
		ReleaseLock = nil,
	})
end

local function findForbiddenAuthoritativeField(
	payload: unknown,
	extraForbidden: { [string]: boolean },
	checkReserved: boolean,
	ancestors: { [UnknownTable]: boolean }
): string?
	if type(payload) ~= "table" then
		return nil
	end
	local tbl = payload :: UnknownTable
	if ancestors[tbl] then
		return nil
	end
	ancestors[tbl] = true

	for rawKey, rawVal in tbl do
		if type(rawKey) == "string" then
			local lowerKey = string.lower(rawKey)
			if extraForbidden[lowerKey] then
				ancestors[tbl] = nil
				return rawKey
			end
			if checkReserved and RESERVED_AUTHORITATIVE_FIELDS[lowerKey] then
				ancestors[tbl] = nil
				return rawKey
			end
		end
		if type(rawVal) == "table" then
			local nestedFound =
				findForbiddenAuthoritativeField(rawVal, extraForbidden, checkReserved, ancestors)
			if nestedFound ~= nil then
				ancestors[tbl] = nil
				return nestedFound
			end
		end
	end

	ancestors[tbl] = nil
	return nil
end

function SecurityGuard.ValidatePolicy(policy: unknown): (boolean, string?)
	if type(policy) ~= "table" then
		return false, "Politica de seguranca deve ser uma tabela."
	end

	local candidate = policy :: UnknownTable
	if
		type(candidate.Sensitivity) ~= "string" or not VALID_SENSITIVITIES[candidate.Sensitivity]
	then
		return false, "Campo 'Sensitivity' deve ser 'Standard', 'Sensitive' ou 'Privileged'."
	end

	if candidate.RequiredRoles ~= nil then
		if type(candidate.RequiredRoles) ~= "table" then
			return false, "Campo 'RequiredRoles' deve ser uma lista de papeis validos."
		end
		for _, role in candidate.RequiredRoles :: { unknown } do
			if type(role) ~= "string" or not VALID_ROLES[role] then
				return false, `Papel invalido em RequiredRoles: '{tostring(role)}'.`
			end
		end
	end

	if candidate.RequiredPermissions ~= nil then
		if type(candidate.RequiredPermissions) ~= "table" then
			return false, "Campo 'RequiredPermissions' deve ser uma lista de strings."
		end
		for _, perm in candidate.RequiredPermissions :: { unknown } do
			if not isNonEmptyString(perm) then
				return false, "Permissao invalida em RequiredPermissions."
			end
		end
	end

	if
		candidate.RequireOwnershipField ~= nil
		and not isNonEmptyString(candidate.RequireOwnershipField)
	then
		return false, "Campo 'RequireOwnershipField' deve ser uma string nao vazia ou nil."
	end

	if
		candidate.AllowPrivilegedBypassOwnership ~= nil
		and type(candidate.AllowPrivilegedBypassOwnership) ~= "boolean"
	then
		return false, "Campo 'AllowPrivilegedBypassOwnership' deve ser booleano ou nil."
	end

	if candidate.ForbidAuthoritativeFields ~= nil then
		if type(candidate.ForbidAuthoritativeFields) ~= "table" then
			return false, "Campo 'ForbidAuthoritativeFields' deve ser uma lista de strings."
		end
		for _, fieldName in candidate.ForbidAuthoritativeFields :: { unknown } do
			if not isNonEmptyString(fieldName) then
				return false, "Entrada invalida em ForbidAuthoritativeFields."
			end
		end
	end

	if candidate.PreventReentrancy ~= nil and type(candidate.PreventReentrancy) ~= "boolean" then
		return false, "Campo 'PreventReentrancy' deve ser booleano ou nil."
	end

	if candidate.ValidateState ~= nil and type(candidate.ValidateState) ~= "function" then
		return false, "Campo 'ValidateState' deve ser uma funcao ou nil."
	end

	if candidate.Authorize ~= nil and type(candidate.Authorize) ~= "function" then
		return false, "Campo 'Authorize' deve ser uma funcao ou nil."
	end

	-- Politica fail-safe: operacao Privileged exige requisito explicito de acesso.
	if candidate.Sensitivity == "Privileged" then
		local hasRoles = candidate.RequiredRoles ~= nil
			and #(candidate.RequiredRoles :: { unknown }) > 0
		local hasPerms = candidate.RequiredPermissions ~= nil
			and #(candidate.RequiredPermissions :: { unknown }) > 0
		local hasAuth = candidate.Authorize ~= nil
		if not hasRoles and not hasPerms and not hasAuth then
			return false,
				"Politica 'Privileged' exige RequiredRoles, RequiredPermissions ou Authorize explicito (default-deny)."
		end
	end

	return true, nil
end

local function isValidActorUserId(self: InternalSecurityGuard, value: unknown): boolean
	if not isFiniteNumber(value) then
		return false
	end
	local num = value :: number
	if math.floor(num) ~= num or num == 0 then
		return false
	end
	if num >= 1 then
		return true
	end
	-- Em testes multiplayer (Local Server) no Roblox Studio, jogadores simulados recebem UserIds negativos (-1, -2...).
	-- Permitir apenas em Development dentro do Studio; Test e Production exigem sempre UserId >= 1.
	return self._config:IsDevelopment() and self._config:IsStudio()
end

function GuardMethods.ResolveIdentity(self: InternalSecurityGuard, sender: unknown): SenderIdentity?
	local senderType = type(sender)
	if senderType == "number" then
		if isValidActorUserId(self, sender) then
			local uid = sender :: number
			return table.freeze({
				SenderKey = tostring(uid),
				UserId = uid,
				IsStudio = self._config:IsStudio(),
			})
		end
		return nil
	elseif senderType == "table" or senderType == "userdata" then
		local ok, rawUserId = pcall(function()
			return (sender :: { UserId: unknown }).UserId
		end)
		if ok and isValidActorUserId(self, rawUserId) then
			local uid = rawUserId :: number
			return table.freeze({
				SenderKey = tostring(uid),
				UserId = uid,
				IsStudio = self._config:IsStudio(),
			})
		end
		return nil
	end
	return nil
end

function GuardMethods.GetRolesForIdentity(
	self: InternalSecurityGuard,
	identity: SenderIdentity
): { RoleName }
	local roleSet: { [RoleName]: boolean } = {
		Player = true,
	}

	local userId = identity.UserId
	if userId ~= nil then
		if self._moderatorSet[userId] then
			roleSet.Moderator = true
		end
		if self._adminSet[userId] then
			roleSet.Admin = true
		end
		if self._developerSet[userId] then
			roleSet.Developer = true
		end

		if self._roleResolver ~= nil then
			local ok, extraRoles = pcall(self._roleResolver, userId)
			if ok and type(extraRoles) == "table" then
				for _, role in extraRoles :: { unknown } do
					if type(role) == "string" and VALID_ROLES[role] then
						roleSet[role :: RoleName] = true
					end
				end
			end
		end
	end

	-- Papel implicito de Developer no Studio: exclusivamente em Development + dupla trava de configuracao.
	local secCfg = self._config:GetSnapshot().Security
	if
		self._config:IsDevelopment()
		and self._config:IsStudio()
		and secCfg.AllowStudioImplicitDevRole == true
		and self._config:IsFeatureEnabled("AllowStudioDevAccess")
	then
		roleSet.Developer = true
	end

	local roles: { RoleName } = {}
	for _, orderedRole in { "Player", "Moderator", "Admin", "Developer" } do
		if roleSet[orderedRole :: RoleName] then
			table.insert(roles, orderedRole :: RoleName)
		end
	end
	return table.freeze(roles)
end

function GuardMethods.GetRolesForSender(self: InternalSecurityGuard, sender: unknown): { RoleName }
	local identity = self:ResolveIdentity(sender)
	if identity == nil then
		return table.freeze({})
	end
	return self:GetRolesForIdentity(identity)
end

function GuardMethods.HasRole(self: InternalSecurityGuard, sender: unknown, role: RoleName): boolean
	local roles = self:GetRolesForSender(sender)
	for _, assigned in roles do
		if assigned == role then
			return true
		end
	end
	return false
end

function GuardMethods.HasPermission(
	self: InternalSecurityGuard,
	sender: unknown,
	permission: string
): boolean
	if not isNonEmptyString(permission) then
		return false
	end
	local roles = self:GetRolesForSender(sender)
	for _, role in roles do
		local permMap = ROLE_PERMISSIONS[role]
		if permMap ~= nil and permMap[permission] == true then
			return true
		end
	end
	return false
end

function GuardMethods.CheckOwnership(
	self: InternalSecurityGuard,
	sender: unknown,
	targetOwnerUserId: number,
	allowPrivilegedOverride: boolean?
): (boolean, string?)
	local identity = self:ResolveIdentity(sender)
	if identity == nil or identity.UserId == nil then
		return false, "Identidade do remetente nao autenticada."
	end
	if not isValidActorUserId(self, targetOwnerUserId) then
		return false, "Identificador de titularidade alvo invalido."
	end
	if identity.UserId == targetOwnerUserId then
		return true, nil
	end
	if allowPrivilegedOverride == true then
		if self:HasRole(sender, "Admin") or self:HasRole(sender, "Developer") then
			return true, nil
		end
	end
	return false, "Ator nao e titular do recurso solicitado."
end

function GuardMethods.RecordViolation(
	self: InternalSecurityGuard,
	senderKey: string,
	operation: string,
	code: string,
	detail: string?
)
	if not isNonEmptyString(senderKey) then
		return
	end

	self._violationsCount += 1
	local now = self._clock()

	local secCfg = self._config:GetSnapshot().Security
	if secCfg.AuditSecurityViolations then
		auditWarn(self, `Violacao de seguranca registrada ({code}) em '{operation}'.`, operation, {
			SenderKey = senderKey,
			Code = code,
			Detail = detail,
		}, nil)
	end

	if self._abuseCooldown ~= nil then
		local policy = self._abuseCooldown
		local bucket = self._violationBuckets[senderKey]
		if bucket == nil then
			bucket = {}
			self._violationBuckets[senderKey] = bucket
		end
		pruneWindow(bucket, now, policy.WindowSeconds)
		table.insert(bucket, now)

		if #bucket >= policy.ViolationThreshold then
			local untilTime = now + policy.CooldownSeconds
			self._cooldownUntil[senderKey] = untilTime
			table.clear(bucket)
			auditWarn(
				self,
				`Cooldown temporario aplicado ao remetente apos violacoes repetidas.`,
				operation,
				{
					SenderKey = senderKey,
					CooldownSeconds = policy.CooldownSeconds,
					Threshold = policy.ViolationThreshold,
				},
				nil
			)
		end
	end
end

function GuardMethods.IsInCooldown(
	self: InternalSecurityGuard,
	senderKey: string
): (boolean, number)
	local untilTime = self._cooldownUntil[senderKey]
	if untilTime == nil then
		return false, 0
	end
	local now = self._clock()
	if now >= untilTime then
		self._cooldownUntil[senderKey] = nil
		return false, 0
	end
	return true, untilTime - now
end

function GuardMethods.CheckPreRequest(
	self: InternalSecurityGuard,
	endpointName: string,
	sender: unknown,
	requestId: string?
): SecurityDecision
	local identity = self:ResolveIdentity(sender)
	if identity == nil then
		return deny(
			self,
			"UNAUTHORIZED",
			"Remetente nao autenticado.",
			"Identidade invalida na fronteira de entrada.",
			endpointName,
			nil,
			requestId,
			false
		)
	end

	local inCooldown, remaining = self:IsInCooldown(identity.SenderKey)
	if inCooldown then
		return deny(
			self,
			"RATE_LIMITED",
			"Solicitacoes temporariamente limitadas. Tente novamente em instantes.",
			`cooldown ativo ({math.ceil(remaining)}s restantes)`,
			endpointName,
			identity,
			requestId,
			false
		)
	end

	if self._globalRateLimit ~= nil then
		local limit = self._globalRateLimit
		local now = self._clock()
		local bucket = self._globalRateBuckets[identity.SenderKey]
		if bucket == nil then
			bucket = {}
			self._globalRateBuckets[identity.SenderKey] = bucket
		end
		pruneWindow(bucket, now, limit.WindowSeconds)
		if #bucket >= limit.MaxRequests then
			return deny(
				self,
				"RATE_LIMITED",
				"Limite global de frequencia excedido.",
				`global_max={limit.MaxRequests}, janela={limit.WindowSeconds}s`,
				endpointName,
				identity,
				requestId,
				true
			)
		end
		table.insert(bucket, now)
	end

	return table.freeze({
		Allowed = true,
		Code = nil,
		PublicMessage = nil,
		InternalReason = nil,
		ReleaseLock = nil,
	})
end

function GuardMethods.RegisterEndpointPolicy(
	self: InternalSecurityGuard,
	endpointName: string,
	policy: EndpointSecurityPolicy
): (boolean, string?)
	if not isNonEmptyString(endpointName) then
		return false, "Nome de endpoint invalido para politica de seguranca."
	end
	local valid, reason = SecurityGuard.ValidatePolicy(policy)
	if not valid then
		return false, reason
	end

	local frozenPolicy: EndpointSecurityPolicy = table.freeze({
		Sensitivity = policy.Sensitivity,
		RequiredRoles = if policy.RequiredRoles ~= nil
			then table.freeze(table.clone(policy.RequiredRoles))
			else nil,
		RequiredPermissions = if policy.RequiredPermissions ~= nil
			then table.freeze(table.clone(policy.RequiredPermissions))
			else nil,
		RequireOwnershipField = policy.RequireOwnershipField,
		AllowPrivilegedBypassOwnership = policy.AllowPrivilegedBypassOwnership == true,
		ForbidAuthoritativeFields = if policy.ForbidAuthoritativeFields ~= nil
			then table.freeze(table.clone(policy.ForbidAuthoritativeFields))
			else nil,
		PreventReentrancy = if policy.PreventReentrancy ~= nil
			then policy.PreventReentrancy
			else (policy.Sensitivity ~= "Standard"),
		ValidateState = policy.ValidateState,
		Authorize = policy.Authorize,
	})

	self._endpointPolicies[endpointName] = frozenPolicy
	return true, nil
end

function GuardMethods.GetEndpointPolicy(
	self: InternalSecurityGuard,
	endpointName: string
): EndpointSecurityPolicy?
	return self._endpointPolicies[endpointName]
end

local function evaluateWithPolicy(
	self: InternalSecurityGuard,
	operationName: string,
	sender: unknown,
	policy: EndpointSecurityPolicy,
	payload: { [string]: unknown }?,
	requestId: string?
): SecurityDecision
	self._totalEvaluations += 1

	local identity = self:ResolveIdentity(sender)
	if identity == nil then
		return deny(
			self,
			"UNAUTHORIZED",
			"Remetente nao autenticado.",
			"Remetente sem UserId valido.",
			operationName,
			nil,
			requestId,
			false
		)
	end

	-- 1. Defesa em profundidade contra cliente enviando campos autoritativos
	if payload ~= nil then
		local extraForbidden: { [string]: boolean } = {}
		if policy.ForbidAuthoritativeFields ~= nil then
			for _, fieldName in policy.ForbidAuthoritativeFields do
				extraForbidden[string.lower(fieldName)] = true
			end
		end
		local checkReserved = policy.Sensitivity ~= "Standard"
		local forbiddenField =
			findForbiddenAuthoritativeField(payload, extraForbidden, checkReserved, {})
		if forbiddenField ~= nil then
			return deny(
				self,
				"INVALID_PAYLOAD",
				"Solicitacao contem campo reservado exclusivo do servidor.",
				`campo autoritativo rejeitado: {forbiddenField}`,
				operationName,
				identity,
				requestId,
				true
			)
		end
	end

	local roles = self:GetRolesForIdentity(identity)
	local roleLookup: { [RoleName]: boolean } = {}
	for _, role in roles do
		roleLookup[role] = true
	end

	-- 2. Verificacao de papeis obrigatorios (basta possuir um dos papeis exigidos)
	if policy.RequiredRoles ~= nil and #policy.RequiredRoles > 0 then
		local hasRequiredRole = false
		for _, reqRole in policy.RequiredRoles do
			if roleLookup[reqRole] then
				hasRequiredRole = true
				break
			end
		end
		if not hasRequiredRole then
			return deny(
				self,
				"FORBIDDEN",
				"Permissao insuficiente para executar esta operacao.",
				`papel exigido ausente para '{operationName}'`,
				operationName,
				identity,
				requestId,
				true
			)
		end
	end

	-- 3. Verificacao de permissoes granulares (todas as permissoes listadas sao obrigatorias)
	if policy.RequiredPermissions ~= nil and #policy.RequiredPermissions > 0 then
		for _, reqPerm in policy.RequiredPermissions do
			if not self:HasPermission(sender, reqPerm) then
				return deny(
					self,
					"FORBIDDEN",
					"Permissao insuficiente para executar esta operacao.",
					`permissao ausente: {reqPerm}`,
					operationName,
					identity,
					requestId,
					true
				)
			end
		end
	end

	-- 4. Verificacao de titularidade (Ownership)
	if policy.RequireOwnershipField ~= nil then
		local ownerField = policy.RequireOwnershipField
		local rawTargetOwner = if payload ~= nil then payload[ownerField] else nil
		if type(rawTargetOwner) ~= "number" then
			return deny(
				self,
				"FORBIDDEN",
				"Titularidade do recurso nao comprovada.",
				`campo de titularidade '{ownerField}' ausente ou nao numerico`,
				operationName,
				identity,
				requestId,
				true
			)
		end
		local ownerOk, ownerReason =
			self:CheckOwnership(sender, rawTargetOwner, policy.AllowPrivilegedBypassOwnership)
		if not ownerOk then
			return deny(
				self,
				"FORBIDDEN",
				"Operacao negada: recurso pertence a outro jogador.",
				ownerReason or "Falha de titularidade.",
				operationName,
				identity,
				requestId,
				true
			)
		end
	end

	local checkContext: SecurityCheckContext = table.freeze({
		Operation = operationName,
		Sender = sender,
		Identity = identity,
		Roles = roles,
		Payload = payload,
		RequestId = requestId,
	})

	-- 5. Regra de autorizacao adicional de dominio (server-only)
	if policy.Authorize ~= nil then
		local authCallOk, authAllowed, authReason = pcall(policy.Authorize, checkContext)
		if not authCallOk or authAllowed ~= true then
			local detail = if not authCallOk
				then `excecao em Authorize: {tostring(authAllowed)}`
				elseif type(authReason) == "string" then authReason
				else "Negado pela politica de autorizacao."
			return deny(
				self,
				"FORBIDDEN",
				"Operacao nao autorizada pelo servidor.",
				detail,
				operationName,
				identity,
				requestId,
				true
			)
		end
	end

	-- 6. Passo 6 do TDD §14.3: verificacao do estado autoritativo do jogo
	if policy.ValidateState ~= nil then
		local stateCallOk, stateValid, stateReason = pcall(policy.ValidateState, checkContext)
		if not stateCallOk or stateValid ~= true then
			local detail = if not stateCallOk
				then `excecao em ValidateState: {tostring(stateValid)}`
				elseif type(stateReason) == "string" then stateReason
				else "Estado atual invalido para esta operacao."
			return deny(
				self,
				"INVALID_GAME_STATE",
				"Operacao nao permitida no estado atual.",
				detail,
				operationName,
				identity,
				requestId,
				false
			)
		end
	end

	-- 7. Protecao contra reentrancia / execucao concorrente em operacoes sensiveis
	local releaseLock: (() -> ())? = nil
	local shouldLock = if policy.PreventReentrancy ~= nil
		then policy.PreventReentrancy
		else (policy.Sensitivity ~= "Standard")
	if shouldLock then
		local lockKey = `{identity.SenderKey}:{operationName}`
		if self._activeLocks[lockKey] then
			return deny(
				self,
				"OPERATION_IN_PROGRESS",
				"Operacao anterior ainda em processamento. Aguarde a conclusao.",
				`lock ativo para {lockKey}`,
				operationName,
				identity,
				requestId,
				true
			)
		end
		self._activeLocks[lockKey] = true
		self._activeLocksCount += 1

		local released = false
		releaseLock = function()
			if released then
				return
			end
			released = true
			if self._activeLocks[lockKey] then
				self._activeLocks[lockKey] = nil
				self._activeLocksCount = math.max(0, self._activeLocksCount - 1)
			end
		end
	end

	self._allowedCount += 1

	local secCfg = self._config:GetSnapshot().Security
	if policy.Sensitivity ~= "Standard" and secCfg.AuditAllSensitiveOperations then
		auditInfo(self, `Operacao sensivel autorizada: {operationName}`, operationName, {
			Sensitivity = policy.Sensitivity,
			SenderKey = identity.SenderKey,
			UserId = identity.UserId,
		}, requestId)
	end

	return table.freeze({
		Allowed = true,
		Code = nil,
		PublicMessage = nil,
		InternalReason = nil,
		ReleaseLock = releaseLock,
	})
end

function GuardMethods.EvaluateEndpointRequest(
	self: InternalSecurityGuard,
	endpointName: string,
	sender: unknown,
	payload: { [string]: unknown }?,
	requestId: string?
): SecurityDecision
	local policy = self._endpointPolicies[endpointName]
	if policy == nil then
		if self._requireExplicitEndpointPolicy then
			self._totalEvaluations += 1
			local identity = self:ResolveIdentity(sender)
			return deny(
				self,
				"FORBIDDEN",
				"Endpoint sem politica de seguranca autorizada.",
				`default-deny: endpoint '{endpointName}' sem politica explicita registrada`,
				endpointName,
				identity,
				requestId,
				false
			)
		end

		policy = table.freeze({
			Sensitivity = "Standard" :: SensitivityLevel,
			PreventReentrancy = false,
		})
	end

	return evaluateWithPolicy(
		self,
		endpointName,
		sender,
		policy :: EndpointSecurityPolicy,
		payload,
		requestId
	)
end

function GuardMethods.GuardSensitiveOperation<T>(
	self: InternalSecurityGuard,
	operationName: string,
	sender: unknown,
	policy: EndpointSecurityPolicy,
	fn: (identity: SenderIdentity) -> T,
	payload: { [string]: unknown }?,
	traceId: string?
): SensitiveOperationResult<T>
	local validPolicy, policyErr = SecurityGuard.ValidatePolicy(policy)
	if not validPolicy then
		return table.freeze({
			Ok = false,
			Data = nil,
			Code = "FORBIDDEN" :: SecurityErrorCode,
			Message = policyErr or "Politica de operacao sensivel invalida.",
		})
	end

	local preDecision = self:CheckPreRequest(operationName, sender, traceId)
	if not preDecision.Allowed then
		return table.freeze({
			Ok = false,
			Data = nil,
			Code = preDecision.Code,
			Message = preDecision.PublicMessage,
		})
	end

	local decision = evaluateWithPolicy(self, operationName, sender, policy, payload, traceId)
	if not decision.Allowed then
		return table.freeze({
			Ok = false,
			Data = nil,
			Code = decision.Code,
			Message = decision.PublicMessage,
		})
	end

	local identity = self:ResolveIdentity(sender) :: SenderIdentity
	local ok, resultOrErr = pcall(fn, identity)

	if decision.ReleaseLock ~= nil then
		decision.ReleaseLock()
	end

	if not ok then
		if self._logger ~= nil then
			local logger = self._logger
			pcall(
				logger.Error,
				logger,
				"SecurityGuard",
				`Falha na operacao protegida '{operationName}'.`,
				{
					Code = "HANDLER_FAILED",
					Module = "SecurityGuard",
					Operation = operationName,
					Detail = tostring(resultOrErr),
					TraceId = traceId,
				},
				{
					SenderKey = identity.SenderKey,
					UserId = identity.UserId,
				},
				operationName,
				traceId
			)
		end
		return table.freeze({
			Ok = false,
			Data = nil,
			Code = "HANDLER_FAILED" :: SecurityErrorCode,
			Message = "Erro interno ao executar operacao protegida.",
		})
	end

	return table.freeze({
		Ok = true,
		Data = resultOrErr :: T,
		Code = nil,
		Message = nil,
	})
end

function GuardMethods.CreateDiagnosticsAuthorizer(
	self: InternalSecurityGuard
): (
	actor: unknown,
	operation: string
) -> (boolean, string?)
	return function(actor: unknown, operation: string): (boolean, string?)
		local identity = self:ResolveIdentity(actor)
		if identity == nil then
			return false, "Ator sem identidade autenticada."
		end
		if not self:HasPermission(actor, "Diagnostics.Read") then
			return false, `Permissao 'Diagnostics.Read' ausente para '{operation}'.`
		end
		return true, nil
	end
end

function GuardMethods.ClearSenderState(self: InternalSecurityGuard, sender: unknown)
	local identity = self:ResolveIdentity(sender)
	if identity == nil then
		return
	end
	local senderKey = identity.SenderKey
	self._globalRateBuckets[senderKey] = nil
	self._violationBuckets[senderKey] = nil
	self._cooldownUntil[senderKey] = nil

	local prefix = `{senderKey}:`
	local prefixLen = #prefix
	for lockKey in self._activeLocks do
		if string.sub(lockKey, 1, prefixLen) == prefix then
			self._activeLocks[lockKey] = nil
			self._activeLocksCount = math.max(0, self._activeLocksCount - 1)
		end
	end
end

function GuardMethods.ClearAllTransientState(self: InternalSecurityGuard)
	table.clear(self._globalRateBuckets)
	table.clear(self._violationBuckets)
	table.clear(self._cooldownUntil)
	table.clear(self._activeLocks)
	self._activeLocksCount = 0
end

function GuardMethods.GetAuditSummary(self: InternalSecurityGuard): SecurityAuditSummary
	return table.freeze({
		TotalEvaluations = self._totalEvaluations,
		AllowedCount = self._allowedCount,
		DeniedCount = self._deniedCount,
		ViolationsCount = self._violationsCount,
		ActiveLocksCount = self._activeLocksCount,
	})
end

function SecurityGuard.new(options: SecurityGuardOptions): SecurityGuardInstance
	if options == nil or options.Config == nil then
		error("[SecurityGuard] Option 'Config' (ServerConfig) e obrigatoria.")
	end

	local globalRateLimit: GlobalRateLimitPolicy? = nil
	if options.GlobalRateLimit ~= nil then
		local gl = options.GlobalRateLimit
		if
			not isPositiveInteger(gl.MaxRequests)
			or not isFiniteNumber(gl.WindowSeconds)
			or gl.WindowSeconds <= 0
		then
			error(
				"[SecurityGuard] GlobalRateLimit invalido: MaxRequests inteiro >= 1 e WindowSeconds > 0."
			)
		end
		globalRateLimit = table.freeze({
			MaxRequests = gl.MaxRequests,
			WindowSeconds = gl.WindowSeconds,
		})
	end

	local abuseCooldown: AbuseCooldownPolicy? = nil
	if options.AbuseCooldown ~= nil then
		local ac = options.AbuseCooldown
		if
			not isPositiveInteger(ac.ViolationThreshold)
			or not isFiniteNumber(ac.WindowSeconds)
			or ac.WindowSeconds <= 0
			or not isFiniteNumber(ac.CooldownSeconds)
			or ac.CooldownSeconds <= 0
		then
			error(
				"[SecurityGuard] AbuseCooldown invalido: ViolationThreshold inteiro >= 1, WindowSeconds > 0 e CooldownSeconds > 0."
			)
		end
		abuseCooldown = table.freeze({
			ViolationThreshold = ac.ViolationThreshold,
			WindowSeconds = ac.WindowSeconds,
			CooldownSeconds = ac.CooldownSeconds,
		})
	end

	local secSnapshot = options.Config:GetSnapshot().Security
	local fields: SecurityGuardFields = {
		_config = options.Config,
		_logger = options.Logger,
		_clock = options.Clock or os.clock,
		_roleResolver = options.RoleResolver,
		_globalRateLimit = globalRateLimit,
		_abuseCooldown = abuseCooldown,
		_requireExplicitEndpointPolicy = options.RequireExplicitEndpointPolicy == true,
		_adminSet = buildUserIdSet(secSnapshot.AdminUserIds),
		_moderatorSet = buildUserIdSet(secSnapshot.ModeratorUserIds),
		_developerSet = buildUserIdSet(secSnapshot.DeveloperUserIds),
		_endpointPolicies = {},
		_globalRateBuckets = {},
		_violationBuckets = {},
		_cooldownUntil = {},
		_activeLocks = {},
		_activeLocksCount = 0,
		_totalEvaluations = 0,
		_allowedCount = 0,
		_deniedCount = 0,
		_violationsCount = 0,
	}

	return setmetatable(fields, GuardMethods)
end

return table.freeze(SecurityGuard)
