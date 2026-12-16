--!strict

--[=[
	Contratos compartilhados de comunicacao cliente-servidor (ARC-003 — Networking).

	Modulo proprietario: `ReplicatedStorage/Shared/Contracts/NetworkContracts`.

	Responsabilidades:
	- Definir tipos publicos (`export type`) de endpoints, esquemas de payload, envelopes,
	  respostas padronizadas e erros de rede.
	- Validar contratos de endpoints exigindo limites explicitos para endpoints que recebem
	  dados do cliente (`RateLimit`, `RequestSchema` com `MaxFields`, `MaxRequestIdLength`,
	  `MaxLength` em strings e `MaxKeys`/`MaxDepth` + esquema interno explicito para tabelas).
	- Validar recursivamente tabelas permitidas (profundidade, quantidade de entradas, chaves
	  e valores suportados pelo contrato), rejeitando tabelas aninhadas sem esquema e limites
	  explicitos, ciclos, `NaN`, infinitos e valores nao suportados.
	- Fornecer construtores padronizados de sucesso (`Ok`), erro (`Fail`) e formatacao (`FormatError`).

	Fronteira de seguranca:
	- Este modulo reside em `ReplicatedStorage/Shared` e e replicado ao cliente.
	- Nunca deve conter segredos, logica exclusiva do servidor nem politicas privadas de autorizacao.
	- Nenhum limite numerico padrao e inventado: todos os limites devem constar explicitamente no contrato.
	- A validacao executada no cliente serve apenas como feedback local; o servidor sempre valida
	  novamente de forma autoritativa.
]=]

export type EndpointKind = "RemoteEvent"

export type EndpointDirection = "ClientToServer" | "ServerToClient" | "Bidirectional"

-- Configuracao obrigatoria por endpoint de entrada (nenhum limite padrao e inventado).
export type RateLimitConfig = {
	MaxRequests: number,
	WindowSeconds: number,
}

export type PayloadFieldType = "string" | "number" | "boolean" | "table"

export type TableKeyType = "string" | "number"

