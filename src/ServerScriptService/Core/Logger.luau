--!strict

--[=[
	Sistema de logging estruturado, contexto de erros e rastreamento de operacoes
	(ARC-006 — Logging e diagnostico).

	Modulo proprietario: `ServerScriptService/Core/Logger`.

	Responsabilidades:
	- Emitir registros estruturados e imutaveis (`LogEntry`) com niveis de severidade
	  (`Debug`, `Info`, `Warn`, `Error`, `Critical`), timestamp, ambiente, modulo, operacao,
	  `TraceId`, contexto sanitizado e `ErrorContext`.
	- Sanitizar e redigir automaticamente campos sensiveis (tokens, senhas, chaves de API,
	  cookies, segredos literais) e limitar tamanho/profundidade/chaves de contexto (TDD §19.3).
	- Rastrear operacoes (`StartOperation` / `TraceOperation`) medindo duracao em ms, status
	  (`Started`, `Succeeded`, `Failed`) e `TraceId` sem bloquear nem derrubar o servidor.
	- Respeitar o uso do Roblox (`print` para Debug/Info, `warn` para Warn/Error/Critical),
	  protegendo todos os sinks com `pcall` e mantendo ring buffers limitados em memoria.
	- Fornecer adaptadores diretos de integracao com `ServerConfig` (ARC-005), `GameCore`
	  (ARC-002), `NetworkServer` (ARC-003) e `EventBus` (ARC-004).
]=]

export type LogLevel = "Debug" | "Info" | "Warn" | "Error" | "Critical"

export type ErrorContext = {
	Code: string,
	Module: string?,
	Operation: string?,
	Detail: string?,
	TraceId: string?,
	Metadata: { [string]: unknown }?,
}

export type LogEntry = {
	Id: string,
	Timestamp: number,
	Environment: string,
	Level: LogLevel,
	Module: string,
	Message: string,
	Operation: string?,
	TraceId: string?,
	ErrorContext: ErrorContext?,
	Context: { [string]: unknown }?,
}

export type OperationStatus = "Started" | "Succeeded" | "Failed"

export type OperationTraceRecord = {
	TraceId: string,
	Module: string,
	Operation: string,
	Status: OperationStatus,
	StartedAt: number,
	EndedAt: number?,
	DurationMs: number?,
	ErrorCode: string?,
	ErrorDetail: string?,
	Context: { [string]: unknown }?,
}

export type OperationSpan = {
	TraceId: string,
	Module: string,
	Operation: string,
	IsClosed: () -> boolean,
	Succeed: (extraContext: { [string]: unknown }?) -> OperationTraceRecord,
	Fail: (
		errorContext: ErrorContext,
		extraContext: { [string]: unknown }?
	) -> OperationTraceRecord,
	GetRecord: () -> OperationTraceRecord,
}

export type LogSink = (entry: LogEntry, formattedLine: string) -> ()

export type LogCounts = {
	Debug: number,
	Info: number,
	Warn: number,
	Error: number,
	Critical: number,
	DroppedBelowMinLevel: number,
	SinkFailures: number,
}

export type LoggerOptions = {
	Environment: string?,
	MinLevel: LogLevel?,
	MaxBufferEntries: number?,
	MaxMessageLength: number?,
	MaxContextDepth: number?,
	MaxContextKeys: number?,
	IncludeTimestamps: boolean?,
	MirrorToRobloxOutput: boolean?,
	AllowTraceRecording: boolean?,
	MaxRecentTraces: number?,
	Clock: (() -> number)?,
	MonotonicClock: (() -> number)?,
	IdGenerator: (() -> string)?,
	TraceIdGenerator: (() -> string)?,
	Sinks: { LogSink }?,
}

export type ConfigSnapshotLike = {
	Environment: string,
	Logging: {
		MinLevel: LogLevel,
		MaxBufferEntries: number,
		MaxMessageLength: number,
		MaxContextDepth: number,
		MaxContextKeys: number,
		IncludeTimestamps: boolean,
		MirrorToRobloxOutput: boolean,
	},
	Diagnostics: {
		AllowDevTools: boolean,
		AllowTraceRecording: boolean,
		MaxRecentTraces: number,
	},
	FeatureFlags: { [string]: boolean }?,
}

export type CoreErrorLike = {
	Code: string,
	Phase: string,
	ServiceName: string?,
	Message: string,
	Detail: string?,
}

export type NetworkErrorLike = {
	Code: string,
	Endpoint: string?,
	Message: string,
	Detail: string?,
}

export type EventErrorLike = {
	Code: string,
	EventType: string?,
	EventId: string?,
	SubscriberId: string?,
	Message: string,
	Detail: string?,
}

export type EventEnvelopeLike = {
	Id: string,
	Type: string,
	Version: number,
	Origin: string,
	Timestamp: number,
	Scope: string,
	Payload: { [string]: unknown },
}

