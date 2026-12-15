--!strict

--[=[
	Testes unitarios da ARC-003 (Comunicacao cliente-servidor):
	contratos compartilhados com limites obrigatorios, validacao recursiva de tabelas,
	rejeicao de valores nao suportados e limites excedidos (incluindo RequestId),
	registro explicito de endpoints, respostas/erros padronizados, limitacao de frequencia
	configuravel por endpoint, integracao ao GameCore e adaptador RobloxClientNetworkTransport
	testado com implementacao falsa.
	Executavel fora do Roblox Studio via Lune (`lune run tests/unit/networking.luau`).
]=]

local process = require("@lune/process")
local stdio = require("@lune/stdio")

local GameCore = require("../../src/ServerScriptService/Core/GameCore")
local NetworkClient =
	require("../../src/StarterPlayer/StarterPlayerScripts/Controllers/NetworkClient")
local NetworkContracts = require("../../src/ReplicatedStorage/Shared/Contracts/NetworkContracts")
local NetworkServer = require("../../src/ServerScriptService/Core/NetworkServer")
local RobloxClientNetworkTransport =
	require("../../src/StarterPlayer/StarterPlayerScripts/Controllers/RobloxClientNetworkTransport")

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

type MemoryBus = {
	RootEnsured: boolean,
	EnsuredEndpoints: { [string]: boolean },
	DisconnectCount: number,
	ServerTransport: NetworkServer.ServerTransport,
	CreateClientTransport: (sender: { UserId: number }) -> NetworkClient.ClientTransport,
	TriggerSenderRemoved: (sender: { UserId: number }) -> (),
}

local function createMemoryBus(): MemoryBus
	local incomingServerHandlers: { [string]: (sender: unknown, rawEnvelope: unknown) -> () } = {}
	local incomingClientListeners: { [number]: { [string]: { (rawMessage: unknown) -> () } } } = {}
	local senderRemovedCallbacks: { (sender: unknown) -> () } = {}
	local ensuredEndpoints: { [string]: boolean } = {}

	local bus: MemoryBus
	bus = {
		RootEnsured = false,
		EnsuredEndpoints = ensuredEndpoints,
		DisconnectCount = 0,
		ServerTransport = {
			EnsureRoot = function()
				bus.RootEnsured = true
			end,
			EnsureEndpoint = function(_self, contract)
				ensuredEndpoints[contract.Name] = true
			end,
			ConnectIncoming = function(_self, endpointName, callback)
				incomingServerHandlers[endpointName] = callback
				local active = true
				return {
					Disconnect = function()
						if active then
							active = false
							incomingServerHandlers[endpointName] = nil
							bus.DisconnectCount += 1
						end
					end,
				}
			end,
			SendToClient = function(_self, endpointName, target, message)
				local userId = (target :: { UserId: number }).UserId
				local byEndpoint = incomingClientListeners[userId]
				if byEndpoint == nil then
					return
				end
				local listeners = byEndpoint[endpointName]
				if listeners == nil then
					return
				end
				for _, listener in listeners do
					listener(message)
				end
			end,
			Broadcast = function(_self, endpointName, message)
				for _, byEndpoint in incomingClientListeners do
					local listeners = byEndpoint[endpointName]
					if listeners ~= nil then
						for _, listener in listeners do
							listener(message)
						end
					end
				end
			end,
			ConnectSenderRemoved = function(_self, callback)
				table.insert(senderRemovedCallbacks, callback)
				local active = true
				return {
					Disconnect = function()
						if active then
							active = false
							bus.DisconnectCount += 1
						end
					end,
				}
			end,
		},
		CreateClientTransport = function(sender: { UserId: number }): NetworkClient.ClientTransport
			local userId = sender.UserId
			if incomingClientListeners[userId] == nil then
				incomingClientListeners[userId] = {}
			end
			return {
				SendToServer = function(_self, endpointName, envelope)
					local serverCallback = incomingServerHandlers[endpointName]
					assert(
						serverCallback ~= nil,
						`Nenhum listener de servidor conectado para '{endpointName}'`
					)
					serverCallback(sender, envelope)
				end,
				ConnectIncoming = function(_self, endpointName, callback)
					local byEndpoint = incomingClientListeners[userId]
					if byEndpoint[endpointName] == nil then
						byEndpoint[endpointName] = {}
					end
					local list = byEndpoint[endpointName]
					table.insert(list, callback)
					local active = true
					return {
						Disconnect = function()
							if not active then
								return
							end
							active = false
							for idx, fn in list do
								if fn == callback then
									table.remove(list, idx)
									break
								end
							end
						end,
					}
				end,
			}
		end,
		TriggerSenderRemoved = function(sender: { UserId: number })
			for _, callback in senderRemovedCallbacks do
				callback(sender)
			end
		end,
	}
	return bus
end

type FakeNode = RobloxClientNetworkTransport.InstanceLike & {
	Name: string,
	ClassName: string,
	_children: { [string]: FakeNode },
	AddChild: (self: FakeNode, child: FakeNode) -> FakeNode,
	RemoveChild: (self: FakeNode, childName: string) -> (),
	WaitCalls: { { Name: string, Timeout: number? } },
}

type FakeRemoteEvent = FakeNode & RobloxClientNetworkTransport.RemoteEventLike & {
	SentEnvelopes: { unknown },
	ActiveListeners: number,
	EmitToClient: (self: FakeRemoteEvent, message: unknown) -> (),
}