export type PayloadFieldRule = {
	Type: PayloadFieldType,
	Required: boolean,
	-- Obrigatorio quando Type == "string" (inteiro >= 0).
	MaxLength: number?,
	-- Opcionais quando Type == "number" (NaN e infinitos sao sempre rejeitados).
	Min: number?,
	Max: number?,
	IntegerOnly: boolean?,
	-- Obrigatorios quando Type == "table":
	-- - MaxKeys: inteiro >= 0 (numero maximo de entradas na tabela).
	-- - MaxDepth: inteiro >= 1 (profundidade maxima permitida a partir desta tabela; 1 = sem subtabelas).
	-- E exatamente UMA forma de esquema interno:
	-- (A) Objeto estruturado: `Fields` + `MaxFieldNameLength` (inteiro >= 0)
	-- (B) Mapa/lista tipada: `KeyType` ("string"|"number", exigindo `MaxKeyLength` quando "string") + `ValueRule`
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
	-- Obrigatorio: numero maximo de campos na raiz do payload (inteiro >= 0).
	MaxFields: number,
	-- Obrigatorio: tamanho maximo de nomes de campos recebidos na raiz do payload (inteiro >= 0).
	MaxFieldNameLength: number,
	-- Obrigatorio: tamanho maximo de RequestId no envelope (inteiro >= 0; 0 proibe RequestId).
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

local VALID_DIRECTIONS: { [string]: boolean } = {
	ClientToServer = true,
	ServerToClient = true,
	Bidirectional = true,
}

local VALID_FIELD_TYPES: { [string]: boolean } = {
	string = true,
	number = true,
	boolean = true,
	table = true,
}

local VALID_KEY_TYPES: { [string]: boolean } = {
	string = true,
	number = true,
}

type UnknownTable = { [unknown]: unknown }

local NetworkContracts = {}

local function isFiniteNumber(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isInteger(value: unknown): boolean
	if not isFiniteNumber(value) then
		return false
	end
	local num = value :: number
	return math.floor(num) == num
end

local function isNonEmptyString(value: unknown): boolean
	if type(value) ~= "string" then
		return false
	end
	return string.match(value, "%S") ~= nil
end

local function isValidEndpointName(value: unknown): boolean
	if type(value) ~= "string" or #value == 0 then
		return false
	end
	return string.match(value, "^[%w_%-%.]+$") ~= nil
end

function NetworkContracts.CreateError(
	code: NetworkErrorCode,
	message: string,
	endpoint: string?,
	detail: string?
): NetworkError
	return table.freeze({
		Code = code,
		Endpoint = endpoint,
		Message = message,
		Detail = detail,
	})
end

function NetworkContracts.FormatError(networkError: NetworkError): string
	local endpointSegment = if networkError.Endpoint ~= nil
		then `[{networkError.Endpoint}]`
		else "[Network]"
	local base = `[Networking]{endpointSegment}[{networkError.Code}] {networkError.Message}`
	if networkError.Detail ~= nil and networkError.Detail ~= "" then
		return `{base} | Detalhe: {networkError.Detail}`
	end
	return base
end

function NetworkContracts.Ok(data: unknown?, requestId: string?): NetworkResponse
	return table.freeze({
		Ok = true,
		RequestId = requestId,
		Data = data,
		Error = nil,
	})
end

function NetworkContracts.Fail(
	code: NetworkErrorCode,
	message: string,
	endpoint: string?,
	detail: string?,
	requestId: string?
): NetworkResponse
	return table.freeze({
		Ok = false,
		RequestId = requestId,
		Data = nil,
		Error = NetworkContracts.CreateError(code, message, endpoint, detail),
	})
end

function NetworkContracts.IsValidResponse(value: unknown, maxRequestIdLength: number?): boolean
	if type(value) ~= "table" then
		return false
	end
	local candidate = value :: UnknownTable
	if type(candidate.Ok) ~= "boolean" then
		return false
	end
	if candidate.RequestId ~= nil then
		if not isNonEmptyString(candidate.RequestId) then
			return false
		end
		if maxRequestIdLength ~= nil then
			if not isInteger(maxRequestIdLength) or maxRequestIdLength < 0 then
				return false
			end
			if maxRequestIdLength == 0 or #(candidate.RequestId :: string) > maxRequestIdLength then
				return false
			end
		end
	end
	if candidate.Ok == false then
		if type(candidate.Error) ~= "table" then
			return false
		end
		local err = candidate.Error :: UnknownTable
		if not isNonEmptyString(err.Code) or not isNonEmptyString(err.Message) then
			return false
		end
	elseif candidate.Error ~= nil then
		return false
	end
	return true
end

function NetworkContracts.ValidateRateLimit(
	rateLimit: unknown,
	endpointName: string?
): (boolean, NetworkError?)
	if type(rateLimit) ~= "table" then
		return false,
			NetworkContracts.CreateError(
				"INVALID_RATE_LIMIT",
				"Configuracao de rate limit deve ser uma tabela com 'MaxRequests' e 'WindowSeconds'.",
				endpointName,
				`tipo recebido: {type(rateLimit)}`
			)
	end

	local cfg = rateLimit :: UnknownTable
	if not isInteger(cfg.MaxRequests) or (cfg.MaxRequests :: number) < 1 then
		return false,
			NetworkContracts.CreateError(
				"INVALID_RATE_LIMIT",
				"Campo 'MaxRequests' do rate limit deve ser um inteiro >= 1.",
				endpointName,
				`valor recebido: {tostring(cfg.MaxRequests)}`
			)
	end

	if not isFiniteNumber(cfg.WindowSeconds) or (cfg.WindowSeconds :: number) <= 0 then
		return false,
			NetworkContracts.CreateError(
				"INVALID_RATE_LIMIT",
				"Campo 'WindowSeconds' do rate limit deve ser um numero finito > 0.",
				endpointName,
				`valor recebido: {tostring(cfg.WindowSeconds)}`
			)
	end

	return true, nil
end

local function validateFieldRuleInternal(
	ruleValue: unknown,
	fieldLabel: string,
	endpointName: string?,
	seen: { [UnknownTable]: boolean }
): (boolean, NetworkError?)
	if type(ruleValue) ~= "table" then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				`Regra do campo '{fieldLabel}' deve ser uma tabela.`,
				endpointName,
				nil
			)
	end

	local rule = ruleValue :: UnknownTable
	if seen[rule] then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				`Ciclo detectado na definicao de regra para '{fieldLabel}'.`,
				endpointName,
				nil
			)
	end
	seen[rule] = true

	if type(rule.Type) ~= "string" or not VALID_FIELD_TYPES[rule.Type] then
		seen[rule] = nil
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				`Tipo invalido na regra do campo '{fieldLabel}'.`,
				endpointName,
				`tipo recebido: {tostring(rule.Type)}`
			)
	end

	if type(rule.Required) ~= "boolean" then
		seen[rule] = nil
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				`Campo 'Required' na regra de '{fieldLabel}' deve ser booleano.`,
				endpointName,
				nil
			)
	end

	local fieldType = rule.Type :: PayloadFieldType

	if fieldType == "string" then
		if not isInteger(rule.MaxLength) or (rule.MaxLength :: number) < 0 then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo string '{fieldLabel}' exige 'MaxLength' explicito (inteiro >= 0).`,
					endpointName,
					`valor recebido: {tostring(rule.MaxLength)}`
				)
		end
	elseif fieldType == "number" then
		if rule.Min ~= nil and not isFiniteNumber(rule.Min) then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo 'Min' de '{fieldLabel}' deve ser numero finito.`,
					endpointName,
					nil
				)
		end

		if rule.Max ~= nil and not isFiniteNumber(rule.Max) then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo 'Max' de '{fieldLabel}' deve ser numero finito.`,
					endpointName,
					nil
				)
		end

		if rule.Min ~= nil and rule.Max ~= nil and (rule.Min :: number) > (rule.Max :: number) then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Intervalo invalido em '{fieldLabel}': Min nao pode ser maior que Max.`,
					endpointName,
					nil
				)
		end

		if rule.IntegerOnly ~= nil and type(rule.IntegerOnly) ~= "boolean" then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo 'IntegerOnly' de '{fieldLabel}' deve ser booleano ou nil.`,
					endpointName,
					nil
				)
		end
	elseif fieldType == "table" then
		if not isInteger(rule.MaxKeys) or (rule.MaxKeys :: number) < 0 then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo tabela '{fieldLabel}' exige 'MaxKeys' explicito (inteiro >= 0).`,
					endpointName,
					`valor recebido: {tostring(rule.MaxKeys)}`
				)
		end

		if not isInteger(rule.MaxDepth) or (rule.MaxDepth :: number) < 1 then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo tabela '{fieldLabel}' exige 'MaxDepth' explicito (inteiro >= 1).`,
					endpointName,
					`valor recebido: {tostring(rule.MaxDepth)}`
				)
		end

		local hasFields = rule.Fields ~= nil
		local hasMapConfig = rule.KeyType ~= nil
			or rule.MaxKeyLength ~= nil
			or rule.KeyIntegerOnly ~= nil
			or rule.KeyMin ~= nil
			or rule.KeyMax ~= nil
			or rule.ValueRule ~= nil

		if hasFields and hasMapConfig then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo tabela '{fieldLabel}' deve definir 'Fields' OU mapa tipado ('KeyType'/'ValueRule'), nao ambos.`,
					endpointName,
					nil
				)
		end

		if not hasFields and not hasMapConfig then
			seen[rule] = nil
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Campo tabela '{fieldLabel}' exige esquema explicito ('Fields' ou 'KeyType' + 'ValueRule').`,
					endpointName,
					nil
				)
		end

		if hasFields then
			if type(rule.Fields) ~= "table" then
				seen[rule] = nil
				return false,
					NetworkContracts.CreateError(
						"INVALID_SCHEMA",
						`Campo 'Fields' de '{fieldLabel}' deve ser uma tabela.`,
						endpointName,
						nil
					)
			end
			if
				not isInteger(rule.MaxFieldNameLength)
				or (rule.MaxFieldNameLength :: number) < 0
			then
				seen[rule] = nil
				return false,
					NetworkContracts.CreateError(
						"INVALID_SCHEMA",
						`Objeto estruturado '{fieldLabel}' exige 'MaxFieldNameLength' explicito (inteiro >= 0).`,
						endpointName,
						`valor recebido: {tostring(rule.MaxFieldNameLength)}`
					)
			end
			local maxSubFieldNameLength = rule.MaxFieldNameLength :: number
			local fieldsTable = rule.Fields :: UnknownTable
			if seen[fieldsTable] then
				seen[rule] = nil
				return false,
					NetworkContracts.CreateError(
						"INVALID_SCHEMA",
						`Ciclo detectado em 'Fields' de '{fieldLabel}'.`,
						endpointName,
						nil
					)
			end
			seen[fieldsTable] = true

			for subFieldName, subRule in fieldsTable do
				if not isNonEmptyString(subFieldName) then
					seen[fieldsTable] = nil
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Nomes de campos em '{fieldLabel}.Fields' devem ser strings nao vazias.`,
							endpointName,
							nil
						)
				end

				if #(subFieldName :: string) > maxSubFieldNameLength then
					seen[fieldsTable] = nil
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Nome de campo declarado em '{fieldLabel}.Fields' excede 'MaxFieldNameLength' ({maxSubFieldNameLength}).`,
							endpointName,
							`tamanho declarado: {#(subFieldName :: string)}`
						)
				end

				local subOk, subErr = validateFieldRuleInternal(
					subRule,
					`{fieldLabel}.{subFieldName :: string}`,
					endpointName,
					seen
				)
				if not subOk then
					seen[fieldsTable] = nil
					seen[rule] = nil
					return false, subErr
				end
			end

			seen[fieldsTable] = nil
		else
			if rule.MaxFieldNameLength ~= nil then
				seen[rule] = nil
				return false,
					NetworkContracts.CreateError(
						"INVALID_SCHEMA",
						`Campo 'MaxFieldNameLength' em '{fieldLabel}' so se aplica a objetos estruturados com 'Fields'.`,
						endpointName,
						nil
					)
			end
			if type(rule.KeyType) ~= "string" or not VALID_KEY_TYPES[rule.KeyType] then
				seen[rule] = nil
				return false,
					NetworkContracts.CreateError(
						"INVALID_SCHEMA",
						`Campo tabela '{fieldLabel}' exige 'KeyType' explicito ('string' ou 'number').`,
						endpointName,
						`valor recebido: {tostring(rule.KeyType)}`
					)
			end

			if rule.KeyType == "string" then
				if not isInteger(rule.MaxKeyLength) or (rule.MaxKeyLength :: number) < 0 then
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Campo tabela '{fieldLabel}' com KeyType='string' exige 'MaxKeyLength' explicito (inteiro >= 0).`,
							endpointName,
							`valor recebido: {tostring(rule.MaxKeyLength)}`
						)
				end
			else
				if rule.MaxKeyLength ~= nil then
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Campo 'MaxKeyLength' em '{fieldLabel}' so se aplica quando KeyType='string'.`,
							endpointName,
							nil
						)
				end
				if rule.KeyIntegerOnly ~= nil and type(rule.KeyIntegerOnly) ~= "boolean" then
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Campo 'KeyIntegerOnly' em '{fieldLabel}' deve ser booleano ou nil.`,
							endpointName,
							nil
						)
				end
				if rule.KeyMin ~= nil and not isFiniteNumber(rule.KeyMin) then
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Campo 'KeyMin' em '{fieldLabel}' deve ser numero finito.`,
							endpointName,
							nil
						)
				end
				if rule.KeyMax ~= nil and not isFiniteNumber(rule.KeyMax) then
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Campo 'KeyMax' em '{fieldLabel}' deve ser numero finito.`,
							endpointName,
							nil
						)
				end
				if
					rule.KeyMin ~= nil
					and rule.KeyMax ~= nil
					and (rule.KeyMin :: number) > (rule.KeyMax :: number)
				then
					seen[rule] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_SCHEMA",
							`Intervalo invalido em '{fieldLabel}': KeyMin nao pode ser maior que KeyMax.`,
							endpointName,
							nil
						)
				end
			end

			if rule.ValueRule == nil then
				seen[rule] = nil
				return false,
					NetworkContracts.CreateError(
						"INVALID_SCHEMA",
						`Campo tabela '{fieldLabel}' exige 'ValueRule' explicito.`,
						endpointName,
						nil
					)
			end

			local valueRuleOk, valueRuleErr =
				validateFieldRuleInternal(rule.ValueRule, `{fieldLabel}.*`, endpointName, seen)
			if not valueRuleOk then
				seen[rule] = nil
				return false, valueRuleErr
			end
		end
	end

	seen[rule] = nil
	return true, nil
end

function NetworkContracts.ValidateSchema(
	schema: unknown,
	endpointName: string?
): (boolean, NetworkError?)
	if type(schema) ~= "table" then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				"RequestSchema deve ser uma tabela com 'Fields', 'MaxFields' e 'MaxRequestIdLength' explicitos.",
				endpointName,
				`tipo recebido: {type(schema)}`
			)
	end

	local candidate = schema :: UnknownTable
	if candidate.AllowUnknownFields ~= nil then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				"Campo 'AllowUnknownFields' nao e suportado: somente chaves declaradas no contrato sao permitidas.",
				endpointName,
				nil
			)
	end

	if type(candidate.Fields) ~= "table" then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				"Campo 'Fields' do RequestSchema deve ser uma tabela.",
				endpointName,
				nil
			)
	end

	if not isInteger(candidate.MaxFields) or (candidate.MaxFields :: number) < 0 then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				"Campo 'MaxFields' do RequestSchema e obrigatorio e deve ser um inteiro >= 0.",
				endpointName,
				`valor recebido: {tostring(candidate.MaxFields)}`
			)
	end

	if
		not isInteger(candidate.MaxFieldNameLength)
		or (candidate.MaxFieldNameLength :: number) < 0
	then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				"Campo 'MaxFieldNameLength' do RequestSchema e obrigatorio e deve ser um inteiro >= 0.",
				endpointName,
				`valor recebido: {tostring(candidate.MaxFieldNameLength)}`
			)
	end

	if
		not isInteger(candidate.MaxRequestIdLength)
		or (candidate.MaxRequestIdLength :: number) < 0
	then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				"Campo 'MaxRequestIdLength' do RequestSchema e obrigatorio e deve ser um inteiro >= 0.",
				endpointName,
				`valor recebido: {tostring(candidate.MaxRequestIdLength)}`
			)
	end

	local maxRootFieldNameLength = candidate.MaxFieldNameLength :: number
	local seen: { [UnknownTable]: boolean } = {
		[candidate] = true,
	}
	local fieldsTable = candidate.Fields :: UnknownTable
	seen[fieldsTable] = true

	for fieldName, ruleValue in fieldsTable do
		if not isNonEmptyString(fieldName) then
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					"Nomes de campos em RequestSchema.Fields devem ser strings nao vazias.",
					endpointName,
					nil
				)
		end

		if #(fieldName :: string) > maxRootFieldNameLength then
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Nome de campo declarado em RequestSchema.Fields excede 'MaxFieldNameLength' ({maxRootFieldNameLength}).`,
					endpointName,
					`tamanho declarado: {#(fieldName :: string)}`
				)
		end

		local ruleOk, ruleErr =
			validateFieldRuleInternal(ruleValue, fieldName :: string, endpointName, seen)
		if not ruleOk then
			return false, ruleErr
		end
	end

	return true, nil
