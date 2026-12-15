--!strict

--[=[
	Camada de servidor para comunicacao cliente-servidor (ARC-003 — Networking).

	Modulo proprietario: `ServerScriptService/Core/NetworkServer`.

	Responsabilidades:
	- Registro explicito de endpoints `RemoteEvent` com contrato e configuracao obrigatoria
	  de frequencia e esquema de payload (sem limites numericos padrao inventados).
	- Controle generico de frequencia (rate limiting em janela deslizante) por endpoint e remetente.
	- Validacao de envelope e formato de dados recebidos antes de acionar o handler do endpoint.
	- Producao e despacho de respostas/erros padronizados sem expor stack traces internos.
	- Integracao ao ciclo de vida do `GameCore` (`Init` -> `Start` -> `Stop`) via `CreateService()`.

	Divisao de responsabilidades com tarefas futuras:
	- ARC-003 (este modulo): contratos, registro explicito de remotes, validacao de formato,
	  respostas padronizadas e mecanismo generico configuravel de frequencia por endpoint.
	- ARC-006: logging estruturado (interface minima `ErrorReporter` reservada).
	- ARC-007: politicas especificas de seguranca, autorizacao/permissoes, protecao de operacoes
	  sensiveis e validacoes especificas de gameplay.
]=]

export type EndpointKind = "RemoteEvent"
export type EndpointDirection = "ClientToServer" | "ServerToClient" | "Bidirectional"

export type RateLimitConfig = {
	MaxRequests: number,
	WindowSeconds: number,
}

export type PayloadFieldType = "string" | "number" | "boolean" | "table"

export type TableKeyType = "string" | "number"

export type PayloadFieldRule = {
	Type: PayloadFieldType,
	Required: boolean,
	MaxLength: number?,
	Min: number?,
	Max: number?,
	IntegerOnly: boolean?,
	MaxKeys: number?,
	MaxDepth: number?,
	Fields: { [string]: PayloadFieldRule }?,
	MaxFieldNameLength: number?,
	KeyType: TableKeyType?,
	MaxKeyLength: number?,
	KeyIntegerOnly: boolean?,
	KeyMin: number?,
	KeyMax: number?,
	ValueRule: PayloadFieldRule?,
}

export type PayloadSchema = {
	Fields: { [string]: PayloadFieldRule },
	MaxFields: number,
	MaxFieldNameLength: number,
	MaxRequestIdLength: number,
}

export type EndpointContract = {
	Name: string,
	Kind: EndpointKind,
	Direction: EndpointDirection,
	RateLimit: RateLimitConfig?,
	RequestSchema: PayloadSchema?,
}

export type NetworkErrorCode =
	"INVALID_ENDPOINT"
	| "DUPLICATE_ENDPOINT"
	| "UNKNOWN_ENDPOINT"
	| "INVALID_STATE"
	| "INVALID_DIRECTION"
	| "INVALID_RATE_LIMIT"
	| "INVALID_SCHEMA"
	| "INVALID_SENDER"
	| "INVALID_PAYLOAD"
	| "RATE_LIMITED"
	| "HANDLER_FAILED"
	| "INVALID_RESPONSE"

export type NetworkError = {
	Code: NetworkErrorCode,
	Endpoint: string?,
	Message: string,
	Detail: string?,
}

export type RequestEnvelope = {
	Payload: { [string]: unknown },
	RequestId: string?,
}

export type NetworkResponse = {
	Ok: boolean,
	RequestId: string?,
	Data: unknown?,
	Error: NetworkError?,
}

export type ContractsApi = {
	CreateError: (
		code: NetworkErrorCode,
		message: string,
		endpoint: string?,
		detail: string?
	) -> NetworkError,
	FormatError: (networkError: NetworkError) -> string,
	Ok: (data: unknown?, requestId: string?) -> NetworkResponse,
	Fail: (
		code: NetworkErrorCode,
		message: string,
		endpoint: string?,
		detail: string?,
		requestId: string?
	) -> NetworkResponse,
	IsValidResponse: (value: unknown, maxRequestIdLength: number?) -> boolean,
	ValidateEndpointContract: (contract: unknown) -> (boolean, NetworkError?),
	ValidateRequestId: (
		requestId: unknown,
		maxRequestIdLength: number,
		endpointName: string?
	) -> (boolean, NetworkError?),
	ValidateRequestEnvelope: (
		rawEnvelope: unknown,
		maxRequestIdLength: number,
		endpointName: string?
	) -> (boolean, RequestEnvelope?, NetworkError?),
	ValidatePayload: (
		payload: unknown,
		schema: PayloadSchema,
		endpointName: string?
	) -> (boolean, NetworkError?),
}