local function createFakeNode(name: string, className: string): FakeNode
	local node: FakeNode
	node = {
		Name = name,
		ClassName = className,
		Parent = nil,
		_children = {},
		WaitCalls = {},
		IsA = function(
			self: RobloxClientNetworkTransport.InstanceLike,
			targetClass: string
		): boolean
			return (self :: FakeNode).ClassName == targetClass
		end,
		FindFirstChild = function(
			self: RobloxClientNetworkTransport.InstanceLike,
			childName: string
		): RobloxClientNetworkTransport.InstanceLike?
			return (self :: FakeNode)._children[childName]
		end,
		WaitForChild = function(
			self: RobloxClientNetworkTransport.InstanceLike,
			childName: string,
			timeout: number?
		): RobloxClientNetworkTransport.InstanceLike?
			local fakeSelf = self :: FakeNode
			table.insert(fakeSelf.WaitCalls, { Name = childName, Timeout = timeout })
			return fakeSelf._children[childName]
		end,
		AddChild = function(self: FakeNode, child: FakeNode): FakeNode
			child.Parent = self
			self._children[child.Name] = child
			return child
		end,
		RemoveChild = function(self: FakeNode, childName: string)
			local existing = self._children[childName]
			if existing ~= nil then
				existing.Parent = nil
				self._children[childName] = nil
			end
		end,
	}
	return node
end

local function createFakeRemoteEvent(name: string): FakeRemoteEvent
	local base = createFakeNode(name, "RemoteEvent")
	local listeners: { (rawMessage: unknown) -> () } = {}

	local remote = base :: FakeRemoteEvent
	remote.SentEnvelopes = {}
	remote.ActiveListeners = 0
	remote.FireServer = function(
		self: RobloxClientNetworkTransport.RemoteEventLike,
		envelope: unknown
	)
		table.insert((self :: FakeRemoteEvent).SentEnvelopes, envelope)
	end
	remote.OnClientEvent = {
		Connect = function(
			_self: RobloxClientNetworkTransport.SignalLike,
			callback: (rawMessage: unknown) -> ()
		): RobloxClientNetworkTransport.RawConnection
			table.insert(listeners, callback)
			remote.ActiveListeners += 1
			local conn: RobloxClientNetworkTransport.RawConnection
			conn = {
				Connected = true,
				Disconnect = function(c: RobloxClientNetworkTransport.RawConnection)
					if not c.Connected then
						return
					end
					c.Connected = false
					remote.ActiveListeners -= 1
					for idx, fn in listeners do
						if fn == callback then
							table.remove(listeners, idx)
							break
						end
					end
				end,
			}
			return conn
		end,
	}
	remote.EmitToClient = function(_self: FakeRemoteEvent, message: unknown)
		local snapshot = table.clone(listeners)
		for _, fn in snapshot do
			fn(message)
		end
	end
	return remote
end

local function emptySchema(maxRequestIdLength: number?): NetworkContracts.PayloadSchema
	return {
		MaxFields = 0,
		MaxFieldNameLength = 0,
		MaxRequestIdLength = if maxRequestIdLength ~= nil then maxRequestIdLength else 32,
		Fields = {},
	}
end