end

function NetworkContracts.ValidateEndpointContract(contract: unknown): (boolean, NetworkError?)
	if type(contract) ~= "table" then
		return false,
			NetworkContracts.CreateError(
				"INVALID_ENDPOINT",
				"Contrato de endpoint deve ser uma tabela.",
				nil,
				`tipo recebido: {type(contract)}`
			)
	end

	local candidate = contract :: UnknownTable
	if not isValidEndpointName(candidate.Name) then
		return false,
			NetworkContracts.CreateError(
				"INVALID_ENDPOINT",
				"Nome do endpoint invalido: esperado identificador nao vazio [A-Za-z0-9_.-].",
				nil,
				`valor recebido: {tostring(candidate.Name)}`
			)
	end

	local endpointName = candidate.Name :: string
	if candidate.Kind ~= "RemoteEvent" then
		return false,
			NetworkContracts.CreateError(
				"INVALID_ENDPOINT",
				"Kind do endpoint invalido: apenas 'RemoteEvent' e suportado nesta entrega.",
				endpointName,
				`valor recebido: {tostring(candidate.Kind)}`
			)
	end

	if type(candidate.Direction) ~= "string" or not VALID_DIRECTIONS[candidate.Direction] then
		return false,
			NetworkContracts.CreateError(
				"INVALID_DIRECTION",
				"Direcao do endpoint invalida: esperado ClientToServer, ServerToClient ou Bidirectional.",
				endpointName,
				`valor recebido: {tostring(candidate.Direction)}`
			)
	end

	local acceptsClientInput = candidate.Direction == "ClientToServer"
		or candidate.Direction == "Bidirectional"

	if acceptsClientInput then
		if candidate.RateLimit == nil then
			return false,
				NetworkContracts.CreateError(
					"INVALID_RATE_LIMIT",
					"Endpoints que recebem chamadas do cliente exigem configuracao explicita de RateLimit.",
					endpointName,
					nil
				)
		end
		local rateOk, rateErr =
			NetworkContracts.ValidateRateLimit(candidate.RateLimit, endpointName)
		if not rateOk then
			return false, rateErr
		end

		if candidate.RequestSchema == nil then
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					"Endpoints que recebem chamadas do cliente exigem RequestSchema explicito com limites de tamanho.",
					endpointName,
					nil
				)
		end
		local schemaOk, schemaErr =
			NetworkContracts.ValidateSchema(candidate.RequestSchema, endpointName)
		if not schemaOk then
			return false, schemaErr
		end
	else
		if candidate.RateLimit ~= nil then
			local rateOk, rateErr =
				NetworkContracts.ValidateRateLimit(candidate.RateLimit, endpointName)
			if not rateOk then
				return false, rateErr
			end
		end
		if candidate.RequestSchema ~= nil then
			local schemaOk, schemaErr =
				NetworkContracts.ValidateSchema(candidate.RequestSchema, endpointName)
			if not schemaOk then
				return false, schemaErr
			end
		end
	end

	return true, nil
