--!strict

--[=[
	Controlador minimo de comunicacao no cliente (ARC-003 — Networking).

	Modulo proprietario: `StarterPlayer/StarterPlayerScripts/Controllers/NetworkClient`.

	Responsabilidades:
	- Enviar envelopes padronizados (`RequestEnvelope`) para endpoints `RemoteEvent` registrados.
	- Receber e validar o formato de respostas/mensagens padronizadas (`NetworkResponse`) do servidor.
	- Gerenciar cancelamento de inscricoes (`DisconnectAll`) para evitar vazamentos.

	Fronteira de seguranca:
	- A validacao de payload no cliente serve exclusivamente para feedback antecipado local.
	- Toda autoridade, validacao definitiva e controle de frequencia ocorrem no servidor.
]=]

export type EndpointKind = "RemoteEvent"
export type EndpointDirection = "ClientToServer" | "ServerToClient" | "Bidirectional"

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
	RateLimit: { MaxRequests: number, WindowSeconds: number }?,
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
	| "UNAUTHORIZED"
	| "FORBIDDEN"
	| "OPERATION_IN_PROGRESS"
	| "INVALID_GAME_STATE"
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
	ValidatePayload: (
		payload: unknown,
		schema: PayloadSchema,
		endpointName: string?
	) -> (boolean, NetworkError?),
}

export type RemoteConnection = {
	Disconnect: (self: RemoteConnection) -> (),
}

export type ClientTransport = {
	SendToServer: (self: ClientTransport, endpointName: string, envelope: RequestEnvelope) -> (),
	ConnectIncoming: (
		self: ClientTransport,
		endpointName: string,
		callback: (rawMessage: unknown) -> ()
	) -> RemoteConnection,
}

export type MessageListener = (response: NetworkResponse) -> ()
export type ErrorReporter = (networkError: NetworkError) -> ()

export type NetworkClientOptions = {
	ErrorReporter: ErrorReporter?,
}

type NetworkClientFields = {
	_contracts: ContractsApi,
	_transport: ClientTransport,
	_errorReporter: ErrorReporter,
	_endpoints: { [string]: EndpointContract },
	_connections: { RemoteConnection },
}

local ClientMethods = {}
ClientMethods.__index = ClientMethods

type InternalNetworkClient = typeof(setmetatable({} :: NetworkClientFields, ClientMethods))

export type NetworkClientInstance = InternalNetworkClient

local NetworkClient = {}

function ClientMethods.RegisterEndpoint(
	self: InternalNetworkClient,
	contract: EndpointContract
): NetworkResponse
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
		local err = self._contracts.CreateError(
			"DUPLICATE_ENDPOINT",
			`Endpoint '{contract.Name}' ja esta registrado no NetworkClient.`,
			contract.Name,
			nil
		)
		self._errorReporter(err)
		return table.freeze({
			Ok = false,
			RequestId = nil,
			Data = nil,
			Error = err,
		})
	end

	self._endpoints[contract.Name] = contract
	return self._contracts.Ok(nil, nil)
end

function ClientMethods.Send(
	self: InternalNetworkClient,
	endpointName: string,
	payload: { [string]: unknown },
	requestId: string?
): NetworkResponse
	local contract = self._endpoints[endpointName]
	if contract == nil then
		local response = self._contracts.Fail(
			"UNKNOWN_ENDPOINT",
			`Endpoint '{endpointName}' nao esta registrado no NetworkClient.`,
			endpointName,
			nil,
			requestId
		)
		if response.Error ~= nil then
			self._errorReporter(response.Error)
		end
		return response
	end

	if contract.Direction ~= "ClientToServer" and contract.Direction ~= "Bidirectional" then
		local response = self._contracts.Fail(
			"INVALID_DIRECTION",
			`Endpoint '{endpointName}' nao aceita envio do cliente para o servidor.`,
			endpointName,
			nil,
			requestId
		)
		if response.Error ~= nil then
			self._errorReporter(response.Error)
		end
		return response
	end

	if contract.RequestSchema ~= nil then
		local idOk, idErr = self._contracts.ValidateRequestId(
			requestId,
			contract.RequestSchema.MaxRequestIdLength,
			endpointName
		)
		if not idOk and idErr ~= nil then
			self._errorReporter(idErr)
			return table.freeze({
				Ok = false,
				RequestId = nil,
				Data = nil,
				Error = idErr,
			})
		end

		local payloadOk, payloadErr =
			self._contracts.ValidatePayload(payload, contract.RequestSchema, endpointName)
		if not payloadOk and payloadErr ~= nil then
			self._errorReporter(payloadErr)
			return table.freeze({
				Ok = false,
				RequestId = requestId,
				Data = nil,
				Error = payloadErr,
			})
		end
	end

	local envelope: RequestEnvelope = {
		Payload = payload,
		RequestId = requestId,
	}

	local ok, err = pcall(self._transport.SendToServer, self._transport, endpointName, envelope)
	if not ok then
		local response = self._contracts.Fail(
			"HANDLER_FAILED",
			`Falha ao enviar solicitacao para endpoint '{endpointName}'.`,
			endpointName,
			tostring(err),
			requestId
		)
		if response.Error ~= nil then
			self._errorReporter(response.Error)
		end
		return response
	end

	return self._contracts.Ok(nil, requestId)