export type RemoteConnection = {
	Disconnect: (self: RemoteConnection) -> (),
}

export type ServerTransport = {
	EnsureRoot: ((self: ServerTransport) -> ())?,
	EnsureEndpoint: (self: ServerTransport, contract: EndpointContract) -> (),
	ConnectIncoming: (
		self: ServerTransport,
		endpointName: string,
		callback: (sender: unknown, rawEnvelope: unknown) -> ()
	) -> RemoteConnection,
	SendToClient: (
		self: ServerTransport,
		endpointName: string,
		target: unknown,
		message: NetworkResponse
	) -> (),
	Broadcast: (self: ServerTransport, endpointName: string, message: NetworkResponse) -> (),
	ConnectSenderRemoved: ((
		self: ServerTransport,
		callback: (sender: unknown) -> ()
	) -> RemoteConnection)?,
}

export type EndpointHandler = (
	sender: unknown,
	payload: { [string]: unknown },
	requestId: string?
) -> NetworkResponse

export type NetworkServerState = "Idle" | "Initialized" | "Running" | "Stopped"

export type ErrorReporter = (networkError: NetworkError) -> ()

export type NetworkServerOptions = {
	Transport: ServerTransport?,
	Clock: (() -> number)?,
	GetSenderKey: ((sender: unknown) -> string?)?,
	ErrorReporter: ErrorReporter?,
}

export type LifecycleServiceDefinition = {
	Name: string,
	Init: (context: unknown) -> (),
	Start: (context: unknown) -> (),
	Stop: (context: unknown) -> (),
}

type RegisteredEndpoint = {
	Contract: EndpointContract,
	Handler: EndpointHandler?,
}

type UnknownTable = { [unknown]: unknown }

type NetworkServerFields = {
	_contracts: ContractsApi,
	_transport: ServerTransport?,
	_clock: () -> number,
	_getSenderKey: (sender: unknown) -> string?,
	_errorReporter: ErrorReporter,
	_state: NetworkServerState,
	_endpoints: { [string]: RegisteredEndpoint },
	_endpointOrder: { string },
	_rateBuckets: { [string]: { [string]: { number } } },
	_connections: { RemoteConnection },
}

local ServerMethods = {}
ServerMethods.__index = ServerMethods

type InternalNetworkServer = typeof(setmetatable({} :: NetworkServerFields, ServerMethods))

export type NetworkServerInstance = InternalNetworkServer

local NetworkServer = {}

local function deepCloneFreeze(
	value: unknown,
	visited: { [UnknownTable]: UnknownTable },
	created: { UnknownTable }
): unknown
	if type(value) ~= "table" then
		return value
	end
	local src = value :: UnknownTable
	local existing = visited[src]
	if existing ~= nil then
		return existing
	end
	local copy: UnknownTable = {}
	visited[src] = copy
	table.insert(created, copy)
	for k, v in src do
		copy[deepCloneFreeze(k, visited, created)] = deepCloneFreeze(v, visited, created)
	end
	return copy
end

local function cloneFrozenContract(contract: EndpointContract): EndpointContract
	local visited: { [UnknownTable]: UnknownTable } = {}
	local created: { UnknownTable } = {}
	local cloned = deepCloneFreeze(contract, visited, created) :: EndpointContract
	for _, tbl in created do
		table.freeze(tbl)
	end
	return cloned
end

local function defaultGetSenderKey(sender: unknown): string?
	local senderType = type(sender)
	if senderType == "string" then
		local str = sender :: string
		if string.match(str, "%S") ~= nil then
			return str
		end
		return nil
	elseif senderType == "number" then
		local num = sender :: number
		if num == num and num ~= math.huge and num ~= -math.huge then
			return tostring(num)
		end
		return nil
	elseif senderType == "table" or senderType == "userdata" then
		local ok, userId = pcall(function()
			return (sender :: { UserId: unknown }).UserId
		end)
		if ok and type(userId) == "number" then
			return tostring(userId)
		end
		return nil
	end
	return nil
end