end

function NetworkContracts.ValidateRequestId(
	requestId: unknown,
	maxRequestIdLength: number,
	endpointName: string?
): (boolean, NetworkError?)
	if requestId == nil then
		return true, nil
	end

	if not isInteger(maxRequestIdLength) or maxRequestIdLength < 0 then
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				"Limite 'MaxRequestIdLength' invalido: esperado inteiro >= 0.",
				endpointName,
				`valor recebido: {tostring(maxRequestIdLength)}`
			)
	end

	if maxRequestIdLength == 0 then
		return false,
			NetworkContracts.CreateError(
				"INVALID_PAYLOAD",
				"Campo 'RequestId' nao e aceito neste endpoint (MaxRequestIdLength = 0).",
				endpointName,
				nil
			)
	end

	if not isNonEmptyString(requestId) then
		return false,
			NetworkContracts.CreateError(
				"INVALID_PAYLOAD",
				"Campo opcional 'RequestId' deve ser uma string nao vazia.",
				endpointName,
				`tipo recebido: {type(requestId)}`
			)
	end

	local idStr = requestId :: string
	if #idStr > maxRequestIdLength then
		return false,
			NetworkContracts.CreateError(
				"INVALID_PAYLOAD",
				`Campo 'RequestId' excede tamanho maximo de {maxRequestIdLength} caractere(s).`,
				endpointName,
				`tamanho recebido: {#idStr}`
			)
	end

	return true, nil
