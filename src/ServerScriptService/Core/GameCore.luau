--!strict

--[=[
	Nucleo minimo de registro e ciclo de vida de servicos do servidor (ARC-002 — Game Core).

	Modulo proprietario: `ServerScriptService/Core/GameCore`.

	Responsabilidades:
	- Registrar servicos do servidor sem estado global implicito (`_G`/`shared`).
	- Inicializar (`Init`) e iniciar (`Start`) servicos em ordem explicita.
	- Encerrar (`Stop`) servicos inicializados em ordem reversa, coletando falhas sem silenciar erros.
	- Reportar erros estruturados com contexto (`CoreError`).

	Dependencias de tarefas futuras (interfaces minimas reservadas; nao implementadas aqui):
	- ARC-003 (Comunicacao cliente-servidor): contratos compartilhados, registro explicito de remotes,
	  validacao de formato de payload, respostas padronizadas e mecanismo generico configuravel de
	  frequencia (rate limiting) por endpoint implementados em `Core/NetworkServer` e `Shared/Contracts/NetworkContracts`.
	- ARC-004 (Sistema de eventos interno): barramento interno sincrono em memoria implementado em
	  `Core/EventBus`, integrado ao ciclo de vida do GameCore via `CreateService()`.
	- ARC-005 (Configuracao central): campo opcional `Config` reservado em `CoreOptions` e `ServiceContext` (sem loaders de ambiente nem feature flags).
	- ARC-006 (Logging e diagnostico): callback opcional `ErrorReporter` reservado em `CoreOptions` (padrao utiliza `warn` com `FormatError`).
	- ARC-007 (Seguranca inicial): politicas de seguranca especificas, autorizacao/permissoes, protecao de
	  operacoes sensiveis e validacoes especificas de gameplay pertencem a ARC-007.
]=]

export type CoreState =
	"Idle"
	| "Initializing"
	| "Initialized"
	| "Starting"
	| "Running"
	| "Stopping"
	| "Stopped"
	| "Failed"

export type ServiceStatus = "Registered" | "Initialized" | "Started" | "Stopped" | "Failed"

export type LifecyclePhase = "Core" | "Register" | "Init" | "Start" | "Stop"

export type CoreErrorCode =
	"INVALID_SERVICE"
	| "DUPLICATE_SERVICE"
	| "INVALID_STATE"
	| "INVALID_ORDER"
	| "DUPLICATE_ORDER_ENTRY"
	| "UNKNOWN_SERVICE_IN_ORDER"
	| "MISSING_ORDER_ENTRY"
	| "SERVICE_INIT_FAILED"
	| "SERVICE_START_FAILED"
	| "SERVICE_STOP_FAILED"

export type CoreError = {
	Code: CoreErrorCode,
	Phase: LifecyclePhase,
	ServiceName: string?,
	Message: string,
	Detail: string?,
}

-- Interface minima para reporte de erros (sera integrada ao logging estruturado na ARC-006).
export type ErrorReporter = (coreError: CoreError) -> ()

-- Contrato minimo de contexto entregue aos servicos durante o ciclo de vida.
export type ServiceContext = {
	GetService: (serviceName: string) -> ServiceDefinition?,
	ReportError: ErrorReporter,
	-- Configuracao central somente leitura (ARC-005).
	Config: { [string]: unknown }?,
	-- Logger estruturado opcional injetado na composicao (ARC-006).
	Logger: unknown?,
}

export type ServiceDefinition = {
	Name: string,
	Init: ((context: ServiceContext) -> ())?,
	Start: ((context: ServiceContext) -> ())?,
	Stop: ((context: ServiceContext) -> ())?,
}

export type CoreOptions = {
	ErrorReporter: ErrorReporter?,
	-- Configuracao central congelada (ARC-005).
	Config: { [string]: unknown }?,
	-- Logger estruturado opcional (ARC-006).
	Logger: unknown?,
}

export type CoreResult = {
	Ok: boolean,
	Error: CoreError?,
}

export type StopResult = {
	Ok: boolean,
	Errors: { CoreError },
}

type CoreFields = {
	_state: CoreState,
	_services: { [string]: ServiceDefinition },
	_statuses: { [string]: ServiceStatus },
	_initialized: { [string]: boolean },
	_registeredOrder: { string },
	_executionOrder: { string },
	_errorReporter: ErrorReporter,
	_config: { [string]: unknown }?,
	_context: ServiceContext,
}