local function checkAndConsumeRateLimit(
	self: InternalNetworkServer,
	endpointName: string,
	senderKey: string,
	rateLimit: RateLimitConfig
): boolean
	local now = self._clock()
	local endpointBuckets = self._rateBuckets[endpointName]
	if endpointBuckets == nil then
		endpointBuckets = {}
		self._rateBuckets[endpointName] = endpointBuckets
	end

	local timestamps = endpointBuckets[senderKey]
	if timestamps == nil then
		timestamps = {}
		endpointBuckets[senderKey] = timestamps
	end

	local windowStart = now - rateLimit.WindowSeconds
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

	if #timestamps >= rateLimit.MaxRequests then
		return false
	end

	table.insert(timestamps, now)
	return true
end

local function failWithReport(
	self: InternalNetworkServer,
	code: NetworkErrorCode,
	message: string,
	endpoint: string?,
	detail: string?,
	requestId: string?
): NetworkResponse
	local response = self._contracts.Fail(code, message, endpoint, detail, requestId)
	if response.Error ~= nil then
		self._errorReporter(response.Error)
	end
	return response
end

function ServerMethods.RegisterEndpoint(
	self: InternalNetworkServer,
	contract: EndpointContract,
	handler: EndpointHandler?
): NetworkResponse
	if self._state ~= "Idle" then
		local endpointName = if type(contract) == "table"
				and type(contract.Name) == "string"
			then contract.Name
			else nil
		return failWithReport(
			self,
			"INVALID_STATE",
			`Nao e permitido registrar endpoints no estado '{self._state}'.`,
			endpointName,
			"Registro permitido apenas no estado 'Idle'.",
			nil
		)
	end

	local valid, contractErr = self._contracts.ValidateEndpointContract(contract)
	if not valid or contractErr ~= nil then
		local err = contractErr :: NetworkError
		self._errorReporter(err)
		return table.freeze({
			Ok = false,
			RequestId = nil,
			Data = nil,
			Error = err,
		})
	end

	if self._endpoints[contract.Name] ~= nil then
		return failWithReport(
			self,
			"DUPLICATE_ENDPOINT",
			`Endpoint '{contract.Name}' ja esta registrado no NetworkServer.`,
			contract.Name,
			nil,
			nil
		)
	end

	local acceptsClientInput = contract.Direction == "ClientToServer"
		or contract.Direction == "Bidirectional"

	if acceptsClientInput then
		if type(handler) ~= "function" then
			return failWithReport(
				self,
				"INVALID_ENDPOINT",
				`Endpoint '{contract.Name}' ({contract.Direction}) exige handler explicito.`,
				contract.Name,
				nil,
				nil
			)
		end
	elseif handler ~= nil then
		return failWithReport(
			self,
			"INVALID_ENDPOINT",
			`Endpoint '{contract.Name}' (ServerToClient) nao deve registrar handler de entrada.`,
			contract.Name,
			nil,
			nil
		)
	end

	self._endpoints[contract.Name] = {
		Contract = cloneFrozenContract(contract),
		Handler = handler,
	}
	table.insert(self._endpointOrder, contract.Name)

	return self._contracts.Ok(nil, nil)
end

function ServerMethods.Init(self: InternalNetworkServer): NetworkResponse
	if self._state ~= "Idle" then
		return failWithReport(
			self,
			"INVALID_STATE",
			`Nao e permitido executar Init no estado '{self._state}'.`,
			nil,
			"Init permitido apenas no estado 'Idle'.",
			nil
		)
	end

	if self._transport ~= nil then
		if self._transport.EnsureRoot ~= nil then
			local rootOk, rootErr = pcall(self._transport.EnsureRoot, self._transport)
			if not rootOk then
				return failWithReport(
					self,
					"INVALID_STATE",
					"Falha ao preparar container raiz de remotes no transporte.",
					nil,
					tostring(rootErr),
					nil
				)
			end
		end

		for _, endpointName in self._endpointOrder do
			local entry = self._endpoints[endpointName]
			local ok, err = pcall(self._transport.EnsureEndpoint, self._transport, entry.Contract)
			if not ok then
				return failWithReport(
					self,
					"INVALID_ENDPOINT",
					`Falha ao criar/vincular remote para endpoint '{endpointName}'.`,
					endpointName,
					tostring(err),
					nil
				)
			end
		end
	end

	self._state = "Initialized"
	return self._contracts.Ok(nil, nil)
end