end

function NetworkContracts.ValidateRequestEnvelope(
	rawEnvelope: unknown,
	maxRequestIdLength: number,
	endpointName: string?
): (boolean, RequestEnvelope?, NetworkError?)
	if type(rawEnvelope) ~= "table" then
		return false,
			nil,
			NetworkContracts.CreateError(
				"INVALID_PAYLOAD",
				"Envelope de requisicao deve ser uma tabela.",
				endpointName,
				`tipo recebido: {type(rawEnvelope)}`
			)
	end

	local envelope = rawEnvelope :: UnknownTable
	for key in envelope do
		if key ~= "Payload" and key ~= "RequestId" then
			local detail = if type(key) == "string"
				then `tamanho do nome recebido: {#(key :: string)}`
				else `tipo de chave recebido: {type(key)}`
			return false,
				nil,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					"Campo nao permitido no envelope de requisicao.",
					endpointName,
					detail
				)
		end
	end

	if type(envelope.Payload) ~= "table" then
		return false,
			nil,
			NetworkContracts.CreateError(
				"INVALID_PAYLOAD",
				"Campo 'Payload' do envelope deve ser uma tabela.",
				endpointName,
				`tipo recebido: {type(envelope.Payload)}`
			)
	end

	local idOk, idErr =
		NetworkContracts.ValidateRequestId(envelope.RequestId, maxRequestIdLength, endpointName)
	if not idOk then
		return false, nil, idErr
	end

	return true,
		{
			Payload = envelope.Payload :: { [string]: unknown },
			RequestId = envelope.RequestId :: string?,
		},
		nil
