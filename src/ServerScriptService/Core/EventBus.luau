--!strict

--[=[
	Barramento de eventos interno sincrono e em memoria (ARC-004 — Sistema de eventos interno).

	Modulo proprietario: `ServerScriptService/Core/EventBus`.

	Responsabilidades:
	- Registrar explicitamente contratos de eventos antes da inicializacao (`Idle`), sem eventos
	  ficticios de gameplay.
	- Construir envelopes padronizados conforme TDD §17 (`Id`, `Type`, `Version`, `Origin`,
	  `Timestamp`, `Scope`, `Payload` validado e congelado profundamente).
	- Gerenciar inscricoes tipadas por contrato com cancelamento idempotente e limpeza integral
	  no `Stop` para prevenir vazamentos.
	- Entregar eventos de forma sincrona isolando falhas de assinantes individuais (uma excecao
	  em um assinante e reportada via `ErrorReporter` sem interromper os demais assinantes).
	- Expor um ponto opcional de observacao (`Observer`) para rastrear envelopes importantes,
	  sem implementar sistema de logging (ARC-006) nem armazenar historico em memoria.
	- Permitir testes deterministicos via `Clock` e `IdGenerator` injetaveis, sem estado global.
	- Integrar-se ao ciclo de vida do `GameCore` (`Init` -> `Start` -> `Stop`) via `CreateService()`.

	Limitacoes explicitas desta entrega:
	- Execucao exclusivamente sincrona e em memoria no servidor local.
	- Nao implementa persistencia, repeticao duravel nem deduplicacao de eventos globais.
	- Eventos criticos e globais NAO devem depender apenas deste barramento em memoria antes
	  da adocao de uma estrategia duravel nas fases correspondentes (TDD §17).
]=]

export type EventBusState = "Idle" | "Initialized" | "Running" | "Stopped"

export type EventScope = "Server" | "Session" | "Individual" | "Group" | "Regional" | "Global"

export type EventPayloadValidator = (payload: { [string]: unknown }) -> (boolean, string?)

export type EventContract = {
	Type: string,
	Version: number,
	Scope: EventScope,
	Important: boolean?,
	ValidatePayload: EventPayloadValidator,
}

export type EventEnvelope = {
	Id: string,
	Type: string,
	Version: number,
	Origin: string,
	Timestamp: number,
	Scope: EventScope,
	Payload: { [string]: unknown },
}

export type EventErrorCode =
	"INVALID_STATE"
	| "INVALID_CONTRACT"
	| "DUPLICATE_EVENT_TYPE"
	| "UNKNOWN_EVENT_TYPE"
	| "INVALID_ORIGIN"
	| "INVALID_PAYLOAD"
	| "INVALID_SUBSCRIBER"
	| "INVALID_METADATA"
	| "SUBSCRIBER_FAILED"
	| "OBSERVER_FAILED"

export type EventError = {
	Code: EventErrorCode,
	EventType: string?,
	EventId: string?,
	SubscriberId: string?,
	Message: string,
	Detail: string?,
}

export type EventResult = {
	Ok: boolean,
	Error: EventError?,
}

export type SubscribeResult = {
	Ok: boolean,
	Unsubscribe: (() -> ())?,
	Error: EventError?,
}

export type PublishResult = {
	-- true quando a publicacao e a entrega aos assinantes nao tiveram falhas (FailedCount == 0).
	-- Falha no Observer e reportada em ObserverOk=false e Errors sem tornar Ok=false.
	Ok: boolean,
	ObserverOk: boolean,
	Envelope: EventEnvelope?,
	DeliveredCount: number,
	FailedCount: number,
	Errors: { EventError },
}

export type EventSubscriber = (envelope: EventEnvelope) -> ()
export type EventObserver = (envelope: EventEnvelope, contract: EventContract) -> ()
export type ErrorReporter = (eventError: EventError) -> ()

export type EventBusOptions = {
	Clock: (() -> number)?,
	IdGenerator: (() -> string)?,
	ErrorReporter: ErrorReporter?,
	-- Ponto opcional de observacao para rastrear envelopes importantes (nao armazena historico).
	Observer: EventObserver?,
	-- Quando true, o Observer recebe todos os eventos; padrao false (apenas Important == true).
	ObserveAll: boolean?,
}