function ServerMethods.Start(self: InternalNetworkServer): NetworkResponse
	if self._state ~= "Initialized" then
		return failWithReport(
			self,
			"INVALID_STATE",
			`Nao e permitido executar Start no estado '{self._state}'.`,
			nil,
			"Start permitido apenas no estado 'Initialized'.",
			nil
		)
	end

	if self._transport ~= nil then
		local transport = self._transport

		for _, endpointName in self._endpointOrder do
			local entry = self._endpoints[endpointName]
			local direction = entry.Contract.Direction
			if direction == "ClientToServer" or direction == "Bidirectional" then
				local ok, connectionOrErr = pcall(
					transport.ConnectIncoming,
					transport,
					endpointName,
					function(sender: unknown, rawEnvelope: unknown)
						local response = self:HandleIncoming(endpointName, sender, rawEnvelope)
						if direction == "Bidirectional" then
							local sendOk, sendErr = pcall(
								transport.SendToClient,
								transport,
								endpointName,
								sender,
								response
							)
							if not sendOk then
								self._errorReporter(
									self._contracts.CreateError(
										"HANDLER_FAILED",
										`Falha ao enviar resposta do endpoint '{endpointName}'.`,
										endpointName,
										tostring(sendErr)
									)
								)
							end
						end
					end
				)
				if not ok then
					return failWithReport(
						self,
						"INVALID_STATE",
						`Falha ao conectar receptor do endpoint '{endpointName}'.`,
						endpointName,
						tostring(connectionOrErr),
						nil
					)
				end
				table.insert(self._connections, connectionOrErr :: RemoteConnection)
			end
		end

		if transport.ConnectSenderRemoved ~= nil then
			local ok, connectionOrErr = pcall(
				transport.ConnectSenderRemoved,
				transport,
				function(sender: unknown)
					self:ClearSenderRateLimit(sender)
				end
			)
			if not ok then
				return failWithReport(
					self,
					"INVALID_STATE",
					"Falha ao conectar limpeza de rate limit na desconexao de remetentes.",
					nil,
					tostring(connectionOrErr),
					nil
				)
			end
			table.insert(self._connections, connectionOrErr :: RemoteConnection)
		end
	end

	self._state = "Running"
	return self._contracts.Ok(nil, nil)
end

function ServerMethods.Stop(self: InternalNetworkServer): NetworkResponse
	if self._state ~= "Running" and self._state ~= "Initialized" then
		return failWithReport(
			self,
			"INVALID_STATE",
			`Nao e permitido executar Stop no estado '{self._state}'.`,
			nil,
			"Stop permitido apenas nos estados 'Initialized' ou 'Running'.",
			nil
		)
	end

	for _, connection in self._connections do
		local ok, err = pcall(connection.Disconnect, connection)
		if not ok then
			self._errorReporter(
				self._contracts.CreateError(
					"INVALID_STATE",
					"Falha ao desconectar listener de rede durante Stop.",
					nil,
					tostring(err)
				)
			)
		end
	end
	table.clear(self._connections)
	table.clear(self._rateBuckets)

	self._state = "Stopped"
	return self._contracts.Ok(nil, nil)
end