testCase("Exige RateLimit e limites de tamanho obrigatorios em contratos de entrada", function()
	local validContract: NetworkContracts.EndpointContract = {
		Name = "Test.Ping",
		Kind = "RemoteEvent",
		Direction = "Bidirectional",
		RateLimit = {
			MaxRequests = 3,
			WindowSeconds = 2,
		},
		RequestSchema = {
			MaxFields = 2,
			MaxFieldNameLength = 16,
			MaxRequestIdLength = 32,
			Fields = {
				Action = { Type = "string", Required = true, MaxLength = 16 },
				Count = { Type = "number", Required = false, Min = 1, Max = 10, IntegerOnly = true },
			},
		},
	}

	local ok, err = NetworkContracts.ValidateEndpointContract(validContract)
	assert(ok and err == nil, "Contrato valido deveria ser aceito")

	local missingRateLimit = {
		Name = "Test.NoLimit",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RequestSchema = emptySchema(),
	}
	local okNoLimit, errNoLimit = NetworkContracts.ValidateEndpointContract(missingRateLimit)
	assert(
		not okNoLimit and errNoLimit ~= nil and errNoLimit.Code == "INVALID_RATE_LIMIT",
		"Endpoint de entrada sem RateLimit explicito deve ser rejeitado"
	)

	local missingMaxFields = {
		Name = "Test.NoMaxFields",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFieldNameLength = 16,
			MaxRequestIdLength = 16,
			Fields = {},
		},
	}
	local okNoMaxFields, errNoMaxFields =
		NetworkContracts.ValidateEndpointContract(missingMaxFields)
	assert(
		not okNoMaxFields and errNoMaxFields ~= nil and errNoMaxFields.Code == "INVALID_SCHEMA",
		"RequestSchema sem MaxFields explicito deve ser rejeitado"
	)

	local missingMaxFieldName = {
		Name = "Test.NoMaxFieldName",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFields = 0,
			MaxRequestIdLength = 16,
			Fields = {},
		},
	}
	local okNoFieldName, errNoFieldName =
		NetworkContracts.ValidateEndpointContract(missingMaxFieldName)
	assert(
		not okNoFieldName and errNoFieldName ~= nil and errNoFieldName.Code == "INVALID_SCHEMA",
		"RequestSchema sem MaxFieldNameLength explicito deve ser rejeitado"
	)

	local nestedObjectWithoutMaxFieldName = {
		Name = "Test.NestedNoMaxFieldName",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFields = 1,
			MaxFieldNameLength = 16,
			MaxRequestIdLength = 16,
			Fields = {
				Meta = {
					Type = "table",
					Required = true,
					MaxKeys = 1,
					MaxDepth = 1,
					Fields = {
						Tag = { Type = "string", Required = true, MaxLength = 8 },
					},
				},
			},
		},
	}
	local okNestedNoName, errNestedNoName =
		NetworkContracts.ValidateEndpointContract(nestedObjectWithoutMaxFieldName)
	assert(
		not okNestedNoName and errNestedNoName ~= nil and errNestedNoName.Code == "INVALID_SCHEMA",
		"Objeto estruturado aninhado sem MaxFieldNameLength explicito deve ser rejeitado"
	)

	local declaredFieldExceedsLimit = {
		Name = "Test.DeclaredTooLong",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFields = 1,
			MaxFieldNameLength = 3,
			MaxRequestIdLength = 16,
			Fields = {
				NomeLongo = { Type = "string", Required = true, MaxLength = 8 },
			},
		},
	}
	local okDeclaredTooLong, errDeclaredTooLong =
		NetworkContracts.ValidateEndpointContract(declaredFieldExceedsLimit)
	assert(
		not okDeclaredTooLong
			and errDeclaredTooLong ~= nil
			and errDeclaredTooLong.Code == "INVALID_SCHEMA",
		"Campo declarado acima de MaxFieldNameLength deve falhar na validacao de esquema"
	)

	local missingMaxReqId = {
		Name = "Test.NoMaxReqId",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFields = 0,
			MaxFieldNameLength = 0,
			Fields = {},
		},
	}
	local okNoReqId, errNoReqId = NetworkContracts.ValidateEndpointContract(missingMaxReqId)
	assert(
		not okNoReqId and errNoReqId ~= nil and errNoReqId.Code == "INVALID_SCHEMA",
		"RequestSchema sem MaxRequestIdLength explicito deve ser rejeitado"
	)

	local stringWithoutMaxLength = {
		Name = "Test.StringNoLimit",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFields = 1,
			MaxFieldNameLength = 16,
			MaxRequestIdLength = 16,
			Fields = {
				Text = { Type = "string", Required = true },
			},
		},
	}
	local okStrLimit, errStrLimit =
		NetworkContracts.ValidateEndpointContract(stringWithoutMaxLength)
	assert(
		not okStrLimit and errStrLimit ~= nil and errStrLimit.Code == "INVALID_SCHEMA",
		"Campo string sem MaxLength explicito deve ser rejeitado"
	)

	local tableWithoutLimits = {
		Name = "Test.TableNoLimit",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFields = 1,
			MaxFieldNameLength = 16,
			MaxRequestIdLength = 16,
			Fields = {
				Bag = { Type = "table", Required = true },
			},
		},
	}
	local okTblLimit, errTblLimit = NetworkContracts.ValidateEndpointContract(tableWithoutLimits)
	assert(
		not okTblLimit and errTblLimit ~= nil and errTblLimit.Code == "INVALID_SCHEMA",
		"Campo table sem MaxKeys/MaxDepth/esquema interno deve ser rejeitado"
	)

	local mapWithoutKeyLength = {
		Name = "Test.MapNoKeyLen",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
		RequestSchema = {
			MaxFields = 1,
			MaxFieldNameLength = 16,
			MaxRequestIdLength = 16,
			Fields = {
				Tags = {
					Type = "table",
					Required = true,
					MaxKeys = 3,
					MaxDepth = 1,
					KeyType = "string",
					ValueRule = { Type = "string", Required = true, MaxLength = 10 },
				},
			},
		},
	}
	local okMapKeyLen, errMapKeyLen = NetworkContracts.ValidateEndpointContract(mapWithoutKeyLength)
	assert(
		not okMapKeyLen and errMapKeyLen ~= nil and errMapKeyLen.Code == "INVALID_SCHEMA",
		"Campo table com KeyType='string' sem MaxKeyLength deve ser rejeitado"
	)

	local cyclicRule: { [string]: unknown } = {
		Type = "table",
		Required = true,
		MaxKeys = 2,
		MaxDepth = 2,
		KeyType = "string",
		MaxKeyLength = 8,
	}
	cyclicRule.ValueRule = cyclicRule
	local okCyclicSchema, errCyclicSchema = NetworkContracts.ValidateSchema({
		MaxFields = 1,
		MaxFieldNameLength = 16,
		MaxRequestIdLength = 16,
		Fields = {
			Loop = cyclicRule,
		},
	}, "Test.CyclicSchema")
	assert(
		not okCyclicSchema and errCyclicSchema ~= nil and errCyclicSchema.Code == "INVALID_SCHEMA",
		"Esquema ciclico deve ser rejeitado com INVALID_SCHEMA"
	)

	local unsupportedKind = {
		Name = "Test.RemoteFn",
		Kind = "RemoteFunction",
		Direction = "ServerToClient",
	}
	local okKind, errKind = NetworkContracts.ValidateEndpointContract(unsupportedKind)
	assert(
		not okKind and errKind ~= nil and errKind.Code == "INVALID_ENDPOINT",
		"RemoteFunction nao suportada nesta entrega deve ser rejeitada"
	)

	local serverOnly: NetworkContracts.EndpointContract = {
		Name = "Test.Notice",
		Kind = "RemoteEvent",
		Direction = "ServerToClient",
	}
	local okServerOnly, errServerOnly = NetworkContracts.ValidateEndpointContract(serverOnly)
	assert(okServerOnly and errServerOnly == nil, "ServerToClient sem RateLimit deve ser aceito")
end)