local CoreMethods = {}
CoreMethods.__index = CoreMethods

type InternalGameCore = typeof(setmetatable({} :: CoreFields, CoreMethods))

export type GameCoreInstance = InternalGameCore

local GameCore = {}

type UnknownTable = { [unknown]: unknown }

local function cloneStringList(source: { string }): { string }
	return table.clone(source)
end

local function deepCloneValue(
	value: unknown,
	visited: { [UnknownTable]: UnknownTable },
	createdTables: { UnknownTable }
): unknown
	if type(value) ~= "table" then
		return value
	end

	local sourceTable = value :: UnknownTable
	local existingCopy = visited[sourceTable]
	if existingCopy ~= nil then
		return existingCopy
	end

	local copy: UnknownTable = {}
	visited[sourceTable] = copy
	table.insert(createdTables, copy)

	for key, entryValue in sourceTable do
		local clonedKey = deepCloneValue(key, visited, createdTables)
		local clonedValue = deepCloneValue(entryValue, visited, createdTables)
		copy[clonedKey] = clonedValue
	end

	return copy
end

local function cloneFrozenConfig(source: { [string]: unknown }?): { [string]: unknown }?
	if source == nil then
		return nil
	end

	local visited: { [UnknownTable]: UnknownTable } = {}
	local createdTables: { UnknownTable } = {}
	local rootCopy = deepCloneValue(source, visited, createdTables) :: { [string]: unknown }

	for _, createdTable in createdTables do
		table.freeze(createdTable)
	end

	return rootCopy
end

local function isNonEmptyString(value: unknown): boolean
	if type(value) ~= "string" then
		return false
	end
	return string.match(value, "%S") ~= nil
end

local function createError(
	code: CoreErrorCode,
	phase: LifecyclePhase,
	serviceName: string?,
	message: string,
	detail: string?
): CoreError
	return table.freeze({
		Code = code,
		Phase = phase,
		ServiceName = serviceName,
		Message = message,
		Detail = detail,
	})
end

function GameCore.FormatError(coreError: CoreError): string
	local serviceSegment = if coreError.ServiceName ~= nil
		then `[{coreError.ServiceName}]`
		else "[Core]"
	local base =
		`[GameCore][{coreError.Phase}]{serviceSegment}[{coreError.Code}] {coreError.Message}`
	if coreError.Detail ~= nil and coreError.Detail ~= "" then
		return `{base} | Detalhe: {coreError.Detail}`
	end
	return base
end

local function defaultErrorReporter(coreError: CoreError)
	warn(GameCore.FormatError(coreError))
end

local function safeReportError(self: InternalGameCore, coreError: CoreError)
	local ok, reporterErr = pcall(self._errorReporter, coreError)
	if not ok then
		pcall(
			warn,
			`[GameCore][ErrorReporter] Falha ao reportar erro ({coreError.Code}): {tostring(
				reporterErr
			)}`
		)
	end
end

local function reportAndFail(
	self: InternalGameCore,
	code: CoreErrorCode,
	phase: LifecyclePhase,
	serviceName: string?,
	message: string,
	detail: string?
): CoreResult
	local coreError = createError(code, phase, serviceName, message, detail)
	safeReportError(self, coreError)
	return {
		Ok = false,
		Error = coreError,
	}
end

