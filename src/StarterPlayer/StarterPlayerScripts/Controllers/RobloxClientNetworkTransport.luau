--!strict

--[=[
	Adaptador Roblox de transporte de rede do lado do cliente para `NetworkClient` (ARC-003).

	Modulo proprietario: `StarterPlayer/StarterPlayerScripts/Controllers/RobloxClientNetworkTransport`.

	Responsabilidades:
	- Descobrir com seguranca a pasta `ReplicatedStorage/Remotes` (validando `IsA("Folder")`).
	- Resolver instancias `RemoteEvent` para endpoints registrados com tratamento explicito de
	  pasta ou remote ausente ou de tipo invalido.
	- Conectar envio (`RemoteEvent:FireServer`) e recepcao (`RemoteEvent.OnClientEvent`).
	- Gerenciar desconexao individual e coletiva (`DisconnectAll`) de listeners sem vazamentos.

	Testabilidade:
	- Em producao no Roblox Studio, `RobloxClientNetworkTransport.new()` utiliza automaticamente
	  `game:GetService("ReplicatedStorage")`.
	- Em testes unitarios (Lune), e possivel injetar um container falso via `options.RootContainer`
	  ou injetar diretamente um `ClientTransport` falso em `NetworkClient.new(...)`.
	- Nenhum timeout numerico padrao e inventado: se `WaitTimeoutSeconds` nao for informado,
	  a descoberta utiliza `FindFirstChild`; quando informado (> 0), utiliza `WaitForChild(name, timeout)`.
]=]

export type RemoteConnection = {
	Disconnect: (self: RemoteConnection) -> (),
}

export type RawConnection = {
	Connected: boolean?,
	Disconnect: (self: RawConnection) -> (),
}

export type SignalLike = {
	Connect: (self: SignalLike, callback: (rawMessage: unknown) -> ()) -> RawConnection,
}

export type InstanceLike = {
	Parent: InstanceLike?,
	IsA: (self: InstanceLike, className: string) -> boolean,
	FindFirstChild: (self: InstanceLike, name: string) -> InstanceLike?,
	WaitForChild: ((self: InstanceLike, name: string, timeout: number?) -> InstanceLike?)?,
}

export type RemoteEventLike = InstanceLike & {
	FireServer: (self: RemoteEventLike, envelope: unknown) -> (),
	OnClientEvent: SignalLike,
}

export type RequestEnvelope = {
	Payload: { [string]: unknown },
	RequestId: string?,
}

export type RobloxClientTransportOptions = {
	RootContainer: InstanceLike?,
	RemotesFolderName: string?,
	-- Opcional: quando informado (numero finito > 0), utiliza WaitForChild(nome, timeout).
	-- Quando omitido, utiliza FindFirstChild sem bloquear o cliente.
	WaitTimeoutSeconds: number?,
}

type TransportFields = {
	_rootContainer: InstanceLike,
	_remotesFolderName: string,
	_waitTimeoutSeconds: number?,
	_remotesFolder: InstanceLike?,
	_remotes: { [string]: RemoteEventLike },
	_connections: { RemoteConnection },
}

local TransportMethods = {}
TransportMethods.__index = TransportMethods

type InternalTransport = typeof(setmetatable({} :: TransportFields, TransportMethods))

export type RobloxClientNetworkTransportInstance = InternalTransport

local RobloxClientNetworkTransport = {}