end

function ClientMethods.OnMessage(
	self: InternalNetworkClient,
	endpointName: string,
	listener: MessageListener
): (NetworkResponse, (() -> ())?)
	local contract = self._endpoints[endpointName]
	if contract == nil then
		local response = self._contracts.Fail(
			"UNKNOWN_ENDPOINT",
			`Endpoint '{endpointName}' nao esta registrado no NetworkClient.`,
			endpointName,
			nil,
			nil
		)
		if response.Error ~= nil then
			self._errorReporter(response.Error)
		end
		return response, nil
	end

	if contract.Direction ~= "ServerToClient" and contract.Direction ~= "Bidirectional" then
		local response = self._contracts.Fail(
			"INVALID_DIRECTION",
			`Endpoint '{endpointName}' nao recebe mensagens do servidor.`,
			endpointName,
			nil,
			nil
		)
		if response.Error ~= nil then
			self._errorReporter(response.Error)
		end
		return response, nil
	end

	local ok, connectionOrErr = pcall(
		self._transport.ConnectIncoming,
		self._transport,
		endpointName,
		function(rawMessage: unknown)
			if not self._contracts.IsValidResponse(rawMessage) then
				self._errorReporter(
					self._contracts.CreateError(
						"INVALID_RESPONSE",
						`Mensagem recebida em '{endpointName}' fora do contrato NetworkResponse.`,
						endpointName,
						`tipo recebido: {type(rawMessage)}`
					)
				)
				return
			end
			listener(rawMessage :: NetworkResponse)
		end
	)

	if not ok then
		local response = self._contracts.Fail(
			"INVALID_STATE",
			`Falha ao inscrever listener no endpoint '{endpointName}'.`,
			endpointName,
			tostring(connectionOrErr),
			nil
		)
		if response.Error ~= nil then
			self._errorReporter(response.Error)
		end
		return response, nil
	end

	local connection = connectionOrErr :: RemoteConnection
	table.insert(self._connections, connection)

	local disconnected = false
	local function disconnect()
		if disconnected then
			return
		end
		disconnected = true
		pcall(connection.Disconnect, connection)
		for idx, activeConnection in self._connections do
			if activeConnection == connection then
				table.remove(self._connections, idx)
				break
			end
		end
	end

	return self._contracts.Ok(nil, nil), disconnect
end

function ClientMethods.DisconnectAll(self: InternalNetworkClient)
	for _, connection in self._connections do
		pcall(connection.Disconnect, connection)
	end
	table.clear(self._connections)
end

function NetworkClient.new(
	contracts: ContractsApi,
	transport: ClientTransport,
	options: NetworkClientOptions?
): NetworkClientInstance
	local errorReporter: ErrorReporter = function(networkError: NetworkError)
		warn(contracts.FormatError(networkError))
	end
	if options ~= nil and options.ErrorReporter ~= nil then
		errorReporter = options.ErrorReporter
	end

	local fields: NetworkClientFields = {
		_contracts = contracts,
		_transport = transport,
		_errorReporter = errorReporter,
		_endpoints = {},
		_connections = {},
	}
	return setmetatable(fields, ClientMethods)
end

return table.freeze(NetworkClient)