local function validateExplicitOrder(
	self: InternalGameCore,
	explicitOrder: { string }
): ({ string }?, CoreError?)
	if type(explicitOrder) ~= "table" then
		return nil,
			createError(
				"INVALID_ORDER",
				"Init",
				nil,
				"Ordem explicita de inicializacao deve ser uma lista de nomes de servicos.",
				`tipo recebido: {type(explicitOrder)}`
			)
	end

	local seen: { [string]: boolean } = {}
	local resolved: { string } = table.create(#explicitOrder)

	for index, serviceName in explicitOrder do
		if not isNonEmptyString(serviceName) then
			return nil,
				createError(
					"INVALID_ORDER",
					"Init",
					nil,
					`Entrada invalida na ordem explicita no indice {index}.`,
					`valor recebido: {tostring(serviceName)}`
				)
		end

		if seen[serviceName] then
			return nil,
				createError(
					"DUPLICATE_ORDER_ENTRY",
					"Init",
					serviceName,
					`Servico '{serviceName}' aparece duplicado na ordem explicita de inicializacao.`,
					nil
				)
		end

		if self._services[serviceName] == nil then
			return nil,
				createError(
					"UNKNOWN_SERVICE_IN_ORDER",
					"Init",
					serviceName,
					`Servico '{serviceName}' listado na ordem explicita nao esta registrado.`,
					nil
				)
		end

		seen[serviceName] = true
		table.insert(resolved, serviceName)
	end

	for _, registeredName in self._registeredOrder do
		if not seen[registeredName] then
			return nil,
				createError(
					"MISSING_ORDER_ENTRY",
					"Init",
					registeredName,
					`Servico registrado '{registeredName}' foi omitido da ordem explicita de inicializacao.`,
					nil
				)
		end
	end

	return resolved, nil
end

-- Metodos da instancia de GameCore (definidos sobre CoreMethods).

function CoreMethods.Register(self: InternalGameCore, service: ServiceDefinition): CoreResult
	if self._state ~= "Idle" then
		return reportAndFail(
			self,
			"INVALID_STATE",
			"Register",
			if type(service) == "table" and type(service.Name) == "string"
				then service.Name
				else nil,
			`Nao e permitido registrar servicos no estado '{self._state}'.`,
			"Registro permitido apenas no estado 'Idle'."
		)
	end

	if type(service) ~= "table" or not isNonEmptyString(service.Name) then
		return reportAndFail(
			self,
			"INVALID_SERVICE",
			"Register",
			nil,
			"Definicao de servico invalida: esperado tabela com campo 'Name' nao vazio.",
			nil
		)
	end

	for _, hookName in { "Init", "Start", "Stop" } do
		local hookValue = (service :: { [string]: unknown })[hookName]
		if hookValue ~= nil and type(hookValue) ~= "function" then
			return reportAndFail(
				self,
				"INVALID_SERVICE",
				"Register",
				service.Name,
				`Hook '{hookName}' do servico '{service.Name}' deve ser uma funcao ou nil.`,
				`tipo recebido: {type(hookValue)}`
			)
		end
	end

	if self._services[service.Name] ~= nil then
		return reportAndFail(
			self,
			"DUPLICATE_SERVICE",
			"Register",
			service.Name,
			`Servico '{service.Name}' ja esta registrado no GameCore.`,
			nil
		)
	end

	self._services[service.Name] = service
	self._statuses[service.Name] = "Registered"
	table.insert(self._registeredOrder, service.Name)

	return {
		Ok = true,
		Error = nil,
	}
end

function CoreMethods.Init(self: InternalGameCore, explicitOrder: { string }?): CoreResult
	if self._state ~= "Idle" then
		return reportAndFail(
			self,
			"INVALID_STATE",
			"Init",
			nil,
			`Nao e permitido executar Init no estado '{self._state}'.`,
			"Init permitido apenas no estado 'Idle'."
		)
	end

	local executionOrder: { string }
	if explicitOrder ~= nil then
		local validatedOrder, orderError = validateExplicitOrder(self, explicitOrder)
		if orderError ~= nil or validatedOrder == nil then
			local err = orderError :: CoreError
			safeReportError(self, err)
			return {
				Ok = false,
				Error = err,
			}
		end
		executionOrder = validatedOrder
	else
		executionOrder = cloneStringList(self._registeredOrder)
	end

	self._executionOrder = executionOrder
	self._state = "Initializing"

	for _, serviceName in self._executionOrder do
		local service = self._services[serviceName]
		if service.Init ~= nil then
			local ok, err = pcall(service.Init, self._context)
			if not ok then
				self._statuses[serviceName] = "Failed"
				self._state = "Failed"
				return reportAndFail(
					self,
					"SERVICE_INIT_FAILED",
					"Init",
					serviceName,
					`Falha ao inicializar servico '{serviceName}'.`,
					tostring(err)
				)
			end
		end

		self._initialized[serviceName] = true
		self._statuses[serviceName] = "Initialized"
	end

	self._state = "Initialized"
	return {
		Ok = true,
		Error = nil,
	}
end

function CoreMethods.Start(self: InternalGameCore): CoreResult
	if self._state ~= "Initialized" then
		return reportAndFail(
			self,
			"INVALID_STATE",
			"Start",
			nil,
			`Nao e permitido executar Start no estado '{self._state}'.`,
			"Start permitido apenas no estado 'Initialized'."
		)
	end

	self._state = "Starting"

	for _, serviceName in self._executionOrder do
		local service = self._services[serviceName]
		if service.Start ~= nil then
			local ok, err = pcall(service.Start, self._context)
			if not ok then
				self._statuses[serviceName] = "Failed"
				self._state = "Failed"
				return reportAndFail(
					self,
					"SERVICE_START_FAILED",
					"Start",
					serviceName,
					`Falha ao iniciar servico '{serviceName}'.`,
					tostring(err)
				)
			end
		end

		self._statuses[serviceName] = "Started"
	end

	self._state = "Running"
	return {
		Ok = true,
		Error = nil,
	}
end

function CoreMethods.Stop(self: InternalGameCore): StopResult
	if self._state ~= "Running" and self._state ~= "Initialized" and self._state ~= "Failed" then
		local coreError = createError(
			"INVALID_STATE",
			"Stop",
			nil,
			`Nao e permitido executar Stop no estado '{self._state}'.`,
			"Stop permitido apenas nos estados 'Initialized', 'Running' ou 'Failed'."
		)
		safeReportError(self, coreError)
		return {
			Ok = false,
			Errors = { coreError },
		}
	end

	self._state = "Stopping"
	local errors: { CoreError } = {}

	for index = #self._executionOrder, 1, -1 do
		local serviceName = self._executionOrder[index]
		if self._initialized[serviceName] then
			local service = self._services[serviceName]
			if service.Stop ~= nil then
				local ok, err = pcall(service.Stop, self._context)
				if not ok then
					self._statuses[serviceName] = "Failed"
					local coreError = createError(
						"SERVICE_STOP_FAILED",
						"Stop",
						serviceName,
						`Falha ao encerrar servico '{serviceName}'.`,
						tostring(err)
					)
					safeReportError(self, coreError)
					table.insert(errors, coreError)
				else
					self._statuses[serviceName] = "Stopped"
				end
			else
				self._statuses[serviceName] = "Stopped"
			end
			self._initialized[serviceName] = false
		end
	end

	if #errors > 0 then
		self._state = "Failed"
		return {
			Ok = false,
			Errors = errors,
		}
	end

	self._state = "Stopped"
	return {
		Ok = true,
		Errors = {},
	}
end

function CoreMethods.GetState(self: InternalGameCore): CoreState
	return self._state
end

function CoreMethods.GetService(self: InternalGameCore, serviceName: string): ServiceDefinition?
	return self._services[serviceName]
end

function CoreMethods.GetServiceStatus(self: InternalGameCore, serviceName: string): ServiceStatus?
	return self._statuses[serviceName]
end

function CoreMethods.GetRegisteredOrder(self: InternalGameCore): { string }
	return cloneStringList(self._registeredOrder)
end

function CoreMethods.GetExecutionOrder(self: InternalGameCore): { string }
	return cloneStringList(self._executionOrder)
end

function GameCore.new(options: CoreOptions?): GameCoreInstance
	local errorReporter: ErrorReporter = defaultErrorReporter
	local frozenConfig: { [string]: unknown }? = nil
	local logger: unknown? = nil

	if options ~= nil then
		if options.ErrorReporter ~= nil then
			errorReporter = options.ErrorReporter
		end
		if options.Config ~= nil then
			frozenConfig = cloneFrozenConfig(options.Config)
		end
		if options.Logger ~= nil then
			logger = options.Logger
		end
	end

	local services: { [string]: ServiceDefinition } = {}

	local context: ServiceContext = table.freeze({
		GetService = function(serviceName: string): ServiceDefinition?
			return services[serviceName]
		end,
		ReportError = errorReporter,
		Config = frozenConfig,
		Logger = logger,
	})

	local fields: CoreFields = {
		_state = "Idle",
		_services = services,
		_statuses = {},
		_initialized = {},
		_registeredOrder = {},
		_executionOrder = {},
		_errorReporter = errorReporter,
		_config = frozenConfig,
		_context = context,
	}

	return setmetatable(fields, CoreMethods)
end

return table.freeze(GameCore)