local function isValidTimeout(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge and value > 0
end

local function findChild(
	parent: InstanceLike,
	childName: string,
	waitTimeoutSeconds: number?
): InstanceLike?
	if waitTimeoutSeconds ~= nil and parent.WaitForChild ~= nil then
		return parent:WaitForChild(childName, waitTimeoutSeconds)
	end
	return parent:FindFirstChild(childName)
end

local function resolveRemotesFolder(self: InternalTransport): InstanceLike
	if self._remotesFolder ~= nil and self._remotesFolder.Parent == self._rootContainer then
		return self._remotesFolder
	end

	self._remotesFolder = nil
	table.clear(self._remotes)

	local found = findChild(self._rootContainer, self._remotesFolderName, self._waitTimeoutSeconds)
	if found == nil then
		error(
			`[RobloxClientNetworkTransport] Pasta '{self._remotesFolderName}' nao encontrada em ReplicatedStorage.`
		)
	end

	if not found:IsA("Folder") then
		error(
			`[RobloxClientNetworkTransport] Instancia '{self._remotesFolderName}' em ReplicatedStorage nao e uma Folder.`
		)
	end

	self._remotesFolder = found
	return found
end

local function resolveRemoteEvent(self: InternalTransport, endpointName: string): RemoteEventLike
	if type(endpointName) ~= "string" or string.match(endpointName, "%S") == nil then
		error("[RobloxClientNetworkTransport] Nome de endpoint invalido para resolucao de remote.")
	end

	local folder = resolveRemotesFolder(self)
	local cached = self._remotes[endpointName]
	if cached ~= nil and cached.Parent == folder then
		return cached
	end

	self._remotes[endpointName] = nil
	local found = findChild(folder, endpointName, self._waitTimeoutSeconds)
	if found == nil then
		error(
			`[RobloxClientNetworkTransport] RemoteEvent '{endpointName}' ausente em ReplicatedStorage/{self._remotesFolderName}.`
		)
	end

	if not found:IsA("RemoteEvent") then
		error(
			`[RobloxClientNetworkTransport] Instancia '{endpointName}' em ReplicatedStorage/{self._remotesFolderName} nao e um RemoteEvent.`
		)
	end

	local remoteEvent = found :: RemoteEventLike
	self._remotes[endpointName] = remoteEvent
	return remoteEvent
end

function TransportMethods.SendToServer(
	self: InternalTransport,
	endpointName: string,
	envelope: RequestEnvelope
)
	local remoteEvent = resolveRemoteEvent(self, endpointName)
	remoteEvent:FireServer(envelope)
end

function TransportMethods.ConnectIncoming(
	self: InternalTransport,
	endpointName: string,
	callback: (rawMessage: unknown) -> ()
): RemoteConnection
	local remoteEvent = resolveRemoteEvent(self, endpointName)
	local rawConnection = remoteEvent.OnClientEvent:Connect(function(rawMessage: unknown)
		callback(rawMessage)
	end)

	local disconnected = false
	local wrapper: RemoteConnection
	wrapper = {
		Disconnect = function()
			if disconnected then
				return
			end
			disconnected = true
			if rawConnection.Connected ~= false then
				rawConnection:Disconnect()
			end
			for index, activeConnection in self._connections do
				if activeConnection == wrapper then
					table.remove(self._connections, index)
					break
				end
			end
		end,
	}

	table.insert(self._connections, wrapper)
	return wrapper
end

function TransportMethods.DisconnectAll(self: InternalTransport)
	local snapshot = table.clone(self._connections)
	table.clear(self._connections)
	for _, connection in snapshot do
		pcall(connection.Disconnect, connection)
	end
	table.clear(self._remotes)
	self._remotesFolder = nil
end

function RobloxClientNetworkTransport.new(
	options: RobloxClientTransportOptions?
): RobloxClientNetworkTransportInstance
	local rootContainer: InstanceLike? = nil
	local remotesFolderName = "Remotes"
	local waitTimeoutSeconds: number? = nil

	if options ~= nil then
		if options.RootContainer ~= nil then
			rootContainer = options.RootContainer
		end
		if options.RemotesFolderName ~= nil then
			if
				type(options.RemotesFolderName) ~= "string"
				or string.match(options.RemotesFolderName, "%S") == nil
			then
				error(
					"[RobloxClientNetworkTransport] RemotesFolderName deve ser uma string nao vazia."
				)
			end
			remotesFolderName = options.RemotesFolderName
		end
		if options.WaitTimeoutSeconds ~= nil then
			if not isValidTimeout(options.WaitTimeoutSeconds) then
				error(
					"[RobloxClientNetworkTransport] WaitTimeoutSeconds deve ser um numero finito > 0."
				)
			end
			waitTimeoutSeconds = options.WaitTimeoutSeconds
		end
	end

	if rootContainer == nil then
		rootContainer = (game:GetService("ReplicatedStorage") :: unknown) :: InstanceLike
	end

	local fields: TransportFields = {
		_rootContainer = rootContainer :: InstanceLike,
		_remotesFolderName = remotesFolderName,
		_waitTimeoutSeconds = waitTimeoutSeconds,
		_remotesFolder = nil,
		_remotes = {},
		_connections = {},
	}
	return setmetatable(fields, TransportMethods)
end

return table.freeze(RobloxClientNetworkTransport)