export type LifecycleServiceDefinition = {
	Name: string,
	Init: (context: unknown) -> (),
	Start: (context: unknown) -> (),
	Stop: (context: unknown) -> (),
}

type SubscriberEntry = {
	Id: string,
	Callback: EventSubscriber,
	Active: boolean,
}

type UnknownTable = { [unknown]: unknown }

type EventBusFields = {
	_state: EventBusState,
	_clock: () -> number,
	_idGenerator: () -> string,
	_errorReporter: ErrorReporter,
	_observer: EventObserver?,
	_observeAll: boolean,
	_contracts: { [string]: EventContract },
	_contractOrder: { string },
	_subscribers: { [string]: { SubscriberEntry } },
	_nextSubscriberSeq: number,
}

local VALID_SCOPES: { [string]: boolean } = {
	Server = true,
	Session = true,
	Individual = true,
	Group = true,
	Regional = true,
	Global = true,
}

local BusMethods = {}
BusMethods.__index = BusMethods

type InternalEventBus = typeof(setmetatable({} :: EventBusFields, BusMethods))

export type EventBusInstance = InternalEventBus

local EventBus = {}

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

local function isValidEventType(value: unknown): boolean
	if type(value) ~= "string" or #value == 0 then
		return false
	end
	return string.match(value, "^[%w_%-%.]+$") ~= nil
end

local function deepCloneValue(
	value: unknown,
	visited: { [UnknownTable]: UnknownTable },
	created: { UnknownTable }
): unknown
	if type(value) ~= "table" then
		return value
	end
	local sourceTable = value :: UnknownTable
	local existing = visited[sourceTable]
	if existing ~= nil then
		return existing
	end

	local copy: UnknownTable = {}
	visited[sourceTable] = copy
	table.insert(created, copy)

	for key, entryValue in sourceTable do
		local clonedKey = deepCloneValue(key, visited, created)
		local clonedValue = deepCloneValue(entryValue, visited, created)
		copy[clonedKey] = clonedValue
	end

	return copy
end

local function cloneFrozenPayload(payload: { [string]: unknown }): { [string]: unknown }
	local visited: { [UnknownTable]: UnknownTable } = {}
	local created: { UnknownTable } = {}
	local rootCopy = deepCloneValue(payload, visited, created) :: { [string]: unknown }
	for _, createdTable in created do
		table.freeze(createdTable)
	end
	return rootCopy
end

local function createError(
	code: EventErrorCode,
	message: string,
	eventType: string?,
	eventId: string?,
	subscriberId: string?,
	detail: string?
): EventError
	return table.freeze({
		Code = code,
		EventType = eventType,
		EventId = eventId,
		SubscriberId = subscriberId,
		Message = message,
		Detail = detail,
	})
end

function EventBus.FormatError(eventError: EventError): string
	local typeSegment = if eventError.EventType ~= nil then `[{eventError.EventType}]` else "[Bus]"
	local idSegment = if eventError.EventId ~= nil then `[{eventError.EventId}]` else ""
	local subSegment = if eventError.SubscriberId ~= nil then `[{eventError.SubscriberId}]` else ""
	local base =
		`[EventBus]{typeSegment}{idSegment}{subSegment}[{eventError.Code}] {eventError.Message}`
	if eventError.Detail ~= nil and eventError.Detail ~= "" then
		return `{base} | Detalhe: {eventError.Detail}`
	end
	return base
end

local function defaultErrorReporter(eventError: EventError)
	warn(EventBus.FormatError(eventError))
end

local function safeReportError(self: InternalEventBus, eventError: EventError)
	local ok, reporterErr = pcall(self._errorReporter, eventError)
	if not ok then
		-- Protege contra excecoes do proprio ErrorReporter para nunca interromper a publicacao
		-- ou a entrega aos demais assinantes, mantendo diagnostico via fallback defensivo.
		pcall(
			warn,
			`[EventBus][ErrorReporter] Falha ao reportar erro ({eventError.Code}): {tostring(
				reporterErr
			)}`
		)
	end