export type EventContractLike = {
	Type: string,
	Version: number,
	Scope: string,
	Important: boolean?,
}

export type ScopedLogger = {
	Module: string,
	Debug: (
		message: string,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> LogEntry?,
	Info: (
		message: string,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> LogEntry?,
	Warn: (
		message: string,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> LogEntry?,
	Error: (
		message: string,
		errorContext: ErrorContext?,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> LogEntry?,
	Critical: (
		message: string,
		errorContext: ErrorContext?,
		context: { [string]: unknown }?,
		operation: string?,
		traceId: string?
	) -> LogEntry?,
	StartOperation: (
		operationName: string,
		context: { [string]: unknown }?,
		existingTraceId: string?
	) -> OperationSpan,
	TraceOperation: <T>(
		operationName: string,
		fn: (traceId: string) -> T,
		context: { [string]: unknown }?,
		existingTraceId: string?
	) -> (boolean, T | string, OperationTraceRecord),
}

type UnknownTable = { [unknown]: unknown }

type LoggerFields = {
	_environment: string,
	_minLevel: LogLevel,
	_minSeverity: number,
	_maxBufferEntries: number,
	_maxMessageLength: number,
	_maxContextDepth: number,
	_maxContextKeys: number,
	_includeTimestamps: boolean,
	_mirrorToRobloxOutput: boolean,
	_allowTraceRecording: boolean,
	_maxRecentTraces: number,
	_clock: () -> number,
	_monotonicClock: () -> number,
	_idGenerator: () -> string,
	_traceIdGenerator: () -> string,
	_sinks: { LogSink },
	_logBuffer: { LogEntry },
	_traceBuffer: { OperationTraceRecord },
	_counts: {
		Debug: number,
		Info: number,
		Warn: number,
		Error: number,
		Critical: number,
		DroppedBelowMinLevel: number,
		SinkFailures: number,
	},
}

local LEVEL_SEVERITY: { [string]: number } = table.freeze({
	Debug = 1,
	Info = 2,
	Warn = 3,
	Error = 4,
	Critical = 5,
})

local LEVEL_LABELS: { [string]: string } = table.freeze({
	Debug = "DEBUG",
	Info = "INFO",
	Warn = "WARN",
	Error = "ERROR",
	Critical = "CRITICAL",
})

local SENSITIVE_KEY_TOKENS: { string } = table.freeze({
	"password",
	"passwd",
	"secret",
	"token",
	"apikey",
	"api_key",
	"cookie",
	"roblosecurity",
	"authorization",
	"credential",
	"privatekey",
	"private_key",
	"sessionid",
	"session_id",
})

local SECRET_VALUE_PATTERNS: { string } = table.freeze({
	"_|WARNING:%-DO%-NOT%-SHARE%-THIS%.%-%-",
	"ghp_[%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w]",
	"github_pat_[%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_][%w_]",
	"AKIA[0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z]",
	"%-%-%-%-%-BEGIN [A-Z ]*PRIVATE KEY%-%-%-%-%-",
})

local LoggerMethods = {}
LoggerMethods.__index = LoggerMethods

type InternalLogger = typeof(setmetatable({} :: LoggerFields, LoggerMethods))

export type LoggerInstance = InternalLogger

local Logger = {}

Logger.LEVELS = table.freeze({
	Debug = "Debug" :: LogLevel,
	Info = "Info" :: LogLevel,
	Warn = "Warn" :: LogLevel,
	Error = "Error" :: LogLevel,
	Critical = "Critical" :: LogLevel,
})

local function isFiniteNumber(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isNonEmptyString(value: unknown): boolean
	if type(value) ~= "string" then
		return false
	end
	return string.match(value, "%S") ~= nil
end

local function isSensitiveKey(key: string): boolean
	local lower = string.lower(key)
	for _, token in SENSITIVE_KEY_TOKENS do
		if string.find(lower, token, 1, true) ~= nil then
			return true
		end
	end
	return false
end

local function containsSecretPattern(text: string): boolean
	for _, pattern in SECRET_VALUE_PATTERNS do
		if string.find(text, pattern) ~= nil then
			return true
		end
	end
	return false
end

local function sanitizeString(text: string, maxLength: number): string
	if containsSecretPattern(text) then
		return "[REDACTED_SECRET]"
	end
	local singleLine = string.gsub(text, "[\r\n]+", " ")
	if #singleLine > maxLength then
		local cutoff = math.max(1, maxLength - 3)
		return `{string.sub(singleLine, 1, cutoff)}...`
	end
	return singleLine
end

local function sanitizeValue(
	value: unknown,
	maxStringLength: number,
	remainingDepth: number,
	maxKeys: number,
	ancestors: { [UnknownTable]: boolean }
): unknown
	local valueType = type(value)
	if valueType == "string" then
		return sanitizeString(value :: string, maxStringLength)
	elseif valueType == "number" then
		if isFiniteNumber(value) then
			return value
		end
		return tostring(value)
	elseif valueType == "boolean" or valueType == "nil" then
		return value
	elseif valueType == "table" then
		local src = value :: UnknownTable
		if ancestors[src] then
			return "[CYCLE]"
		end
		if remainingDepth <= 0 then
			return "[MAX_DEPTH]"
		end

		ancestors[src] = true
		local sanitized: { [string]: unknown } = {}
		local count = 0
		for rawKey, rawVal in src do
			count += 1
			if count > maxKeys then
				sanitized["_truncated"] = true
				break
			end
			local keyStr = sanitizeString(tostring(rawKey), 64)
			if isSensitiveKey(keyStr) then
				sanitized[keyStr] = "[REDACTED]"
			else
				sanitized[keyStr] =
					sanitizeValue(rawVal, maxStringLength, remainingDepth - 1, maxKeys, ancestors)
			end
		end
		ancestors[src] = nil
		return table.freeze(sanitized)
	else
		return `[{valueType}]`
	end
end

local function sanitizeContextMap(
	context: { [string]: unknown }?,
	self: InternalLogger
): { [string]: unknown }?
	if context == nil or type(context) ~= "table" then
		return nil
	end
	local sanitized = sanitizeValue(
		context,
		self._maxMessageLength,
		self._maxContextDepth,
		self._maxContextKeys,
		{}
	)
	if type(sanitized) == "table" then
		return sanitized :: { [string]: unknown }
	end
	return nil
end

local function sanitizeErrorContext(
	errorContext: ErrorContext?,
	self: InternalLogger
): ErrorContext?
	if errorContext == nil or type(errorContext) ~= "table" then
		return nil
	end

	local code = if isNonEmptyString(errorContext.Code)
		then sanitizeString(errorContext.Code, 64)
		else "UNKNOWN_ERROR"
	local moduleName = if isNonEmptyString(errorContext.Module)
		then sanitizeString(errorContext.Module :: string, 64)
		else nil
	local operation = if isNonEmptyString(errorContext.Operation)
		then sanitizeString(errorContext.Operation :: string, 64)
		else nil
	local detail = if isNonEmptyString(errorContext.Detail)
		then sanitizeString(errorContext.Detail :: string, self._maxMessageLength)
		else nil
	local traceId = if isNonEmptyString(errorContext.TraceId)
		then sanitizeString(errorContext.TraceId :: string, 64)
		else nil
	local metadata = sanitizeContextMap(errorContext.Metadata, self)

	return table.freeze({
		Code = code,
		Module = moduleName,
		Operation = operation,
		Detail = detail,
		TraceId = traceId,
		Metadata = metadata,
	})
end

local function serializeCompactContext(context: { [string]: unknown }): string
	local keys: { string } = {}
	for key in context do
		table.insert(keys, key)
	end
	table.sort(keys)

	local parts: { string } = table.create(#keys)
	for _, key in keys do
		local val = context[key]
		local rendered: string
		if type(val) == "table" then
			rendered = "{" .. serializeCompactContext(val :: { [string]: unknown }) .. "}"
		else
			rendered = tostring(val)
		end
		table.insert(parts, `{key}={rendered}`)
	end
	return table.concat(parts, ", ")
end

local function appendRingBuffer<T>(buffer: { T }, item: T, maxEntries: number)
	if maxEntries <= 0 then
		return
	end
	if #buffer >= maxEntries then
		table.remove(buffer, 1)
	end
	table.insert(buffer, item)
end

local function getTimestampSafe(clock: () -> number): number
	local ok, value = pcall(clock)
	if ok and isFiniteNumber(value) then
		return value :: number
	end
	return 0
end

local function getIdSafe(generator: () -> string, fallbackPrefix: string): string
	local ok, value = pcall(generator)
	if ok and isNonEmptyString(value) then
		return value :: string
	end
	return `{fallbackPrefix}-fallback`
end

function Logger.IsValidLevel(level: unknown): boolean
	return type(level) == "string" and LEVEL_SEVERITY[level] ~= nil
end

function Logger.CompareLevels(left: LogLevel, right: LogLevel): number
	local leftSev = LEVEL_SEVERITY[left] or 0
	local rightSev = LEVEL_SEVERITY[right] or 0
	if leftSev < rightSev then
		return -1
	elseif leftSev > rightSev then
		return 1
	end
	return 0
end

function Logger.FormatEntry(entry: LogEntry, includeTimestamps: boolean?): string
	local showTime = includeTimestamps ~= false
	local timeSegment = if showTime then `[{entry.Timestamp}]` else ""
	local levelLabel = LEVEL_LABELS[entry.Level] or string.upper(tostring(entry.Level))
	local opSegment = if entry.Operation ~= nil then `[op={entry.Operation}]` else ""
	local traceSegment = if entry.TraceId ~= nil then `[trace={entry.TraceId}]` else ""
	local codeSegment = if entry.ErrorContext ~= nil then `[code={entry.ErrorContext.Code}]` else ""

	local line =
		`{timeSegment}[{entry.Environment}][{levelLabel}][{entry.Module}]{opSegment}{traceSegment}{codeSegment} {entry.Message}`

	if entry.ErrorContext ~= nil and entry.ErrorContext.Detail ~= nil then
		line = `{line} | detail={entry.ErrorContext.Detail}`
	end
	if entry.Context ~= nil and next(entry.Context) ~= nil then
		line = `{line} | ctx=` .. "{" .. serializeCompactContext(entry.Context) .. "}"
	end

	return line
end

local function emitToRobloxOutput(level: LogLevel, formattedLine: string)
	if level == "Debug" or level == "Info" then
		pcall(print, formattedLine)
	else
		pcall(warn, formattedLine)
	end
end

function LoggerMethods.GetEnvironment(self: InternalLogger): string
	return self._environment
end

function LoggerMethods.GetMinLevel(self: InternalLogger): LogLevel
	return self._minLevel
end

function LoggerMethods.IsLevelEnabled(self: InternalLogger, level: LogLevel): boolean
	local severity = LEVEL_SEVERITY[level]
	if severity == nil then
		return false
	end
	return severity >= self._minSeverity
end

function LoggerMethods.AddSink(self: InternalLogger, sink: LogSink)
	if type(sink) ~= "function" then
		error("[Logger] Sink deve ser uma funcao (entry, formattedLine) -> ().")
	end
	table.insert(self._sinks, sink)
end

function LoggerMethods.Log(
	self: InternalLogger,
	level: LogLevel,
	moduleName: string,
	message: string,
	context: { [string]: unknown }?,
	errorContext: ErrorContext?,
	operation: string?,
	traceId: string?
): LogEntry?
	local severity = LEVEL_SEVERITY[level]
	if severity == nil then
		level = "Error"
		severity = LEVEL_SEVERITY.Error
	end

	if severity < self._minSeverity then
		self._counts.DroppedBelowMinLevel += 1
		return nil
	end

	local safeModule = if isNonEmptyString(moduleName)
		then sanitizeString(moduleName, 64)
		else "UnknownModule"
	local safeMessage = if type(message) == "string"
		then sanitizeString(message, self._maxMessageLength)
		else sanitizeString(tostring(message), self._maxMessageLength)
	local safeOp = if isNonEmptyString(operation)
		then sanitizeString(operation :: string, 64)
		else nil
	local safeTraceId = if isNonEmptyString(traceId)
		then sanitizeString(traceId :: string, 64)
		elseif errorContext ~= nil and isNonEmptyString(errorContext.TraceId) then sanitizeString(
			errorContext.TraceId :: string,
			64
		)
		else nil

	local entry: LogEntry = table.freeze({
		Id = getIdSafe(self._idGenerator, "log"),
		Timestamp = getTimestampSafe(self._clock),
		Environment = self._environment,
		Level = level,
		Module = safeModule,
		Message = safeMessage,
		Operation = safeOp,
		TraceId = safeTraceId,
		ErrorContext = sanitizeErrorContext(errorContext, self),
		Context = sanitizeContextMap(context, self),
	})

	if level == "Debug" then
		self._counts.Debug += 1
	elseif level == "Info" then
		self._counts.Info += 1
	elseif level == "Warn" then
		self._counts.Warn += 1
	elseif level == "Error" then
		self._counts.Error += 1
	elseif level == "Critical" then
		self._counts.Critical += 1
	end

	appendRingBuffer(self._logBuffer, entry, self._maxBufferEntries)

	local formatted = Logger.FormatEntry(entry, self._includeTimestamps)

	if self._mirrorToRobloxOutput then
		emitToRobloxOutput(level, formatted)
	end

	for _, sink in self._sinks do
		local sinkOk, sinkErr = pcall(sink, entry, formatted)
		if not sinkOk then
			self._counts.SinkFailures += 1
			if self._mirrorToRobloxOutput then
				pcall(
					warn,
					`[Logger][SinkFailure] Falha em sink ao processar {entry.Id}: {tostring(sinkErr)}`
				)
			end
		end
	end

	return entry
end

function LoggerMethods.Debug(
	self: InternalLogger,
	moduleName: string,
	message: string,
	context: { [string]: unknown }?,
	operation: string?,
	traceId: string?
): LogEntry?
	return self:Log("Debug", moduleName, message, context, nil, operation, traceId)
end

function LoggerMethods.Info(
	self: InternalLogger,
	moduleName: string,
	message: string,
	context: { [string]: unknown }?,
	operation: string?,
	traceId: string?
): LogEntry?
	return self:Log("Info", moduleName, message, context, nil, operation, traceId)
end

function LoggerMethods.Warn(
	self: InternalLogger,
	moduleName: string,
	message: string,
	context: { [string]: unknown }?,
	operation: string?,
	traceId: string?
): LogEntry?
	return self:Log("Warn", moduleName, message, context, nil, operation, traceId)
end

function LoggerMethods.Error(
	self: InternalLogger,
	moduleName: string,
	message: string,
	errorContext: ErrorContext?,
	context: { [string]: unknown }?,
	operation: string?,
	traceId: string?
): LogEntry?
	return self:Log("Error", moduleName, message, context, errorContext, operation, traceId)
end

function LoggerMethods.Critical(
	self: InternalLogger,
	moduleName: string,
	message: string,
	errorContext: ErrorContext?,
	context: { [string]: unknown }?,
	operation: string?,
	traceId: string?
): LogEntry?
	return self:Log("Critical", moduleName, message, context, errorContext, operation, traceId)
end

function LoggerMethods.StartOperation(
	self: InternalLogger,
	moduleName: string,
	operationName: string,
	context: { [string]: unknown }?,
	existingTraceId: string?
): OperationSpan
	local safeModule = if isNonEmptyString(moduleName)
		then sanitizeString(moduleName, 64)
		else "UnknownModule"
	local safeOp = if isNonEmptyString(operationName)
		then sanitizeString(operationName, 64)
		else "UnknownOperation"
	local traceId = if isNonEmptyString(existingTraceId)
		then sanitizeString(existingTraceId :: string, 64)
		else getIdSafe(self._traceIdGenerator, "trace")

	local startedWall = getTimestampSafe(self._clock)
	local startedMono = getTimestampSafe(self._monotonicClock)
	local sanitizedStartCtx = sanitizeContextMap(context, self)

	local closed = false
	local currentRecord: OperationTraceRecord = table.freeze({
		TraceId = traceId,
		Module = safeModule,
		Operation = safeOp,
		Status = "Started" :: OperationStatus,
		StartedAt = startedWall,
		EndedAt = nil,
		DurationMs = nil,
		ErrorCode = nil,
		ErrorDetail = nil,
		Context = sanitizedStartCtx,
	})

	self:Debug(safeModule, `Operacao iniciada: {safeOp}`, sanitizedStartCtx, safeOp, traceId)

	local function mergeContexts(
		baseCtx: { [string]: unknown }?,
		extraCtx: { [string]: unknown }?
	): { [string]: unknown }?
		if baseCtx == nil and extraCtx == nil then
			return nil
		end
		local merged: { [string]: unknown } = {}
		if baseCtx ~= nil then
			for k, v in baseCtx do
				merged[k] = v
			end
		end
		if extraCtx ~= nil then
			local safeExtra = sanitizeContextMap(extraCtx, self)
			if safeExtra ~= nil then
				for k, v in safeExtra do
					merged[k] = v
				end
			end
		end
		return table.freeze(merged)
	end

	local function finish(
		status: OperationStatus,
		errorContext: ErrorContext?,
		extraContext: { [string]: unknown }?
	): OperationTraceRecord
		if closed then
			return currentRecord
		end
		closed = true

		local endedWall = getTimestampSafe(self._clock)
		local endedMono = getTimestampSafe(self._monotonicClock)
		local elapsedSeconds = math.max(0, endedMono - startedMono)
		local durationMs = math.floor(elapsedSeconds * 1000 * 1000 + 0.5) / 1000
		local finalCtx = mergeContexts(sanitizedStartCtx, extraContext)
		local safeErr = sanitizeErrorContext(errorContext, self)

		currentRecord = table.freeze({
			TraceId = traceId,
			Module = safeModule,
			Operation = safeOp,
			Status = status,
			StartedAt = startedWall,
			EndedAt = endedWall,
			DurationMs = durationMs,
			ErrorCode = if safeErr ~= nil then safeErr.Code else nil,
			ErrorDetail = if safeErr ~= nil then safeErr.Detail else nil,
			Context = finalCtx,
		})

		if self._allowTraceRecording then
			appendRingBuffer(self._traceBuffer, currentRecord, self._maxRecentTraces)
		end

		local logCtx: { [string]: unknown } = {
			DurationMs = durationMs,
			Status = status,
		}
		if finalCtx ~= nil then
			for k, v in finalCtx do
				if logCtx[k] == nil then
					logCtx[k] = v
				end
			end
		end

		if status == "Succeeded" then
			self:Debug(safeModule, `Operacao concluida: {safeOp}`, logCtx, safeOp, traceId)
		else
			self:Error(safeModule, `Operacao falhou: {safeOp}`, safeErr, logCtx, safeOp, traceId)
		end

		return currentRecord
	end

	return table.freeze({
		TraceId = traceId,
		Module = safeModule,
		Operation = safeOp,
		IsClosed = function(): boolean
			return closed
		end,
		Succeed = function(extraContext: { [string]: unknown }?): OperationTraceRecord
			return finish("Succeeded", nil, extraContext)
		end,
		Fail = function(
			errorContext: ErrorContext,
			extraContext: { [string]: unknown }?
		): OperationTraceRecord
			return finish("Failed", errorContext, extraContext)
		end,
		GetRecord = function(): OperationTraceRecord
			return currentRecord
		end,
	})
end

function LoggerMethods.TraceOperation<T>(
	self: InternalLogger,
	moduleName: string,
	operationName: string,
	fn: (traceId: string) -> T,
	context: { [string]: unknown }?,
	existingTraceId: string?
): (boolean, T | string, OperationTraceRecord)
	local span = self:StartOperation(moduleName, operationName, context, existingTraceId)
	local ok, resultOrErr = pcall(fn, span.TraceId)
	if ok then
		local record = span.Succeed(nil)
		return true, resultOrErr :: T, record
	end

	local errText = tostring(resultOrErr)
	local record = span.Fail({
		Code = "OPERATION_FAILED",
		Module = moduleName,
		Operation = operationName,
		Detail = errText,
		TraceId = span.TraceId,
	}, nil)
	return false, errText, record
end

function LoggerMethods.ForModule(self: InternalLogger, moduleName: string): ScopedLogger
	local safeModule = if isNonEmptyString(moduleName)
		then sanitizeString(moduleName, 64)
		else "UnknownModule"

	return table.freeze({
		Module = safeModule,
		Debug = function(
			message: string,
			context: { [string]: unknown }?,
			operation: string?,
			traceId: string?
		): LogEntry?
			return self:Debug(safeModule, message, context, operation, traceId)
		end,
		Info = function(
			message: string,
			context: { [string]: unknown }?,
			operation: string?,
			traceId: string?
		): LogEntry?
			return self:Info(safeModule, message, context, operation, traceId)
		end,
		Warn = function(
			message: string,
			context: { [string]: unknown }?,
			operation: string?,
			traceId: string?
		): LogEntry?
			return self:Warn(safeModule, message, context, operation, traceId)
		end,
		Error = function(
			message: string,
			errorContext: ErrorContext?,
			context: { [string]: unknown }?,
			operation: string?,
			traceId: string?
		): LogEntry?
			return self:Error(safeModule, message, errorContext, context, operation, traceId)
		end,
		Critical = function(
			message: string,
			errorContext: ErrorContext?,
			context: { [string]: unknown }?,
			operation: string?,
			traceId: string?
		): LogEntry?
			return self:Critical(safeModule, message, errorContext, context, operation, traceId)
		end,
		StartOperation = function(
			operationName: string,
			context: { [string]: unknown }?,
			existingTraceId: string?
		): OperationSpan
			return self:StartOperation(safeModule, operationName, context, existingTraceId)
		end,
		TraceOperation = function<T>(
			operationName: string,
			fn: (traceId: string) -> T,
			context: { [string]: unknown }?,
			existingTraceId: string?
		): (boolean, T | string, OperationTraceRecord)
			return self:TraceOperation(safeModule, operationName, fn, context, existingTraceId)
		end,
	})
end

function LoggerMethods.GetRecentLogs(
	self: InternalLogger,
	limit: number?,
	minLevel: LogLevel?
): { LogEntry }
	local filterSeverity = if minLevel ~= nil and LEVEL_SEVERITY[minLevel] ~= nil
		then LEVEL_SEVERITY[minLevel]
		else 0

	local matched: { LogEntry } = {}
	for _, entry in self._logBuffer do
		local entrySev = LEVEL_SEVERITY[entry.Level] or 0
		if entrySev >= filterSeverity then
			table.insert(matched, entry)
		end
	end

	if limit ~= nil and limit >= 0 and #matched > limit then
		local sliced: { LogEntry } = table.create(limit)
		local startIdx = #matched - limit + 1
		for idx = startIdx, #matched do
			table.insert(sliced, matched[idx])
		end
		return table.freeze(sliced)
	end

	return table.freeze(matched)
end

function LoggerMethods.GetRecentTraces(
	self: InternalLogger,
	limit: number?
): { OperationTraceRecord }
	local total = #self._traceBuffer
	if limit ~= nil and limit >= 0 and total > limit then
		local sliced: { OperationTraceRecord } = table.create(limit)
		local startIdx = total - limit + 1
		for idx = startIdx, total do
			table.insert(sliced, self._traceBuffer[idx])
		end
		return table.freeze(sliced)
	end

	return table.freeze(table.clone(self._traceBuffer))
end

function LoggerMethods.GetCounts(self: InternalLogger): LogCounts
	return table.freeze({
		Debug = self._counts.Debug,
		Info = self._counts.Info,
		Warn = self._counts.Warn,
		Error = self._counts.Error,
		Critical = self._counts.Critical,
		DroppedBelowMinLevel = self._counts.DroppedBelowMinLevel,
		SinkFailures = self._counts.SinkFailures,
	})
end

function LoggerMethods.CreateGameCoreErrorReporter(
	self: InternalLogger
): (coreError: CoreErrorLike) -> ()
	return function(coreError: CoreErrorLike)
		local level: LogLevel = if coreError.Code == "SERVICE_INIT_FAILED"
				or coreError.Code == "SERVICE_START_FAILED"
			then "Critical"
			else "Error"

		self:Log(level, "GameCore", coreError.Message, {
			Phase = coreError.Phase,
			ServiceName = coreError.ServiceName or "Core",
		}, {
			Code = coreError.Code,
			Module = "GameCore",
			Operation = coreError.Phase,
			Detail = coreError.Detail,
		}, coreError.Phase, nil)
	end
end

function LoggerMethods.CreateNetworkErrorReporter(
	self: InternalLogger
): (networkError: NetworkErrorLike) -> ()
	return function(networkError: NetworkErrorLike)
		local code = networkError.Code
		local isClientSideViolation = code == "RATE_LIMITED"
			or code == "INVALID_PAYLOAD"
			or code == "INVALID_SENDER"
			or code == "FORBIDDEN"
			or code == "UNAUTHORIZED"
			or code == "OPERATION_IN_PROGRESS"
		local level: LogLevel = if isClientSideViolation then "Warn" else "Error"

		self:Log(level, "NetworkServer", networkError.Message, {
			Endpoint = networkError.Endpoint or "Network",
		}, {
			Code = code,
			Module = "NetworkServer",
			Operation = networkError.Endpoint,
			Detail = networkError.Detail,
		}, networkError.Endpoint, nil)
	end
end

function LoggerMethods.CreateEventBusErrorReporter(
	self: InternalLogger
): (eventError: EventErrorLike) -> ()
	return function(eventError: EventErrorLike)
		self:Error("EventBus", eventError.Message, {
			Code = eventError.Code,
			Module = "EventBus",
			Operation = eventError.EventType,
			Detail = eventError.Detail,
		}, {
			EventType = eventError.EventType or "Bus",
			EventId = eventError.EventId,
			SubscriberId = eventError.SubscriberId,
		}, eventError.EventType, eventError.EventId)
	end
end

function LoggerMethods.CreateEventBusObserver(self: InternalLogger): (
	envelope: EventEnvelopeLike,
	contract: EventContractLike
) -> ()
	return function(envelope: EventEnvelopeLike, contract: EventContractLike)
		self:Info("EventBus", `Evento importante publicado: {envelope.Type}`, {
			EventId = envelope.Id,
			EventType = envelope.Type,
			Version = envelope.Version,
			Origin = envelope.Origin,
			Scope = envelope.Scope,
			Important = contract.Important == true,
		}, envelope.Type, envelope.Id)
	end
end

function Logger.new(options: LoggerOptions?): LoggerInstance
	local environment = "Development"
	local minLevel: LogLevel = "Info"
	local maxBufferEntries = 100
	local maxMessageLength = 1024
	local maxContextDepth = 4
	local maxContextKeys = 32
	local includeTimestamps = true
	local mirrorToRobloxOutput = true
	local allowTraceRecording = true
	local maxRecentTraces = 50
	local clock: () -> number = os.time
	local monotonicClock: () -> number = os.clock

	local logSeq = 0
	local idGenerator: () -> string = function(): string
		logSeq += 1
		return `log-{logSeq}`
	end

	local traceSeq = 0
	local traceIdGenerator: () -> string = function(): string
		traceSeq += 1
		return `trace-{traceSeq}`
	end

	local sinks: { LogSink } = {}

	if options ~= nil then
		if isNonEmptyString(options.Environment) then
			environment = options.Environment :: string
		end
		if options.MinLevel ~= nil then
			if not Logger.IsValidLevel(options.MinLevel) then
				error(`[Logger] MinLevel invalido: '{tostring(options.MinLevel)}'.`)
			end
			minLevel = options.MinLevel
		end
		if options.MaxBufferEntries ~= nil then
			maxBufferEntries = math.max(0, math.floor(options.MaxBufferEntries))
		end
		if options.MaxMessageLength ~= nil then
			maxMessageLength = math.max(64, math.floor(options.MaxMessageLength))
		end
		if options.MaxContextDepth ~= nil then
			maxContextDepth = math.max(1, math.floor(options.MaxContextDepth))
		end
		if options.MaxContextKeys ~= nil then
			maxContextKeys = math.max(1, math.floor(options.MaxContextKeys))
		end
		if options.IncludeTimestamps ~= nil then
			includeTimestamps = options.IncludeTimestamps
		end
		if options.MirrorToRobloxOutput ~= nil then
			mirrorToRobloxOutput = options.MirrorToRobloxOutput
		end
		if options.AllowTraceRecording ~= nil then
			allowTraceRecording = options.AllowTraceRecording
		end
		if options.MaxRecentTraces ~= nil then
			maxRecentTraces = math.max(0, math.floor(options.MaxRecentTraces))
		end
		if options.Clock ~= nil then
			clock = options.Clock
		end
		if options.MonotonicClock ~= nil then
			monotonicClock = options.MonotonicClock
		end
		if options.IdGenerator ~= nil then
			idGenerator = options.IdGenerator
		end
		if options.TraceIdGenerator ~= nil then
			traceIdGenerator = options.TraceIdGenerator
		end
		if options.Sinks ~= nil then
			for _, sink in options.Sinks do
				if type(sink) ~= "function" then
					error("[Logger] Todos os itens em options.Sinks devem ser funcoes.")
				end
				table.insert(sinks, sink)
			end
		end
	end

	local fields: LoggerFields = {
		_environment = environment,
		_minLevel = minLevel,
		_minSeverity = LEVEL_SEVERITY[minLevel],
		_maxBufferEntries = maxBufferEntries,
		_maxMessageLength = maxMessageLength,
		_maxContextDepth = maxContextDepth,
		_maxContextKeys = maxContextKeys,
		_includeTimestamps = includeTimestamps,
		_mirrorToRobloxOutput = mirrorToRobloxOutput,
		_allowTraceRecording = allowTraceRecording,
		_maxRecentTraces = maxRecentTraces,
		_clock = clock,
		_monotonicClock = monotonicClock,
		_idGenerator = idGenerator,
		_traceIdGenerator = traceIdGenerator,
		_sinks = sinks,
		_logBuffer = {},
		_traceBuffer = {},
		_counts = {
			Debug = 0,
			Info = 0,
			Warn = 0,
			Error = 0,
			Critical = 0,
			DroppedBelowMinLevel = 0,
			SinkFailures = 0,
		},
	}

	return setmetatable(fields, LoggerMethods)
end

function Logger.FromConfig(
	configSnapshot: ConfigSnapshotLike,
	overrides: LoggerOptions?
): LoggerInstance
	local allowTraces = configSnapshot.Diagnostics.AllowTraceRecording
	if
		configSnapshot.FeatureFlags ~= nil
		and configSnapshot.FeatureFlags.EnableOperationTracing ~= nil
	then
		allowTraces = allowTraces and (configSnapshot.FeatureFlags.EnableOperationTracing == true)
	end

	local merged: LoggerOptions = {
		Environment = configSnapshot.Environment,
		MinLevel = configSnapshot.Logging.MinLevel,
		MaxBufferEntries = configSnapshot.Logging.MaxBufferEntries,
		MaxMessageLength = configSnapshot.Logging.MaxMessageLength,
		MaxContextDepth = configSnapshot.Logging.MaxContextDepth,
		MaxContextKeys = configSnapshot.Logging.MaxContextKeys,
		IncludeTimestamps = configSnapshot.Logging.IncludeTimestamps,
		MirrorToRobloxOutput = configSnapshot.Logging.MirrorToRobloxOutput,
		AllowTraceRecording = allowTraces,
		MaxRecentTraces = configSnapshot.Diagnostics.MaxRecentTraces,
	}

	if overrides ~= nil then
		if overrides.Environment ~= nil then
			merged.Environment = overrides.Environment
		end
		if overrides.MinLevel ~= nil then
			merged.MinLevel = overrides.MinLevel
		end
		if overrides.MaxBufferEntries ~= nil then
			merged.MaxBufferEntries = overrides.MaxBufferEntries
		end
		if overrides.MaxMessageLength ~= nil then
			merged.MaxMessageLength = overrides.MaxMessageLength
		end
		if overrides.MaxContextDepth ~= nil then
			merged.MaxContextDepth = overrides.MaxContextDepth
		end
		if overrides.MaxContextKeys ~= nil then
			merged.MaxContextKeys = overrides.MaxContextKeys
		end
		if overrides.IncludeTimestamps ~= nil then
			merged.IncludeTimestamps = overrides.IncludeTimestamps
		end
		if overrides.MirrorToRobloxOutput ~= nil then
			merged.MirrorToRobloxOutput = overrides.MirrorToRobloxOutput
		end
		if overrides.AllowTraceRecording ~= nil then
			merged.AllowTraceRecording = overrides.AllowTraceRecording
		end
		if overrides.MaxRecentTraces ~= nil then
			merged.MaxRecentTraces = overrides.MaxRecentTraces
		end
		if overrides.Clock ~= nil then
			merged.Clock = overrides.Clock
		end
		if overrides.MonotonicClock ~= nil then
			merged.MonotonicClock = overrides.MonotonicClock
		end
		if overrides.IdGenerator ~= nil then
			merged.IdGenerator = overrides.IdGenerator
		end
		if overrides.TraceIdGenerator ~= nil then
			merged.TraceIdGenerator = overrides.TraceIdGenerator
		end
		if overrides.Sinks ~= nil then
			merged.Sinks = overrides.Sinks
		end
	end

	return Logger.new(merged)
end

return table.freeze(Logger)