testCase("Valida recursivamente tabelas, profundidade, limites e tipos nao suportados", function()
	local schema: NetworkContracts.PayloadSchema = {
		MaxFields = 4,
		MaxFieldNameLength = 12,
		MaxRequestIdLength = 12,
		Fields = {
			Label = { Type = "string", Required = true, MaxLength = 8 },
			Amount = { Type = "number", Required = true, Min = 1, Max = 100, IntegerOnly = true },
			Meta = {
				Type = "table",
				Required = false,
				MaxKeys = 2,
				MaxDepth = 2,
				MaxFieldNameLength = 8,
				Fields = {
					Source = { Type = "string", Required = true, MaxLength = 6 },
					Tags = {
						Type = "table",
						Required = false,
						MaxKeys = 2,
						MaxDepth = 1,
						KeyType = "string",
						MaxKeyLength = 5,
						ValueRule = { Type = "string", Required = true, MaxLength = 6 },
					},
				},
			},
			ShallowMap = {
				Type = "table",
				Required = false,
				MaxKeys = 2,
				MaxDepth = 1,
				KeyType = "string",
				MaxKeyLength = 6,
				ValueRule = {
					Type = "table",
					Required = true,
					MaxKeys = 2,
					MaxDepth = 1,
					KeyType = "string",
					MaxKeyLength = 6,
					ValueRule = { Type = "string", Required = true, MaxLength = 6 },
				},
			},
		},
	}

	local okValid, errValid = NetworkContracts.ValidatePayload({
		Label = "abc",
		Amount = 10,
		Meta = {
			Source = "ui",
			Tags = { k1 = "v1", k2 = "v2" },
		},
	}, schema, "Test.Payload")
	assert(okValid and errValid == nil, "Payload valido com tabela aninhada deveria passar")

	local okDepth, errDepth = NetworkContracts.ValidatePayload({
		Label = "abc",
		Amount = 10,
		ShallowMap = {
			row1 = { col1 = "ok" },
		},
	}, schema, "Test.Payload")
	assert(
		not okDepth and errDepth ~= nil and errDepth.Code == "INVALID_PAYLOAD",
		"Tabela aninhada excedendo MaxDepth deve falhar"
	)

	local okUnexpectedNested = NetworkContracts.ValidatePayload({
		Label = "abc",
		Amount = 10,
		Meta = {
			Source = "ui",
			Tags = { k1 = { deep = "nope" } },
		},
	}, schema, "Test.Payload")
	assert(not okUnexpectedNested, "Tabela aninhada fora do esquema deve falhar")

	local okFuncRoot = NetworkContracts.ValidatePayload({
		Label = function() end,
		Amount = 10,
	}, schema, "Test.Payload")
	assert(not okFuncRoot, "Valor function na raiz deve ser rejeitado")

	local okFuncNested = NetworkContracts.ValidatePayload({
		Label = "abc",
		Amount = 10,
		Meta = {
			Source = "ui",
			Tags = { k1 = function() end },
		},
	}, schema, "Test.Payload")
	assert(not okFuncNested, "Valor function dentro de tabela permitida deve ser rejeitado")

	local okKeyLong = NetworkContracts.ValidatePayload({
		Label = "abc",
		Amount = 10,
		Meta = {
			Source = "ui",
			Tags = { chave_grande = "ok" },
		},
	}, schema, "Test.Payload")
	assert(not okKeyLong, "Chave acima de MaxKeyLength deve falhar")

	local okTooManyKeys = NetworkContracts.ValidatePayload({
		Label = "abc",
		Amount = 10,
		Meta = {
			Source = "ui",
			Tags = { a = "1", b = "2", c = "3" },
		},
	}, schema, "Test.Payload")
	assert(not okTooManyKeys, "Tabela acima de MaxKeys deve falhar")

	local okNaN = NetworkContracts.ValidatePayload({ Label = "ok", Amount = 0 / 0 }, schema, "Test")
	assert(not okNaN, "NaN deve ser rejeitado")

	local okInf =
		NetworkContracts.ValidatePayload({ Label = "ok", Amount = math.huge }, schema, "Test")
	assert(not okInf, "Infinito deve ser rejeitado")

	local okExtra = NetworkContracts.ValidatePayload(
		{ Label = "ok", Amount = 10, Unexpected = true },
		schema,
		"Test"
	)
	assert(not okExtra, "Campo desconhecido deve ser rejeitado")

	local cyclicPayload: { [string]: unknown } = {
		Label = "ok",
		Amount = 10,
	}
	cyclicPayload.Meta = cyclicPayload
	local okCycle = NetworkContracts.ValidatePayload(cyclicPayload, schema, "Test")
	assert(not okCycle, "Tabela ciclica no payload deve ser rejeitada")

	local okEnvValid = NetworkContracts.ValidateRequestEnvelope(
		{ Payload = {}, RequestId = "123456789012" },
		12,
		"Test"
	)
	assert(okEnvValid, "RequestId exatamente no limite deve passar")

	local okEnvTooLong, _, errEnvTooLong = NetworkContracts.ValidateRequestEnvelope(
		{ Payload = {}, RequestId = "1234567890123" },
		12,
		"Test"
	)
	assert(
		not okEnvTooLong and errEnvTooLong ~= nil and errEnvTooLong.Code == "INVALID_PAYLOAD",
		"RequestId acima de MaxRequestIdLength deve falhar"
	)

	local okEnvDisabled =
		NetworkContracts.ValidateRequestEnvelope({ Payload = {}, RequestId = "a" }, 0, "Test")
	assert(not okEnvDisabled, "MaxRequestIdLength = 0 deve rejeitar qualquer RequestId")
end)