end

local function reportResultError(
	self: InternalEventBus,
	code: EventErrorCode,
	message: string,
	eventType: string?,
	eventId: string?,
	subscriberId: string?,
	detail: string?
): EventResult
	local eventError = createError(code, message, eventType, eventId, subscriberId, detail)
	safeReportError(self, eventError)
	return table.freeze({
		Ok = false,
		Error = eventError,
	})
end

local function reportPreDeliveryPublishError(
	self: InternalEventBus,
	code: EventErrorCode,
	message: string,
	eventType: string?,
	detail: string?
): PublishResult
	local err = createError(code, message, eventType, nil, nil, detail)
	safeReportError(self, err)
	return table.freeze({
		Ok = false,
		ObserverOk = true,
		Envelope = nil,
		DeliveredCount = 0,
		FailedCount = 0,
		Errors = table.freeze({ err }),
	})
end

function EventBus.ValidateContract(contract: unknown): (boolean, EventError?)
	if type(contract) ~= "table" then
		return false,
			createError(
				"INVALID_CONTRACT",
				"Contrato de evento deve ser uma tabela.",
				nil,
				nil,
				nil,
				`tipo recebido: {type(contract)}`
			)
	end

	local candidate = contract :: UnknownTable
	if not isValidEventType(candidate.Type) then
		return false,
			createError(
				"INVALID_CONTRACT",
				"Campo 'Type' do contrato deve ser um identificador nao vazio [A-Za-z0-9_.-].",
				nil,
				nil,
				nil,
				`valor recebido: {tostring(candidate.Type)}`
			)
	end

	local eventType = candidate.Type :: string
	if not isPositiveInteger(candidate.Version) then
		return false,
			createError(
				"INVALID_CONTRACT",
				`Campo 'Version' do evento '{eventType}' deve ser um inteiro >= 1.`,
				eventType,
				nil,
				nil,
				`valor recebido: {tostring(candidate.Version)}`
			)
	end

	if type(candidate.Scope) ~= "string" or not VALID_SCOPES[candidate.Scope] then
		return false,
			createError(
				"INVALID_CONTRACT",
				`Campo 'Scope' do evento '{eventType}' invalido.`,
				eventType,
				nil,
				nil,
				`valor recebido: {tostring(candidate.Scope)}`
			)
	end

	if candidate.Important ~= nil and type(candidate.Important) ~= "boolean" then
		return false,
			createError(
				"INVALID_CONTRACT",
				`Campo opcional 'Important' do evento '{eventType}' deve ser booleano ou nil.`,
				eventType,
				nil,
				nil,
				`tipo recebido: {type(candidate.Important)}`
			)
	end

	if type(candidate.ValidatePayload) ~= "function" then
		return false,
			createError(
				"INVALID_CONTRACT",
				`Evento '{eventType}' exige funcao 'ValidatePayload' explicita no contrato.`,
				eventType,
				nil,
				nil,
				`tipo recebido: {type(candidate.ValidatePayload)}`
			)
	end

	return true, nil
end

function BusMethods.RegisterEvent(self: InternalEventBus, contract: EventContract): EventResult
	if self._state ~= "Idle" then
		local eventType = if type(contract) == "table" and type(contract.Type) == "string"
			then contract.Type
			else nil
		return reportResultError(
			self,
			"INVALID_STATE",
			`Nao e permitido registrar contratos de eventos no estado '{self._state}'.`,
			eventType,
			nil,
			nil,
			"Registro permitido apenas no estado 'Idle'."
		)
	end

	local ok, contractErr = EventBus.ValidateContract(contract)
	if not ok or contractErr ~= nil then
		local err = contractErr :: EventError
		safeReportError(self, err)
		return table.freeze({
			Ok = false,
			Error = err,
		})
	end

	if self._contracts[contract.Type] ~= nil then
		return reportResultError(
			self,
			"DUPLICATE_EVENT_TYPE",
			`Contrato para o evento '{contract.Type}' ja esta registrado no EventBus.`,
			contract.Type,
			nil,
			nil,
			nil
		)
	end

	local frozenContract: EventContract = table.freeze({
		Type = contract.Type,
		Version = contract.Version,
		Scope = contract.Scope,
		Important = contract.Important == true,
		ValidatePayload = contract.ValidatePayload,
	})

	self._contracts[contract.Type] = frozenContract
	table.insert(self._contractOrder, contract.Type)

	return table.freeze({
		Ok = true,
		Error = nil,
	})
