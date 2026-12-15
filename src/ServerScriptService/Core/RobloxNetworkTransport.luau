--!strict

--[=[
	Adaptador Roblox de transporte de rede para `NetworkServer` (ARC-003).

	Modulo proprietario: `ServerScriptService/Core/RobloxNetworkTransport`.

	Responsabilidades:
	- Gerenciar a pasta `ReplicatedStorage/Remotes` em runtime no servidor.
	- Criar ou vincular instancias `RemoteEvent` exclusivamente para endpoints registrados.
	- Encaminhar `OnServerEvent`, `FireClient`, `FireAllClients` e `Players.PlayerRemoving`.

	Observacao de testes:
	- Este modulo depende diretamente do runtime Roblox (`Instance.new`, `ReplicatedStorage`,
	  `Players`, `RemoteEvent`) e deve ser validado em sessao no Roblox Studio.
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type RemoteConnection = {
	Disconnect: (self: RemoteConnection) -> (),
}

export type EndpointDescriptor = {
	Name: string,
	Kind: "RemoteEvent",
}

type TransportFields = {
	_replicatedStorage: Instance,
	_players: Players,
	_remotesFolderName: string,
	_remotesFolder: Folder?,
	_remotes: { [string]: RemoteEvent },
}

local TransportMethods = {}
TransportMethods.__index = TransportMethods

type InternalTransport = typeof(setmetatable({} :: TransportFields, TransportMethods))

export type RobloxNetworkTransportInstance = InternalTransport

local RobloxNetworkTransport = {}

local function wrapConnection(connection: RBXScriptConnection): RemoteConnection
	return {
		Disconnect = function()
			if connection.Connected then
				connection:Disconnect()
			end
		end,
	}
end

function TransportMethods.EnsureRoot(self: InternalTransport): Folder
	if self._remotesFolder ~= nil and self._remotesFolder.Parent == self._replicatedStorage then
		return self._remotesFolder
	end

	local existing = self._replicatedStorage:FindFirstChild(self._remotesFolderName)
	if existing ~= nil then
		if not existing:IsA("Folder") then
			error(
				`[RobloxNetworkTransport] Instancia '{self._remotesFolderName}' em ReplicatedStorage nao e uma Folder.`
			)
		end
		self._remotesFolder = existing
		return existing
	end

	local folder = Instance.new("Folder")
	folder.Name = self._remotesFolderName
	folder.Parent = self._replicatedStorage
	self._remotesFolder = folder
	return folder
end

function TransportMethods.EnsureEndpoint(self: InternalTransport, contract: EndpointDescriptor)
	local folder = self:EnsureRoot()
	local existing = folder:FindFirstChild(contract.Name)
	if existing ~= nil then
		if not existing:IsA("RemoteEvent") then
			error(
				`[RobloxNetworkTransport] Remote '{contract.Name}' existe mas nao e um RemoteEvent.`
			)
		end
		self._remotes[contract.Name] = existing
		return
	end

	local remoteEvent = Instance.new("RemoteEvent")
	remoteEvent.Name = contract.Name
	remoteEvent.Parent = folder
	self._remotes[contract.Name] = remoteEvent
end

function TransportMethods.ConnectIncoming(
	self: InternalTransport,
	endpointName: string,
	callback: (sender: unknown, rawEnvelope: unknown) -> ()
): RemoteConnection
	local remoteEvent = self._remotes[endpointName]
	if remoteEvent == nil then
		error(
			`[RobloxNetworkTransport] RemoteEvent '{endpointName}' nao foi preparado antes de ConnectIncoming.`
		)
	end

	local connection = remoteEvent.OnServerEvent:Connect(
		function(player: Player, rawEnvelope: unknown)
			callback(player, rawEnvelope)
		end
	)
	return wrapConnection(connection)
end

function TransportMethods.SendToClient(
	self: InternalTransport,
	endpointName: string,
	target: unknown,
	message: unknown
)
	local remoteEvent = self._remotes[endpointName]
	if remoteEvent == nil then
		error(
			`[RobloxNetworkTransport] RemoteEvent '{endpointName}' nao encontrado para SendToClient.`
		)
	end
	if typeof(target) ~= "Instance" or not (target :: Instance):IsA("Player") then
		error(
			`[RobloxNetworkTransport] Destinatario invalido para '{endpointName}': esperado Player.`
		)
	end
	remoteEvent:FireClient(target :: Player, message)
end

function TransportMethods.Broadcast(self: InternalTransport, endpointName: string, message: unknown)
	local remoteEvent = self._remotes[endpointName]
	if remoteEvent == nil then
		error(
			`[RobloxNetworkTransport] RemoteEvent '{endpointName}' nao encontrado para Broadcast.`
		)
	end
	remoteEvent:FireAllClients(message)
end

function TransportMethods.ConnectSenderRemoved(
	self: InternalTransport,
	callback: (sender: unknown) -> ()
): RemoteConnection
	local connection = self._players.PlayerRemoving:Connect(function(player: Player)
		callback(player)
	end)
	return wrapConnection(connection)
end

function RobloxNetworkTransport.new(remotesFolderName: string?): RobloxNetworkTransportInstance
	local fields: TransportFields = {
		_replicatedStorage = ReplicatedStorage,
		_players = Players,
		_remotesFolderName = remotesFolderName or "Remotes",
		_remotesFolder = nil,
		_remotes = {},
	}
	return setmetatable(fields, TransportMethods)
end

return table.freeze(RobloxNetworkTransport)