function ServerMethods.HandleIncoming(
	self: InternalNetworkServer,
	endpointName: string,
	sender: unknown,
	rawEnvelope: unknown
): NetworkResponse
	if self._state ~= "Running" then
		return failWithReport(
			self,
			"INVALID_STATE",
			`NetworkServer nao esta em execucao (estado atual: '{self._state}').`,
			endpointName,
			nil,
			nil
		)
	end

	local entry = self._endpoints[endpointName]
	if entry == nil then
		return failWithReport(
			self,
			"UNKNOWN_ENDPOINT",
			`Endpoint '{endpointName}' nao esta registrado.`,
			endpointName,
			nil,
			nil
		)
	end

	local direction = entry.Contract.Direction
	if direction ~= "ClientToServer" and direction ~= "Bidirectional" then
		return failWithReport(
			self,
			"INVALID_DIRECTION",
			`Endpoint '{endpointName}' nao aceita mensagens vindas do cliente.`,
			endpointName,
			nil,
			nil
		)
	end

	local senderKey = self._getSenderKey(sender)
	if senderKey == nil then
		return failWithReport(
			self,
			"INVALID_SENDER",
			"Remetente invalido para solicitacao remota.",
			endpointName,
			nil,
			nil
		)
	end

	local schema = entry.Contract.RequestSchema :: PayloadSchema
	local maxRequestIdLength = schema.MaxRequestIdLength

	-- Extrai RequestId de forma segura apenas para correlacao de erro quando respeita o limite do contrato.
	local requestIdForError: string? = nil
	if type(rawEnvelope) == "table" then
		local candidateId = (rawEnvelope :: { [unknown]: unknown }).RequestId
		if self._contracts.ValidateRequestId(candidateId, maxRequestIdLength, endpointName) then
			requestIdForError = candidateId :: string?
		end
	end

	local rateLimit = entry.Contract.RateLimit :: RateLimitConfig
	if not checkAndConsumeRateLimit(self, endpointName, senderKey, rateLimit) then
		return failWithReport(
			self,
			"RATE_LIMITED",
			`Limite de frequencia excedido para endpoint '{endpointName}'.`,
			endpointName,
			`remetente={senderKey}, max={rateLimit.MaxRequests}, janela={rateLimit.WindowSeconds}s`,
			requestIdForError
		)
	end

	local envOk, envelope, envErr =
		self._contracts.ValidateRequestEnvelope(rawEnvelope, maxRequestIdLength, endpointName)
	if not envOk or envelope == nil then
		local err = envErr :: NetworkError
		self._errorReporter(err)
		return table.freeze({
			Ok = false,
			RequestId = requestIdForError,
			Data = nil,
			Error = err,
		})
	end

	local payloadOk, payloadErr =
		self._contracts.ValidatePayload(envelope.Payload, schema, endpointName)
	if not payloadOk then
		local err = payloadErr :: NetworkError
		self._errorReporter(err)
		return table.freeze({
			Ok = false,
			RequestId = envelope.RequestId,
			Data = nil,
			Error = err,
		})
	end

	local handler = entry.Handler :: EndpointHandler
	local ok, resultOrErr = pcall(handler, sender, envelope.Payload, envelope.RequestId)
	if not ok then
		-- Reporta detalhe completo no servidor sem vazar detalhes internos para o cliente.
		self._errorReporter(
			self._contracts.CreateError(
				"HANDLER_FAILED",
				`Excecao no handler do endpoint '{endpointName}'.`,
				endpointName,
				tostring(resultOrErr)
			)
		)
		return self._contracts.Fail(
			"HANDLER_FAILED",
			"Erro interno ao processar solicitacao.",
			endpointName,
			nil,
			envelope.RequestId
		)
	end

	if not self._contracts.IsValidResponse(resultOrErr) then
		self._errorReporter(
			self._contracts.CreateError(
				"INVALID_RESPONSE",
				`Handler do endpoint '{endpointName}' retornou resposta fora do contrato padronizado.`,
				endpointName,
				`tipo recebido: {type(resultOrErr)}`
			)
		)
		return self._contracts.Fail(
			"INVALID_RESPONSE",
			"Resposta interna fora do contrato padronizado.",
			endpointName,
			nil,
			envelope.RequestId
		)
	end

	local response = resultOrErr :: NetworkResponse
	if response.RequestId == nil and envelope.RequestId ~= nil then
		return table.freeze({
			Ok = response.Ok,
			RequestId = envelope.RequestId,
			Data = response.Data,
			Error = response.Error,
		})
	end
	return response
end

function ServerMethods.SendToClient(
	self: InternalNetworkServer,
	endpointName: string,
	target: unknown,
	data: unknown?,
	requestId: string?
): NetworkResponse
	if self._state ~= "Running" then
		return failWithReport(
			self,
			"INVALID_STATE",
			`Nao e permitido enviar mensagens no estado '{self._state}'.`,
			endpointName,
			nil,
			requestId
		)
	end

	local entry = self._endpoints[endpointName]
	if entry == nil then
		return failWithReport(
			self,
			"UNKNOWN_ENDPOINT",
			`Endpoint '{endpointName}' nao esta registrado.`,
			endpointName,
			nil,
			requestId
		)
	end

	local direction = entry.Contract.Direction
	if direction ~= "ServerToClient" and direction ~= "Bidirectional" then
		return failWithReport(
			self,
			"INVALID_DIRECTION",
			`Endpoint '{endpointName}' nao permite envio do servidor para cliente.`,
			endpointName,
			nil,
			requestId
		)
	end

	if self._getSenderKey(target) == nil then
		return failWithReport(
			self,
			"INVALID_SENDER",
			"Destinatario invalido para envio de mensagem remota.",
			endpointName,
			nil,
			requestId
		)
	end

	local response = self._contracts.Ok(data, requestId)
	if self._transport ~= nil then
		local ok, err =
			pcall(self._transport.SendToClient, self._transport, endpointName, target, response)
		if not ok then
			return failWithReport(
				self,
				"HANDLER_FAILED",
				`Falha ao enviar mensagem pelo endpoint '{endpointName}'.`,
				endpointName,
				tostring(err),
				requestId
			)
		end
	end

	return response