end

function BusMethods.Init(self: InternalEventBus): EventResult
	if self._state ~= "Idle" then
		return reportResultError(
			self,
			"INVALID_STATE",
			`Nao e permitido executar Init no estado '{self._state}'.`,
			nil,
			nil,
			nil,
			"Init permitido apenas no estado 'Idle'."
		)
	end

	self._state = "Initialized"
	return table.freeze({
		Ok = true,
		Error = nil,
	})
end

function BusMethods.Start(self: InternalEventBus): EventResult
	if self._state ~= "Initialized" then
		return reportResultError(
			self,
			"INVALID_STATE",
			`Nao e permitido executar Start no estado '{self._state}'.`,
			nil,
			nil,
			nil,
			"Start permitido apenas no estado 'Initialized'."
		)
	end

	self._state = "Running"
	return table.freeze({
		Ok = true,
		Error = nil,
	})
end

function BusMethods.Stop(self: InternalEventBus): EventResult
	if self._state ~= "Running" and self._state ~= "Initialized" then
		return reportResultError(
			self,
			"INVALID_STATE",
			`Nao e permitido executar Stop no estado '{self._state}'.`,
			nil,
			nil,
			nil,
			"Stop permitido apenas nos estados 'Initialized' ou 'Running'."
		)
	end

	for _, entries in self._subscribers do
		for _, entry in entries do
			entry.Active = false
		end
	end
	table.clear(self._subscribers)

	self._state = "Stopped"
	return table.freeze({
		Ok = true,
		Error = nil,
	})
end

function BusMethods.Subscribe(
	self: InternalEventBus,
	eventType: string,
	subscriber: EventSubscriber,
	subscriberName: string?
): SubscribeResult
	if self._state ~= "Initialized" and self._state ~= "Running" then
		local err = createError(
			"INVALID_STATE",
			`Nao e permitido inscrever assinantes no estado '{self._state}'.`,
			if type(eventType) == "string" then eventType else nil,
			nil,
			nil,
			"Inscricoes sao permitidas nos estados 'Initialized' e 'Running'."
		)
		safeReportError(self, err)
		return table.freeze({
			Ok = false,
			Unsubscribe = nil,
			Error = err,
		})
	end

	if type(eventType) ~= "string" or self._contracts[eventType] == nil then
		local err = createError(
			"UNKNOWN_EVENT_TYPE",
			`Tipo de evento nao registrado: '{tostring(eventType)}'.`,
			if type(eventType) == "string" then eventType else nil,
			nil,
			nil,
			nil
		)
		safeReportError(self, err)
		return table.freeze({
			Ok = false,
			Unsubscribe = nil,
			Error = err,
		})
	end

	if type(subscriber) ~= "function" then
		local err = createError(
			"INVALID_SUBSCRIBER",
			`Assinante invalido para evento '{eventType}': esperado funcao.`,
			eventType,
			nil,
			nil,
			`tipo recebido: {type(subscriber)}`
		)
		safeReportError(self, err)
		return table.freeze({
			Ok = false,
			Unsubscribe = nil,
			Error = err,
		})
	end

	self._nextSubscriberSeq += 1
	local subId = if isNonEmptyString(subscriberName)
		then `{subscriberName :: string}#{self._nextSubscriberSeq}`
		else `sub#{self._nextSubscriberSeq}`

	local entries = self._subscribers[eventType]
	if entries == nil then
		entries = {}
		self._subscribers[eventType] = entries
	end

	local entry: SubscriberEntry = {
		Id = subId,
		Callback = subscriber,
		Active = true,
	}
	table.insert(entries, entry)

	local function unsubscribe()
		if not entry.Active then
			return
		end
		entry.Active = false
		local currentEntries = self._subscribers[eventType]
		if currentEntries == nil then
			return
		end
		for index, candidate in currentEntries do
			if candidate == entry then
				table.remove(currentEntries, index)
				break
			end
		end
		if #currentEntries == 0 then
			self._subscribers[eventType] = nil
		end
	end

	return table.freeze({
		Ok = true,
		Unsubscribe = unsubscribe,
		Error = nil,
	})