end

local function validateValueAgainstRule(
	value: unknown,
	rule: PayloadFieldRule,
	fieldPath: string,
	endpointName: string?,
	parentRemainingDepth: number?,
	ancestors: { [UnknownTable]: boolean }
): (boolean, NetworkError?)
	if type(value) ~= rule.Type then
		return false,
			NetworkContracts.CreateError(
				"INVALID_PAYLOAD",
				`Campo '{fieldPath}' esperava tipo '{rule.Type}', mas recebeu '{type(value)}'.`,
				endpointName,
				nil
			)
	end

	if rule.Type == "string" then
		local strValue = value :: string
		local maxLength = rule.MaxLength
		if not isInteger(maxLength) or (maxLength :: number) < 0 then
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Regra string de '{fieldPath}' sem MaxLength explicito valido.`,
					endpointName,
					nil
				)
		end
		if #strValue > (maxLength :: number) then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Campo '{fieldPath}' excede tamanho maximo de {maxLength :: number} caractere(s).`,
					endpointName,
					`tamanho recebido: {#strValue}`
				)
		end
		return true, nil
	elseif rule.Type == "number" then
		local numValue = value :: number
		if not isFiniteNumber(numValue) then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Campo numerico '{fieldPath}' deve ser finito (NaN/infinito rejeitados).`,
					endpointName,
					nil
				)
		end
		if rule.IntegerOnly and not isInteger(numValue) then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Campo '{fieldPath}' deve ser um numero inteiro.`,
					endpointName,
					`valor recebido: {tostring(numValue)}`
				)
		end
		if rule.Min ~= nil and numValue < rule.Min then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Campo '{fieldPath}' abaixo do minimo permitido ({rule.Min}).`,
					endpointName,
					`valor recebido: {tostring(numValue)}`
				)
		end
		if rule.Max ~= nil and numValue > rule.Max then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Campo '{fieldPath}' acima do maximo permitido ({rule.Max}).`,
					endpointName,
					`valor recebido: {tostring(numValue)}`
				)
		end
		return true, nil
	elseif rule.Type == "boolean" then
		return true, nil
	elseif rule.Type == "table" then
		local maxKeys = rule.MaxKeys
		local ruleMaxDepth = rule.MaxDepth
		if
			not isInteger(maxKeys)
			or (maxKeys :: number) < 0
			or not isInteger(ruleMaxDepth)
			or (ruleMaxDepth :: number) < 1
		then
			return false,
				NetworkContracts.CreateError(
					"INVALID_SCHEMA",
					`Tabela '{fieldPath}' rejeitada por nao possuir limites explicitos (MaxKeys/MaxDepth).`,
					endpointName,
					nil
				)
		end

		local effectiveDepth = if parentRemainingDepth ~= nil
			then math.min(parentRemainingDepth - 1, ruleMaxDepth :: number)
			else ruleMaxDepth :: number

		if effectiveDepth < 1 then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Campo '{fieldPath}' excede a profundidade maxima permitida pelo contrato.`,
					endpointName,
					nil
				)
		end

		local nestedTable = value :: UnknownTable
		if ancestors[nestedTable] then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Referencia ciclica nao permitida no campo '{fieldPath}'.`,
					endpointName,
					nil
				)
		end

		ancestors[nestedTable] = true
		local entryCount = 0

		if rule.Fields ~= nil then
			local maxFieldNameLength = rule.MaxFieldNameLength
			if not isInteger(maxFieldNameLength) or (maxFieldNameLength :: number) < 0 then
				ancestors[nestedTable] = nil
				return false,
					NetworkContracts.CreateError(
						"INVALID_SCHEMA",
						`Objeto estruturado '{fieldPath}' exige MaxFieldNameLength explicito (inteiro >= 0).`,
						endpointName,
						nil
					)
			end
			local maxNameLen = maxFieldNameLength :: number
			local fields = rule.Fields
			for nestedKey in nestedTable do
				entryCount += 1
				if entryCount > (maxKeys :: number) then
					ancestors[nestedTable] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_PAYLOAD",
							`Campo '{fieldPath}' excede o maximo de {maxKeys :: number} entrada(s).`,
							endpointName,
							`entradas recebidas: >{maxKeys :: number}`
						)
				end
				if type(nestedKey) ~= "string" then
					ancestors[nestedTable] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_PAYLOAD",
							`Todas as chaves de '{fieldPath}' devem ser strings.`,
							endpointName,
							`tipo de chave recebido: {type(nestedKey)}`
						)
				end
				local keyStr = nestedKey :: string
				if #keyStr > maxNameLen then
					ancestors[nestedTable] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_PAYLOAD",
							`Nome de campo em '{fieldPath}' excede tamanho maximo de {maxNameLen} caractere(s).`,
							endpointName,
							`tamanho recebido: {#keyStr}`
						)
				end
				if fields[keyStr] == nil then
					ancestors[nestedTable] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_PAYLOAD",
							`Campo nao permitido em '{fieldPath}': '{keyStr}'.`,
							endpointName,
							nil
						)
				end
			end

			for subFieldName, subRule in fields do
				local subValue = nestedTable[subFieldName]
				local subPath = `{fieldPath}.{subFieldName}`
				if subValue == nil then
					if subRule.Required then
						ancestors[nestedTable] = nil
						return false,
							NetworkContracts.CreateError(
								"INVALID_PAYLOAD",
								`Campo obrigatorio ausente no payload: '{subPath}'.`,
								endpointName,
								nil
							)
					end
				else
					local subOk, subErr = validateValueAgainstRule(
						subValue,
						subRule,
						subPath,
						endpointName,
						effectiveDepth,
						ancestors
					)
					if not subOk then
						ancestors[nestedTable] = nil
						return false, subErr
					end
				end
			end

			ancestors[nestedTable] = nil
			return true, nil
		elseif rule.KeyType ~= nil and rule.ValueRule ~= nil then
			local keyType = rule.KeyType :: TableKeyType
			local valueRule = rule.ValueRule :: PayloadFieldRule

			for nestedKey, nestedValue in nestedTable do
				entryCount += 1
				if entryCount > (maxKeys :: number) then
					ancestors[nestedTable] = nil
					return false,
						NetworkContracts.CreateError(
							"INVALID_PAYLOAD",
							`Campo '{fieldPath}' excede o maximo de {maxKeys :: number} entrada(s).`,
							endpointName,
							`entradas recebidas: >{maxKeys :: number}`
						)
				end

				if keyType == "string" then
					if type(nestedKey) ~= "string" then
						ancestors[nestedTable] = nil
						return false,
							NetworkContracts.CreateError(
								"INVALID_PAYLOAD",
								`Chave em '{fieldPath}' deve ser do tipo 'string'.`,
								endpointName,
								`tipo recebido: {type(nestedKey)}`
							)
					end
					local maxKeyLen = rule.MaxKeyLength
					if not isInteger(maxKeyLen) or (maxKeyLen :: number) < 0 then
						ancestors[nestedTable] = nil
						return false,
							NetworkContracts.CreateError(
								"INVALID_SCHEMA",
								`Tabela '{fieldPath}' exige MaxKeyLength explicito (inteiro >= 0).`,
								endpointName,
								nil
							)
					end
					if #(nestedKey :: string) > (maxKeyLen :: number) then
						ancestors[nestedTable] = nil
						return false,
							NetworkContracts.CreateError(
								"INVALID_PAYLOAD",
								`Chave em '{fieldPath}' excede tamanho maximo de {maxKeyLen :: number} caractere(s).`,
								endpointName,
								`tamanho recebido: {#(nestedKey :: string)}`
							)
					end
				else
					if not isFiniteNumber(nestedKey) then
						ancestors[nestedTable] = nil
						local keyDetail = if type(nestedKey) == "number"
							then `valor recebido: {tostring(nestedKey)}`
							else `tipo recebido: {type(nestedKey)}`
						return false,
							NetworkContracts.CreateError(
								"INVALID_PAYLOAD",
								`Chave em '{fieldPath}' deve ser um numero finito.`,
								endpointName,
								keyDetail
							)
					end
					local numKey = nestedKey :: number
					if rule.KeyIntegerOnly and not isInteger(numKey) then
						ancestors[nestedTable] = nil
						return false,
							NetworkContracts.CreateError(
								"INVALID_PAYLOAD",
								`Chave numerica em '{fieldPath}' deve ser inteira.`,
								endpointName,
								`valor recebido: {tostring(numKey)}`
							)
					end
					if rule.KeyMin ~= nil and numKey < rule.KeyMin then
						ancestors[nestedTable] = nil
						return false,
							NetworkContracts.CreateError(
								"INVALID_PAYLOAD",
								`Chave numerica em '{fieldPath}' abaixo do minimo ({rule.KeyMin}).`,
								endpointName,
								`valor recebido: {tostring(numKey)}`
							)
					end
					if rule.KeyMax ~= nil and numKey > rule.KeyMax then
						ancestors[nestedTable] = nil
						return false,
							NetworkContracts.CreateError(
								"INVALID_PAYLOAD",
								`Chave numerica em '{fieldPath}' acima do maximo ({rule.KeyMax}).`,
								endpointName,
								`valor recebido: {tostring(numKey)}`
							)
					end
				end

				local entryPath = `{fieldPath}[{tostring(nestedKey)}]`
				local valOk, valErr = validateValueAgainstRule(
					nestedValue,
					valueRule,
					entryPath,
					endpointName,
					effectiveDepth,
					ancestors
				)
				if not valOk then
					ancestors[nestedTable] = nil
					return false, valErr
				end
			end

			ancestors[nestedTable] = nil
			return true, nil
		end

		ancestors[nestedTable] = nil
		return false,
			NetworkContracts.CreateError(
				"INVALID_SCHEMA",
				`Tabela '{fieldPath}' rejeitada por nao possuir esquema interno explicito.`,
				endpointName,
				nil
			)
	end

	return false,
		NetworkContracts.CreateError(
			"INVALID_PAYLOAD",
			`Tipo de regra nao suportado em '{fieldPath}'.`,
			endpointName,
			nil
		)