testCase(
	"Rejeita nome de campo desconhecido acima do limite na raiz e em objeto aninhado sem ecoar",
	function()
		local reportedErrors: { NetworkContracts.NetworkError } = {}
		local server = NetworkServer.new(NetworkContracts, {
			ErrorReporter = function(err)
				table.insert(reportedErrors, err)
			end,
		})

		local contract: NetworkContracts.EndpointContract = {
			Name = "Test.FieldLimits",
			Kind = "RemoteEvent",
			Direction = "Bidirectional",
			RateLimit = { MaxRequests = 10, WindowSeconds = 1 },
			RequestSchema = {
				MaxFields = 3,
				MaxFieldNameLength = 8,
				MaxRequestIdLength = 16,
				Fields = {
					Action = { Type = "string", Required = true, MaxLength = 8 },
					Meta = {
						Type = "table",
						Required = false,
						MaxKeys = 2,
						MaxDepth = 1,
						MaxFieldNameLength = 6,
						Fields = {
							Tag = { Type = "string", Required = true, MaxLength = 8 },
						},
					},
				},
			},
		}

		assert(
			server:RegisterEndpoint(contract, function()
				return NetworkContracts.Ok(nil)
			end).Ok,
			"Registro Test.FieldLimits"
		)
		assert(server:Init().Ok, "Init")
		assert(server:Start().Ok, "Start")

		local longRootField = "CAMPO_RAIZ_EXCESSIVO_" .. string.rep("X", 64)
		local longNestedField = "CAMPO_ANINHADO_EXCESSIVO_" .. string.rep("Y", 64)
		local longEnvelopeField = "CAMPO_ENVELOPE_EXCESSIVO_" .. string.rep("Z", 64)
		local sender = { UserId = 55 }

		local function assertNoEcho(err: NetworkContracts.NetworkError, forbiddenToken: string)
			local formatted = NetworkContracts.FormatError(err)
			assert(
				string.find(err.Message, forbiddenToken, 1, true) == nil,
				"Message nao deve ecoar nome de campo acima do limite"
			)
			assert(
				err.Detail == nil or string.find(err.Detail, forbiddenToken, 1, true) == nil,
				"Detail nao deve ecoar nome de campo acima do limite"
			)
			assert(
				string.find(formatted, forbiddenToken, 1, true) == nil,
				"FormatError (logs) nao deve ecoar nome de campo acima do limite"
			)
		end

		-- 1. Nome desconhecido acima do limite na raiz.
		local rootResp = server:HandleIncoming("Test.FieldLimits", sender, {
			RequestId = "req-root",
			Payload = {
				Action = "ok",
				[longRootField] = "valor",
			},
		})
		assert(
			not rootResp.Ok and rootResp.Error ~= nil and rootResp.Error.Code == "INVALID_PAYLOAD",
			"Nome desconhecido acima do limite na raiz deve retornar INVALID_PAYLOAD"
		)
		assertNoEcho(rootResp.Error :: NetworkContracts.NetworkError, longRootField)
		assertNoEcho(reportedErrors[#reportedErrors], longRootField)

		-- 2. Nome desconhecido acima do limite em objeto estruturado aninhado.
		local nestedResp = server:HandleIncoming("Test.FieldLimits", sender, {
			RequestId = "req-nested",
			Payload = {
				Action = "ok",
				Meta = {
					Tag = "t1",
					[longNestedField] = "valor",
				},
			},
		})
		assert(
			not nestedResp.Ok
				and nestedResp.Error ~= nil
				and nestedResp.Error.Code == "INVALID_PAYLOAD",
			"Nome desconhecido acima do limite em objeto aninhado deve retornar INVALID_PAYLOAD"
		)
		assertNoEcho(nestedResp.Error :: NetworkContracts.NetworkError, longNestedField)
		assertNoEcho(reportedErrors[#reportedErrors], longNestedField)

		-- 3. Campo desconhecido excessivo no proprio RequestEnvelope tambem nao e ecoado.
		local envResp = server:HandleIncoming("Test.FieldLimits", sender, {
			RequestId = "req-env",
			Payload = { Action = "ok" },
			[longEnvelopeField] = true,
		})
		assert(
			not envResp.Ok and envResp.Error ~= nil and envResp.Error.Code == "INVALID_PAYLOAD",
			"Campo extra excessivo no envelope deve retornar INVALID_PAYLOAD"
		)
		assertNoEcho(envResp.Error :: NetworkContracts.NetworkError, longEnvelopeField)
		assertNoEcho(reportedErrors[#reportedErrors], longEnvelopeField)
	end
)

testCase("Valida registro explicito de endpoints e regras de estado no NetworkServer", function()
	local reportedErrors: { NetworkContracts.NetworkError } = {}
	local server = NetworkServer.new(NetworkContracts, {
		ErrorReporter = function(err)
			table.insert(reportedErrors, err)
		end,
	})

	local inputContract: NetworkContracts.EndpointContract = {
		Name = "Endpoint.Input",
		Kind = "RemoteEvent",
		Direction = "ClientToServer",
		RateLimit = { MaxRequests = 2, WindowSeconds = 1 },
		RequestSchema = emptySchema(),
	}

	local noHandler = server:RegisterEndpoint(inputContract, nil)
	assert(
		not noHandler.Ok and noHandler.Error ~= nil and noHandler.Error.Code == "INVALID_ENDPOINT",
		"Endpoint de entrada exige handler explicito"
	)

	local regOk = server:RegisterEndpoint(inputContract, function()
		return NetworkContracts.Ok(nil)
	end)
	assert(regOk.Ok, "Registro valido deve suceder")

	local duplicate = server:RegisterEndpoint(inputContract, function()
		return NetworkContracts.Ok(nil)
	end)
	assert(
		not duplicate.Ok and duplicate.Error ~= nil and duplicate.Error.Code == "DUPLICATE_ENDPOINT",
		"Endpoint duplicado deve ser rejeitado"
	)

	local outputWithHandler = server:RegisterEndpoint({
		Name = "Endpoint.Out",
		Kind = "RemoteEvent",
		Direction = "ServerToClient",
	}, function()
		return NetworkContracts.Ok(nil)
	end)
	assert(
		not outputWithHandler.Ok
			and outputWithHandler.Error ~= nil
			and outputWithHandler.Error.Code == "INVALID_ENDPOINT",
		"ServerToClient nao pode registrar handler de entrada"
	)

	local stored = server:GetEndpoint("Endpoint.Input")
	assert(stored ~= nil and table.isfrozen(stored), "Contrato armazenado deve estar congelado")

	assert(server:Init().Ok, "Init deve suceder")
	local lateReg = server:RegisterEndpoint({
		Name = "Endpoint.Late",
		Kind = "RemoteEvent",
		Direction = "ServerToClient",
	}, nil)
	assert(
		not lateReg.Ok and lateReg.Error ~= nil and lateReg.Error.Code == "INVALID_STATE",
		"Registro apos Init deve falhar"
	)
	assert(#reportedErrors == 4, `Esperado 4 erros reportados, obtido {#reportedErrors}`)
end)

testCase("Aplica rate limit configuravel e nao ecoa RequestId acima do limite", function()
	local now = 100
	local reportedErrors: { NetworkContracts.NetworkError } = {}
	local server = NetworkServer.new(NetworkContracts, {
		Clock = function()
			return now
		end,
		ErrorReporter = function(err)
			table.insert(reportedErrors, err)
		end,
	})

	local handledCount = 0
	assert(
		server:RegisterEndpoint({
			Name = "Rate.Tight",
			Kind = "RemoteEvent",
			Direction = "ClientToServer",
			RateLimit = { MaxRequests = 2, WindowSeconds = 5 },
			RequestSchema = emptySchema(12),
		}, function()
			handledCount += 1
			return NetworkContracts.Ok({ Count = handledCount })
		end).Ok,
		"Registro Rate.Tight"
	)

	assert(
		server:RegisterEndpoint({
			Name = "Rate.Loose",
			Kind = "RemoteEvent",
			Direction = "ClientToServer",
			RateLimit = { MaxRequests = 1, WindowSeconds = 1 },
			RequestSchema = emptySchema(12),
		}, function()
			return NetworkContracts.Ok({ Loose = true })
		end).Ok,
		"Registro Rate.Loose"
	)

	assert(server:Init().Ok, "Init")
	assert(server:Start().Ok, "Start")

	local playerA = { UserId = 101 }
	local playerB = { UserId = 202 }

	assert(server:HandleIncoming("Rate.Tight", playerA, { Payload = {} }).Ok, "1a chamada A")
	now = 101
	assert(server:HandleIncoming("Rate.Tight", playerA, { Payload = {} }).Ok, "2a chamada A")

	now = 102
	local blockedOversizedId = server:HandleIncoming("Rate.Tight", playerA, {
		Payload = {},
		RequestId = "req-id-grande-demais-para-ecoa",
	})
	assert(
		not blockedOversizedId.Ok
			and blockedOversizedId.Error ~= nil
			and blockedOversizedId.Error.Code == "RATE_LIMITED"
			and blockedOversizedId.RequestId == nil,
		"RequestId acima de MaxRequestIdLength nao deve ser ecoado em erro RATE_LIMITED"
	)
	assert(handledCount == 2, "Handler nao deve executar quando bloqueado por rate limit")

	assert(
		server:HandleIncoming("Rate.Tight", playerB, { Payload = {} }).Ok,
		"Outro remetente nao deve ser afetado pelo rate limit de A"
	)
	assert(
		server:HandleIncoming("Rate.Loose", playerA, { Payload = {} }).Ok,
		"Outro endpoint deve usar sua propria configuracao de rate limit"
	)

	now = 105.1
	assert(
		server:HandleIncoming("Rate.Tight", playerA, { Payload = {} }).Ok,
		"Apos janela da 1a chamada expirar, nova chamada deve ser permitida"
	)

	local blockedValidId = server:HandleIncoming("Rate.Tight", playerA, {
		Payload = {},
		RequestId = "req-ok-12",
	})
	assert(
		not blockedValidId.Ok
			and blockedValidId.Error ~= nil
			and blockedValidId.Error.Code == "RATE_LIMITED"
			and blockedValidId.RequestId == "req-ok-12",
		"RequestId dentro do limite deve ser ecoado para correlacao"
	)

	server:ClearSenderRateLimit(playerA)
	assert(
		server:HandleIncoming("Rate.Tight", playerA, { Payload = {} }).Ok,
		"ClearSenderRateLimit deve limpar historico do remetente"
	)
	assert(#reportedErrors == 2, `Esperado 2 erros de RATE_LIMITED, obtido {#reportedErrors}`)
end)

testCase("Protege erros internos de handler e garante respostas padronizadas", function()
	local reportedErrors: { NetworkContracts.NetworkError } = {}
	local server = NetworkServer.new(NetworkContracts, {
		ErrorReporter = function(err)
			table.insert(reportedErrors, err)
		end,
	})

	assert(
		server:RegisterEndpoint({
			Name = "Test.Crash",
			Kind = "RemoteEvent",
			Direction = "Bidirectional",
			RateLimit = { MaxRequests = 5, WindowSeconds = 1 },
			RequestSchema = emptySchema(32),
		}, function()
			error("segredo-interno-stack")
		end).Ok,
		"Registro Test.Crash"
	)

	assert(
		server:RegisterEndpoint(
			{
				Name = "Test.BadReturn",
				Kind = "RemoteEvent",
				Direction = "Bidirectional",
				RateLimit = { MaxRequests = 5, WindowSeconds = 1 },
				RequestSchema = emptySchema(32),
			},
			(
					function()
						return "retorno-invalido"
					end :: unknown
				) :: NetworkServer.EndpointHandler
		).Ok,
		"Registro Test.BadReturn"
	)

	assert(server:Init().Ok, "Init")
	assert(server:Start().Ok, "Start")

	local sender = { UserId = 7 }
	local crashResp = server:HandleIncoming("Test.Crash", sender, {
		Payload = {},
		RequestId = "req-crash",
	})
	assert(NetworkContracts.IsValidResponse(crashResp, 32), "Resposta de erro deve ser padronizada")
	assert(
		not crashResp.Ok
			and crashResp.RequestId == "req-crash"
			and crashResp.Error ~= nil
			and crashResp.Error.Code == "HANDLER_FAILED"
			and crashResp.Error.Detail == nil,
		"Erro devolvido ao cliente nao deve expor detalhe interno do stack trace"
	)
	assert(
		#reportedErrors == 1
			and reportedErrors[1].Detail ~= nil
			and string.find(reportedErrors[1].Detail, "segredo-interno-stack", 1, true) ~= nil,
		"ErrorReporter do servidor deve receber o detalhe real da excecao"
	)

	local badReturnResp = server:HandleIncoming("Test.BadReturn", sender, {
		Payload = {},
		RequestId = "req-bad",
	})
	assert(
		not badReturnResp.Ok
			and badReturnResp.Error ~= nil
			and badReturnResp.Error.Code == "INVALID_RESPONSE",
		"Retorno fora do contrato deve virar INVALID_RESPONSE padronizado"
	)
end)

testCase(
	"Integra NetworkServer ao GameCore e executa fluxo ponta-a-ponta com transporte cliente falso",
	function()
		local bus = createMemoryBus()
		local now = 10
		local serverErrors: { NetworkContracts.NetworkError } = {}
		local clientErrors: { NetworkContracts.NetworkError } = {}

		local echoContract: NetworkContracts.EndpointContract = {
			Name = "Test.Echo",
			Kind = "RemoteEvent",
			Direction = "Bidirectional",
			RateLimit = { MaxRequests = 3, WindowSeconds = 2 },
			RequestSchema = {
				MaxFields = 1,
				MaxFieldNameLength = 16,
				MaxRequestIdLength = 16,
				Fields = {
					Text = { Type = "string", Required = true, MaxLength = 20 },
				},
			},
		}

		local broadcastContract: NetworkContracts.EndpointContract = {
			Name = "Test.Broadcast",
			Kind = "RemoteEvent",
			Direction = "ServerToClient",
		}

		local networkServer = NetworkServer.new(NetworkContracts, {
			Transport = bus.ServerTransport,
			Clock = function()
				return now
			end,
			ErrorReporter = function(err)
				table.insert(serverErrors, err)
			end,
		})

		assert(
			networkServer:RegisterEndpoint(echoContract, function(_sender, payload)
				return NetworkContracts.Ok({ Echoed = payload.Text })
			end).Ok,
			"Registro Echo"
		)
		assert(networkServer:RegisterEndpoint(broadcastContract, nil).Ok, "Registro Broadcast")

		local core = GameCore.new({
			ErrorReporter = function() end,
		})
		assert(core:Register(networkServer:CreateService()).Ok, "Registro no GameCore")
		assert(core:Init().Ok, "GameCore Init")
		assert(bus.RootEnsured, "Init deve garantir container raiz no transporte")
		assert(bus.EnsuredEndpoints["Test.Echo"], "Remote Test.Echo deve existir apos Init")
		assert(
			bus.EnsuredEndpoints["Test.Broadcast"],
			"Remote Test.Broadcast deve existir apos Init"
		)
		assert(networkServer:GetState() == "Initialized", "NetworkServer deve estar Initialized")

		assert(core:Start().Ok, "GameCore Start")
		assert(networkServer:GetState() == "Running", "NetworkServer deve estar Running")

		local player = { UserId = 42 }
		local client = NetworkClient.new(NetworkContracts, bus.CreateClientTransport(player), {
			ErrorReporter = function(err)
				table.insert(clientErrors, err)
			end,
		})
		assert(client:RegisterEndpoint(echoContract).Ok, "Registro cliente Echo")
		assert(client:RegisterEndpoint(broadcastContract).Ok, "Registro cliente Broadcast")

		local receivedEcho: NetworkContracts.NetworkResponse? = nil
		local subOk, unsubEcho = client:OnMessage("Test.Echo", function(response)
			receivedEcho = response
		end)
		assert(subOk.Ok and unsubEcho ~= nil, "Inscricao em Test.Echo")

		local receivedBroadcast: NetworkContracts.NetworkResponse? = nil
		local subBroadcastOk = client:OnMessage("Test.Broadcast", function(response)
			receivedBroadcast = response
		end)
		assert(subBroadcastOk.Ok, "Inscricao em Test.Broadcast")

		local badReqId = client:Send("Test.Echo", { Text = "ola" }, "request-id-acima-de-16")
		assert(
			not badReqId.Ok and badReqId.Error ~= nil and badReqId.Error.Code == "INVALID_PAYLOAD",
			"NetworkClient deve rejeitar RequestId acima de MaxRequestIdLength"
		)
		assert(#clientErrors == 1, "Erro local de RequestId deve ser reportado")
		table.clear(clientErrors)

		local sendOk = client:Send("Test.Echo", { Text = "ola" }, "req-1")
		assert(sendOk.Ok, "Envio do cliente deve suceder")
		assert(
			receivedEcho ~= nil
				and receivedEcho.Ok
				and receivedEcho.RequestId == "req-1"
				and (receivedEcho.Data :: { Echoed: string }).Echoed == "ola",
			"Cliente deve receber NetworkResponse padronizada com RequestId preservado"
		)

		local broadcastResp =
			networkServer:Broadcast("Test.Broadcast", { Announcement = "ok" }, "b-1")
		assert(broadcastResp.Ok, "Broadcast deve suceder")
		assert(
			receivedBroadcast ~= nil
				and receivedBroadcast.Ok
				and receivedBroadcast.RequestId == "b-1"
				and (receivedBroadcast.Data :: { Announcement: string }).Announcement == "ok",
			"Cliente deve receber broadcast padronizado"
		)

		bus.TriggerSenderRemoved(player)
		client:DisconnectAll()
		assert(core:Stop().Ok, "GameCore Stop")
		assert(
			networkServer:GetState() == "Stopped",
			"NetworkServer deve estar Stopped apos GameCore.Stop"
		)
		assert(
			bus.DisconnectCount >= 2,
			"Stop deve desconectar listeners de entrada e PlayerRemoving"
		)
		assert(#serverErrors == 0 and #clientErrors == 0, "Nenhum erro esperado no fluxo valido")
	end
)

testCase(
	"RobloxClientNetworkTransport descobre Remotes, trata ausencias, conecta FireServer/OnClientEvent e desconecta",
	function()
		local fakeRepStorage = createFakeNode("ReplicatedStorage", "ReplicatedStorage")
		local clientErrors: { NetworkContracts.NetworkError } = {}

		local transport = RobloxClientNetworkTransport.new({
			RootContainer = fakeRepStorage,
			RemotesFolderName = "Remotes",
			WaitTimeoutSeconds = 2,
		})
		local client = NetworkClient.new(NetworkContracts, transport, {
			ErrorReporter = function(err)
				table.insert(clientErrors, err)
			end,
		})

		local contract: NetworkContracts.EndpointContract = {
			Name = "Test.Channel",
			Kind = "RemoteEvent",
			Direction = "Bidirectional",
			RateLimit = { MaxRequests = 2, WindowSeconds = 1 },
			RequestSchema = {
				MaxFields = 1,
				MaxFieldNameLength = 16,
				MaxRequestIdLength = 16,
				Fields = {
					Msg = { Type = "string", Required = true, MaxLength = 16 },
				},
			},
		}
		assert(client:RegisterEndpoint(contract).Ok, "Registro Test.Channel")

		-- 1. Pasta ReplicatedStorage/Remotes ausente deve falhar com erro controlado (e chamar WaitForChild com timeout explicito).
		local sendNoFolder = client:Send("Test.Channel", { Msg = "oi" }, "r1")
		assert(
			not sendNoFolder.Ok
				and sendNoFolder.Error ~= nil
				and sendNoFolder.Error.Detail ~= nil
				and string.find(sendNoFolder.Error.Detail, "nao encontrada", 1, true) ~= nil,
			"Envio sem pasta Remotes deve falhar de forma controlada"
		)
		assert(
			#fakeRepStorage.WaitCalls == 1
				and fakeRepStorage.WaitCalls[1].Name == "Remotes"
				and fakeRepStorage.WaitCalls[1].Timeout == 2,
			"Quando WaitTimeoutSeconds e informado, deve usar WaitForChild com o timeout configurado"
		)

		-- 2. Instancia 'Remotes' que nao e Folder deve falhar.
		fakeRepStorage:AddChild(createFakeNode("Remotes", "Configuration"))
		local subWrongFolder = client:OnMessage("Test.Channel", function() end)
		assert(
			not subWrongFolder.Ok
				and subWrongFolder.Error ~= nil
				and subWrongFolder.Error.Detail ~= nil
				and string.find(subWrongFolder.Error.Detail, "nao e uma Folder", 1, true) ~= nil,
			"Remotes que nao e Folder deve falhar"
		)
		fakeRepStorage:RemoveChild("Remotes")

		-- 3. Pasta Remotes valida, mas RemoteEvent ausente ou tipo errado deve falhar.
		local remotesFolder = fakeRepStorage:AddChild(createFakeNode("Remotes", "Folder"))

		local sendMissingRemote = client:Send("Test.Channel", { Msg = "oi" }, "r2")
		assert(
			not sendMissingRemote.Ok
				and sendMissingRemote.Error ~= nil
				and sendMissingRemote.Error.Detail ~= nil
				and string.find(sendMissingRemote.Error.Detail, "ausente", 1, true) ~= nil,
			"RemoteEvent ausente deve falhar com detalhe claro"
		)

		remotesFolder:AddChild(createFakeNode("Test.Channel", "RemoteFunction"))
		local subWrongRemote = client:OnMessage("Test.Channel", function() end)
		assert(
			not subWrongRemote.Ok
				and subWrongRemote.Error ~= nil
				and subWrongRemote.Error.Detail ~= nil
				and string.find(subWrongRemote.Error.Detail, "nao e um RemoteEvent", 1, true)
					~= nil,
			"Instancia que nao e RemoteEvent deve falhar"
		)
		remotesFolder:RemoveChild("Test.Channel")

		-- 4. RemoteEvent valido: FireServer, OnClientEvent, validacao e desconexao.
		local fakeRemote = createFakeRemoteEvent("Test.Channel")
		remotesFolder:AddChild(fakeRemote)

		local receivedCount = 0
		local lastData: unknown = nil
		local subOk, disconnect = client:OnMessage("Test.Channel", function(response)
			receivedCount += 1
			lastData = response.Data
		end)
		assert(subOk.Ok and disconnect ~= nil, "OnMessage deve conectar ao RemoteEvent")
		assert(fakeRemote.ActiveListeners == 1, "Deve haver 1 conexao ativa em OnClientEvent")

		local sendOk = client:Send("Test.Channel", { Msg = "ping" }, "req-7")
		assert(sendOk.Ok, "Send deve disparar FireServer com sucesso")
		assert(#fakeRemote.SentEnvelopes == 1, "FireServer deve ter sido chamado 1 vez")
		local sentEnvelope = fakeRemote.SentEnvelopes[1] :: NetworkContracts.RequestEnvelope
		assert(
			sentEnvelope.RequestId == "req-7"
				and (sentEnvelope.Payload :: { Msg: string }).Msg == "ping",
			"Envelope enviado via FireServer deve respeitar RequestEnvelope"
		)

		-- Mensagem invalida recebida via OnClientEvent deve ser descartada e reportada.
		table.clear(clientErrors)
		fakeRemote:EmitToClient({ Ok = "invalido" })
		assert(receivedCount == 0, "Mensagem invalida nao deve chegar ao listener")
		assert(
			#clientErrors == 1 and clientErrors[1].Code == "INVALID_RESPONSE",
			"Mensagem invalida em OnClientEvent deve reportar INVALID_RESPONSE"
		)

		-- Mensagem valida chega ao listener.
		fakeRemote:EmitToClient(NetworkContracts.Ok({ Pong = true }, "req-7"))
		assert(
			receivedCount == 1 and (lastData :: { Pong: boolean }).Pong == true,
			"Mensagem valida via OnClientEvent deve ser entregue ao listener"
		)

		-- Desconexao individual remove o listener e impede novas entregas.
		local detach = disconnect :: () -> ()
		detach()
		assert(fakeRemote.ActiveListeners == 0, "Disconnect deve desconectar OnClientEvent")
		fakeRemote:EmitToClient(NetworkContracts.Ok({ Pong = false }, "req-8"))
		assert(receivedCount == 1, "Listener desconectado nao deve receber novos eventos")

		-- DisconnectAll limpa multiplas conexoes ativas.
		local subA = client:OnMessage("Test.Channel", function() end)
		local subB = client:OnMessage("Test.Channel", function() end)
		assert(subA.Ok and subB.Ok and fakeRemote.ActiveListeners == 2, "Duas conexoes ativas")
		transport:DisconnectAll()
		assert(fakeRemote.ActiveListeners == 0, "DisconnectAll deve desconectar tudo")

		-- Remocao posterior do RemoteEvent invalida cache e falha ao reenviar.
		remotesFolder:RemoveChild("Test.Channel")
		local sendAfterRemoval = client:Send("Test.Channel", { Msg = "ping" }, "req-9")
		assert(
			not sendAfterRemoval.Ok,
			"Cache deve ser invalidado se o RemoteEvent for removido da pasta Remotes"
		)
	end
)

stdio.write(`\nResumo testes unitarios Networking (Lune): {passed} passaram, {failed} falharam.\n`)
if failed > 0 then
	process.exit(1)
end
process.exit(0)