end

function BusMethods.Publish(
	self: InternalEventBus,
	eventType: string,
	origin: string,
	payload: { [string]: unknown }
): PublishResult
	if self._state ~= "Running" then
		return reportPreDeliveryPublishError(
			self,
			"INVALID_STATE",
			`Nao e permitido publicar eventos no estado '{self._state}'.`,
			if type(eventType) == "string" then eventType else nil,
			"Publicacao permitida apenas no estado 'Running'."
		)
	end

	local contract = if type(eventType) == "string" then self._contracts[eventType] else nil
	if contract == nil then
		return reportPreDeliveryPublishError(
			self,
			"UNKNOWN_EVENT_TYPE",
			`Nao e possivel publicar evento nao registrado: '{tostring(eventType)}'.`,
			if type(eventType) == "string" then eventType else nil,
			nil
		)
	end

	if not isNonEmptyString(origin) then
		return reportPreDeliveryPublishError(
			self,
			"INVALID_ORIGIN",
			`Origem invalida ao publicar evento '{contract.Type}': esperada string nao vazia.`,
			contract.Type,
			`valor recebido: {tostring(origin)}`
		)
	end

	if type(payload) ~= "table" then
		return reportPreDeliveryPublishError(
			self,
			"INVALID_PAYLOAD",
			`Payload do evento '{contract.Type}' deve ser uma tabela.`,
			contract.Type,
			`tipo recebido: {type(payload)}`
		)
	end

	local validateCallOk, isPayloadValid, validationReason =
		pcall(contract.ValidatePayload, payload)
	if not validateCallOk then
		return reportPreDeliveryPublishError(
			self,
			"INVALID_PAYLOAD",
			`Excecao ao validar payload do evento '{contract.Type}'.`,
			contract.Type,
			tostring(isPayloadValid)
		)
	end

	if isPayloadValid ~= true then
		return reportPreDeliveryPublishError(
			self,
			"INVALID_PAYLOAD",
			`Payload rejeitado pelo contrato do evento '{contract.Type}'.`,
			contract.Type,
			if type(validationReason) == "string" then validationReason else nil
		)
	end

	local clockOk, timestampOrErr = pcall(self._clock)
	if not clockOk or not isFiniteNumber(timestampOrErr) then
		return reportPreDeliveryPublishError(
			self,
			"INVALID_METADATA",
			`Relogio retornou timestamp invalido ao publicar '{contract.Type}'.`,
			contract.Type,
			tostring(timestampOrErr)
		)
	end

	local idOk, eventIdOrErr = pcall(self._idGenerator)
	if not idOk or not isNonEmptyString(eventIdOrErr) then
		return reportPreDeliveryPublishError(
			self,
			"INVALID_METADATA",
			`Gerador de IDs retornou identificador invalido ao publicar '{contract.Type}'.`,
			contract.Type,
			tostring(eventIdOrErr)
		)
	end

	local eventId = eventIdOrErr :: string
	local envelope: EventEnvelope = table.freeze({
		Id = eventId,
		Type = contract.Type,
		Version = contract.Version,
		Origin = origin,
		Timestamp = timestampOrErr :: number,
		Scope = contract.Scope,
		Payload = cloneFrozenPayload(payload),
	})

	local errors: { EventError } = {}
	local observerOk = true

	if self._observer ~= nil and (self._observeAll or contract.Important == true) then
		local obsOk, obsErr = pcall(self._observer, envelope, contract)
		if not obsOk then
			observerOk = false
			local observerError = createError(
				"OBSERVER_FAILED",
				`Falha no observador ao rastrear evento '{contract.Type}'.`,
				contract.Type,
				eventId,
				nil,
				tostring(obsErr)
			)
			safeReportError(self, observerError)
			table.insert(errors, observerError)
		end
	end

	local deliveredCount = 0
	local failedCount = 0
	local currentEntries = self._subscribers[contract.Type]
	if currentEntries ~= nil then
		local snapshot = table.clone(currentEntries)
		for _, entry in snapshot do
			if entry.Active then
				local ok, err = pcall(entry.Callback, envelope)
				if ok then
					deliveredCount += 1
				else
					failedCount += 1
					local subError = createError(
						"SUBSCRIBER_FAILED",
						`Falha em assinante do evento '{contract.Type}'.`,
						contract.Type,
						eventId,
						entry.Id,
						tostring(err)
					)
					safeReportError(self, subError)
					table.insert(errors, subError)
				end
			end
		end
	end

	return table.freeze({
		Ok = failedCount == 0,
		ObserverOk = observerOk,
		Envelope = envelope,
		DeliveredCount = deliveredCount,
		FailedCount = failedCount,
		Errors = table.freeze(errors),
	})