end

function NetworkContracts.ValidatePayload(
	payload: unknown,
	schema: PayloadSchema,
	endpointName: string?
): (boolean, NetworkError?)
	local schemaOk, schemaErr = NetworkContracts.ValidateSchema(schema, endpointName)
	if not schemaOk then
		return false, schemaErr
	end

	if type(payload) ~= "table" then
		return false,
			NetworkContracts.CreateError(
				"INVALID_PAYLOAD",
				"Payload deve ser uma tabela.",
				endpointName,
				`tipo recebido: {type(payload)}`
			)
	end

	local data = payload :: UnknownTable
	local ancestors: { [UnknownTable]: boolean } = {
		[data] = true,
	}
	local fieldCount = 0

	for key in data do
		fieldCount += 1
		if fieldCount > schema.MaxFields then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Payload excede o limite maximo de {schema.MaxFields} campo(s).`,
					endpointName,
					`campos recebidos: >{schema.MaxFields}`
				)
		end

		if type(key) ~= "string" then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					"Todas as chaves do payload devem ser strings.",
					endpointName,
					`tipo de chave recebido: {type(key)}`
				)
		end

		local keyStr = key :: string
		if #keyStr > schema.MaxFieldNameLength then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Nome de campo no payload excede tamanho maximo de {schema.MaxFieldNameLength} caractere(s).`,
					endpointName,
					`tamanho recebido: {#keyStr}`
				)
		end

		if schema.Fields[keyStr] == nil then
			return false,
				NetworkContracts.CreateError(
					"INVALID_PAYLOAD",
					`Campo nao permitido no payload: '{keyStr}'.`,
					endpointName,
					nil
				)
		end
	end

	for fieldName, rule in schema.Fields do
		local value = data[fieldName]
		if value == nil then
			if rule.Required then
				return false,
					NetworkContracts.CreateError(
						"INVALID_PAYLOAD",
						`Campo obrigatorio ausente no payload: '{fieldName}'.`,
						endpointName,
						nil
					)
			end
		else
			local valueOk, valueErr =
				validateValueAgainstRule(value, rule, fieldName, endpointName, nil, ancestors)
			if not valueOk then
				return false, valueErr
			end
		end
	end

	return true, nil
end

return table.freeze(NetworkContracts)