end

function ServerMethods.Broadcast(
	self: InternalNetworkServer,
	endpointName: string,
	data: unknown?,
	requestId: string?
): NetworkResponse
	if self._state ~= "Running" then
		return failWithReport(
			self,
			"INVALID_STATE",
			`Nao e permitido enviar broadcast no estado '{self._state}'.`,
			endpointName,
			nil,
			requestId
		)
	end

	local entry = self._endpoints[endpointName]
	if entry == nil then
		return failWithReport(
			self,
			"UNKNOWN_ENDPOINT",
			`Endpoint '{endpointName}' nao esta registrado.`,
			endpointName,
			nil,
			requestId
		)
	end

	local direction = entry.Contract.Direction
	if direction ~= "ServerToClient" and direction ~= "Bidirectional" then
		return failWithReport(
			self,
			"INVALID_DIRECTION",
			`Endpoint '{endpointName}' nao permite broadcast do servidor para clientes.`,
			endpointName,
			nil,
			requestId
		)
	end

	local response = self._contracts.Ok(data, requestId)
	if self._transport ~= nil then
		local ok, err = pcall(self._transport.Broadcast, self._transport, endpointName, response)
		if not ok then
			return failWithReport(
				self,
				"HANDLER_FAILED",
				`Falha ao enviar broadcast pelo endpoint '{endpointName}'.`,
				endpointName,
				tostring(err),
				requestId
			)
		end
	end

	return response
end

function ServerMethods.ClearSenderRateLimit(self: InternalNetworkServer, sender: unknown)
	local senderKey = self._getSenderKey(sender)
	if senderKey == nil then
		return
	end
	for _, endpointBuckets in self._rateBuckets do
		endpointBuckets[senderKey] = nil
	end
end

function ServerMethods.GetState(self: InternalNetworkServer): NetworkServerState
	return self._state
end

function ServerMethods.GetEndpoint(
	self: InternalNetworkServer,
	endpointName: string
): EndpointContract?
	local entry = self._endpoints[endpointName]
	if entry == nil then
		return nil
	end
	return entry.Contract
end

function ServerMethods.GetRegisteredEndpoints(self: InternalNetworkServer): { string }
	return table.clone(self._endpointOrder)
end

function ServerMethods.CreateService(self: InternalNetworkServer): LifecycleServiceDefinition
	return {
		Name = "NetworkServer",
		Init = function(_context: unknown)
			local result = self:Init()
			if not result.Ok then
				local message = if result.Error ~= nil
					then self._contracts.FormatError(result.Error)
					else "[NetworkServer] Falha ao inicializar."
				error(message)
			end
		end,
		Start = function(_context: unknown)
			local result = self:Start()
			if not result.Ok then
				local message = if result.Error ~= nil
					then self._contracts.FormatError(result.Error)
					else "[NetworkServer] Falha ao iniciar."
				error(message)
			end
		end,
		Stop = function(_context: unknown)
			local state = self:GetState()
			if state == "Running" or state == "Initialized" then
				local result = self:Stop()
				if not result.Ok then
					local message = if result.Error ~= nil
						then self._contracts.FormatError(result.Error)
						else "[NetworkServer] Falha ao encerrar."
					error(message)
				end
			end
		end,
	}
end

function NetworkServer.new(
	contracts: ContractsApi,
	options: NetworkServerOptions?
): NetworkServerInstance
	local transport: ServerTransport? = nil
	local clock: () -> number = os.clock
	local getSenderKey: (sender: unknown) -> string? = defaultGetSenderKey
	local errorReporter: ErrorReporter = function(networkError: NetworkError)
		warn(contracts.FormatError(networkError))
	end

	if options ~= nil then
		if options.Transport ~= nil then
			transport = options.Transport
		end
		if options.Clock ~= nil then
			clock = options.Clock
		end
		if options.GetSenderKey ~= nil then
			getSenderKey = options.GetSenderKey
		end
		if options.ErrorReporter ~= nil then
			errorReporter = options.ErrorReporter
		end
	end

	local fields: NetworkServerFields = {
		_contracts = contracts,
		_transport = transport,
		_clock = clock,
		_getSenderKey = getSenderKey,
		_errorReporter = errorReporter,
		_state = "Idle",
		_endpoints = {},
		_endpointOrder = {},
		_rateBuckets = {},
		_connections = {},
	}

	return setmetatable(fields, ServerMethods)
end

return table.freeze(NetworkServer)