end

function BusMethods.GetState(self: InternalEventBus): EventBusState
	return self._state
end

function BusMethods.GetContract(self: InternalEventBus, eventType: string): EventContract?
	return self._contracts[eventType]
end

function BusMethods.GetRegisteredEventTypes(self: InternalEventBus): { string }
	return table.clone(self._contractOrder)
end

function BusMethods.GetSubscriberCount(self: InternalEventBus, eventType: string?): number
	if eventType ~= nil then
		local entries = self._subscribers[eventType]
		return if entries ~= nil then #entries else 0
	end

	local total = 0
	for _, entries in self._subscribers do
		total += #entries
	end
	return total
end

function BusMethods.CreateService(self: InternalEventBus): LifecycleServiceDefinition
	return {
		Name = "EventBus",
		Init = function(_context: unknown)
			local result = self:Init()
			if not result.Ok then
				local message = if result.Error ~= nil
					then EventBus.FormatError(result.Error)
					else "[EventBus] Falha ao inicializar."
				error(message)
			end
		end,
		Start = function(_context: unknown)
			local result = self:Start()
			if not result.Ok then
				local message = if result.Error ~= nil
					then EventBus.FormatError(result.Error)
					else "[EventBus] Falha ao iniciar."
				error(message)
			end
		end,
		Stop = function(_context: unknown)
			local state = self:GetState()
			if state == "Running" or state == "Initialized" then
				local result = self:Stop()
				if not result.Ok then
					local message = if result.Error ~= nil
						then EventBus.FormatError(result.Error)
						else "[EventBus] Falha ao encerrar."
					error(message)
				end
			end
		end,
	}
end

function EventBus.new(options: EventBusOptions?): EventBusInstance
	local nextEventSeq = 0
	local clock: () -> number = os.time
	local idGenerator: () -> string = function(): string
		nextEventSeq += 1
		return `evt-{nextEventSeq}`
	end
	local errorReporter: ErrorReporter = defaultErrorReporter
	local observer: EventObserver? = nil
	local observeAll = false

	if options ~= nil then
		if options.Clock ~= nil then
			clock = options.Clock
		end
		if options.IdGenerator ~= nil then
			idGenerator = options.IdGenerator
		end
		if options.ErrorReporter ~= nil then
			errorReporter = options.ErrorReporter
		end
		if options.Observer ~= nil then
			observer = options.Observer
		end
		if options.ObserveAll == true then
			observeAll = true
		end
	end

	local fields: EventBusFields = {
		_state = "Idle",
		_clock = clock,
		_idGenerator = idGenerator,
		_errorReporter = errorReporter,
		_observer = observer,
		_observeAll = observeAll,
		_contracts = {},
		_contractOrder = {},
		_subscribers = {},
		_nextSubscriberSeq = 0,
	}

	return setmetatable(fields, BusMethods)
end

return table.freeze(EventBus)
