local _, ns = ...

-- ============================================================================
-- Serializer
-- ============================================================================
-- Shared import/export data format. Reading parses literal values only and
-- never executes imported text.
-- ============================================================================

local Serializer = {}
ns.Serializer = Serializer

local MAX_BYTES = 8 * 1024 * 1024
local MAX_DEPTH = 64
local MAX_VALUES = 300000

local string_byte, string_char = string.byte, string.char
local string_find, string_sub = string.find, string.sub
local string_format, string_rep = string.format, string.rep
local string_gsub = string.gsub

local RESERVED = {
    ["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true,
    ["elseif"] = true, ["end"] = true, ["false"] = true, ["for"] = true,
    ["function"] = true, ["if"] = true, ["in"] = true, ["local"] = true,
    ["nil"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true,
    ["return"] = true, ["then"] = true, ["true"] = true, ["until"] = true,
    ["while"] = true,
}

local ESCAPES = {
    a = "\a", b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", v = "\v",
    ["\\"] = "\\", ['"'] = '"', ["'"] = "'",
}

local function IsDigit(byte)
    return byte ~= nil and byte >= 48 and byte <= 57
end

local function IsNameStart(byte)
    return byte ~= nil and (byte == 95 or (byte >= 65 and byte <= 90) or (byte >= 97 and byte <= 122))
end

function Serializer.Serialize(value, compactKeys, compact)
    local failure = {}
    local active = {}
    local total = 0
    local values = 0

    local function Reject(message)
        failure.message = message
        error(failure, 0)
    end

    local function Count(size)
        total = total + size
        if total > MAX_BYTES then Reject("Export is too large") end
    end

    local Encode
    Encode = function(val, depth)
        values = values + 1
        if values > MAX_VALUES then Reject("Export has too many values") end
        local t = type(val)
        local output
        if t == "string" then
            Count(#val)
            output = string_format("%q", val)
            Count(#output - #val)
            return output
        elseif t == "number" or t == "boolean" then
            output = tostring(val)
            Count(#output)
            return output
        elseif t == "table" then
            if depth >= MAX_DEPTH then Reject("Export is nested too deeply") end
            if active[val] then Reject("Export contains a circular table") end
            active[val] = true
            local parts = {}
            local count = 0

            if compact then
                local function AddArray(v)
                    local encoded = Encode(v, depth + 1)
                    count = count + 1
                    parts[count] = encoded
                end
                if #val > 0 then
                    for _, v in ipairs(val) do
                        AddArray(v)
                    end
                else
                    for k, v in pairs(val) do
                        local mapped = compactKeys and compactKeys[k] or k
                        local key = string_format("[%q]=", mapped)
                        Count(#key)
                        local encoded = Encode(v, depth + 1)
                        count = count + 1
                        parts[count] = key .. encoded
                    end
                end
                Count(2 + count)
                active[val] = nil
                return "{" .. table.concat(parts, ",") .. "}"
            end

            local inner = string_rep("  ", depth + 1)
            local outer = string_rep("  ", depth)
            for k, v in pairs(val) do
                local encoded = Encode(v, depth + 1)
                if encoded ~= nil then
                    local key
                    if type(k) == "string" and string.match(k, "^[%a_][%a%d_]*$") and not RESERVED[k] then
                        key = k
                    elseif type(k) == "number" then
                        key = "[" .. tostring(k) .. "]"
                    else
                        key = "[" .. string_format("%q", tostring(k)) .. "]"
                    end
                    Count(#inner + #key + 3)
                    count = count + 1
                    parts[count] = inner .. key .. " = " .. encoded
                end
            end
            active[val] = nil
            Count(2 + #outer + count * 2)
            if count == 0 then return "{}" end
            return "{\n" .. table.concat(parts, ",\n") .. "\n" .. outer .. "}"
        end

        if compact then
            Count(3)
            return "nil"
        end
        return nil
    end

    local ok, result = pcall(Encode, value, 0)
    if not ok then
        if result == failure then return nil, failure.message end
        error(result, 0)
    end
    return result, nil
end

function Serializer.Deserialize(text)
    if type(text) ~= "string" then return nil, "Import must be text" end
    local length = #text
    if length > MAX_BYTES then return nil, "Import is too large" end

    local pos = 1
    local values = 0
    local failure = {}

    local function Reject(message)
        failure.message = message .. " at byte " .. tostring(pos)
        error(failure, 0)
    end

    -- Returns the closing bracket and the position after a long opening bracket.
    local function LongOpen(index)
        if string_byte(text, index) ~= 91 then return nil end
        local cursor = index + 1
        while string_byte(text, cursor) == 61 do
            cursor = cursor + 1
        end
        if string_byte(text, cursor) == 91 then
            return "]" .. string_rep("=", cursor - index - 1) .. "]", cursor + 1
        end
        return nil
    end

    local function Skip()
        while pos <= length do
            local nextPos = string_find(text, "%S", pos)
            if not nextPos then
                pos = length + 1
                return
            end
            pos = nextPos
            if string_sub(text, pos, pos + 1) ~= "--" then return end
            local closing, after = LongOpen(pos + 2)
            if closing then
                local _, finish = string_find(text, closing, after, true)
                if not finish then Reject("Unterminated comment") end
                pos = finish + 1
            else
                local newline = string_find(text, "[\r\n]", pos + 2)
                pos = newline and (newline + 1) or (length + 1)
            end
        end
    end

    local function ReadLong(closing, after)
        local start = after
        local first = string_sub(text, start, start)
        if first == "\r" or first == "\n" then
            local second = string_sub(text, start + 1, start + 1)
            if (second == "\r" or second == "\n") and second ~= first then
                start = start + 2
            else
                start = start + 1
            end
        end
        local finishStart, finish = string_find(text, closing, start, true)
        if not finishStart then Reject("Unterminated string") end
        local content = string_sub(text, start, finishStart - 1)
        pos = finish + 1
        content = string_gsub(content, "\r\n", "\n")
        content = string_gsub(content, "\n\r", "\n")
        content = string_gsub(content, "\r", "\n")
        return content
    end

    local function ReadQuoted(quote)
        pos = pos + 1
        local parts = {}
        local count = 0
        local special = "[\\\r\n" .. string_char(quote) .. "]"
        while pos <= length do
            local found = string_find(text, special, pos)
            if not found then break end
            if found > pos then
                count = count + 1
                parts[count] = string_sub(text, pos, found - 1)
            end
            local byte = string_byte(text, found)
            if byte == quote then
                pos = found + 1
                return table.concat(parts)
            end
            if byte ~= 92 then
                pos = found
                Reject("Unterminated string")
            end

            local escaped = string_byte(text, found + 1)
            pos = found + 2
            local decoded
            if escaped == nil then
                Reject("Unterminated string")
            elseif IsDigit(escaped) then
                local number = escaped - 48
                for _ = 1, 2 do
                    local digit = string_byte(text, pos)
                    if not IsDigit(digit) then break end
                    number = number * 10 + digit - 48
                    pos = pos + 1
                end
                if number > 255 then Reject("Invalid string escape") end
                decoded = string_char(number)
            elseif escaped == 10 or escaped == 13 then
                local following = string_byte(text, pos)
                if (following == 10 or following == 13) and following ~= escaped then
                    pos = pos + 1
                end
                decoded = "\n"
            else
                decoded = ESCAPES[string_char(escaped)]
                if decoded == nil then Reject("Invalid string escape") end
            end
            count = count + 1
            parts[count] = decoded
        end
        return Reject("Unterminated string")
    end

    local function SkipDigits()
        local start = pos
        while IsDigit(string_byte(text, pos)) do
            pos = pos + 1
        end
        return pos > start
    end

    local function ReadNumber(negative)
        local start = pos
        local current = string_byte(text, pos)
        local following = string_byte(text, pos + 1)
        if current == 48 and (following == 120 or following == 88) then
            pos = pos + 2
            local hexStart = pos
            while true do
                local b = string_byte(text, pos)
                if IsDigit(b) or (b ~= nil and ((b >= 65 and b <= 70) or (b >= 97 and b <= 102))) then
                    pos = pos + 1
                else
                    break
                end
            end
            if pos == hexStart then Reject("Invalid number") end
        else
            local hasDigits = SkipDigits()
            if string_byte(text, pos) == 46 then
                pos = pos + 1
                local fraction = SkipDigits()
                hasDigits = hasDigits or fraction
            end
            if not hasDigits then Reject("Invalid number") end
            local exponent = string_byte(text, pos)
            if exponent == 69 or exponent == 101 then
                pos = pos + 1
                local sign = string_byte(text, pos)
                if sign == 43 or sign == 45 then pos = pos + 1 end
                if not SkipDigits() then Reject("Invalid number") end
            end
        end
        local token = string_sub(text, start, pos - 1)
        local nextByte = string_byte(text, pos)
        if IsNameStart(nextByte) or IsDigit(nextByte) or nextByte == 46 then
            Reject("Invalid number")
        end
        local number = tonumber(token)
        if number == nil then Reject("Invalid number") end
        if negative then return -number end
        return number
    end

    local function ReadName()
        local start = pos
        pos = pos + 1
        while true do
            local b = string_byte(text, pos)
            if IsNameStart(b) or IsDigit(b) then
                pos = pos + 1
            else
                break
            end
        end
        return string_sub(text, start, pos - 1)
    end

    local ReadValue

    local function ReadTable(depth)
        if depth > MAX_DEPTH then Reject("Import is nested too deeply") end
        pos = pos + 1
        local result = {}
        local index = 1
        Skip()
        if string_byte(text, pos) == 125 then
            pos = pos + 1
            return result
        end

        while true do
            Skip()
            local b = string_byte(text, pos)
            local key, value
            local assigned = false

            if b == 91 and not LongOpen(pos) then
                pos = pos + 1
                key = ReadValue(depth)
                if key == nil or key ~= key or type(key) == "table" then
                    Reject("Invalid table key")
                end
                Skip()
                if string_byte(text, pos) ~= 93 then Reject("Expected ]") end
                pos = pos + 1
                Skip()
                if string_byte(text, pos) ~= 61 then Reject("Expected =") end
                pos = pos + 1
                value = ReadValue(depth)
                assigned = true
            elseif IsNameStart(b) then
                local start = pos
                local name = ReadName()
                Skip()
                if string_byte(text, pos) == 61 and string_byte(text, pos + 1) ~= 61 then
                    if RESERVED[name] then Reject("Invalid table key") end
                    pos = pos + 1
                    key = name
                    value = ReadValue(depth)
                    assigned = true
                else
                    pos = start
                end
            end

            if not assigned then
                key = index
                index = index + 1
                value = ReadValue(depth)
            end
            result[key] = value

            Skip()
            local separator = string_byte(text, pos)
            if separator == 125 then
                pos = pos + 1
                return result
            end
            if separator ~= 44 and separator ~= 59 then
                Reject("Expected , or }")
            end
            pos = pos + 1
            Skip()
            if string_byte(text, pos) == 125 then
                pos = pos + 1
                return result
            end
        end
    end

    ReadValue = function(depth)
        Skip()
        values = values + 1
        if values > MAX_VALUES then Reject("Import has too many values") end
        local b = string_byte(text, pos)
        if b == 123 then
            return ReadTable(depth + 1)
        elseif b == 34 or b == 39 then
            return ReadQuoted(b)
        elseif b == 91 then
            local closing, after = LongOpen(pos)
            if closing then return ReadLong(closing, after) end
        elseif b == 45 then
            pos = pos + 1
            Skip()
            local numberByte = string_byte(text, pos)
            if IsDigit(numberByte) or numberByte == 46 then
                return ReadNumber(true)
            end
        elseif IsDigit(b) or b == 46 then
            return ReadNumber(false)
        elseif IsNameStart(b) then
            local name = ReadName()
            if name == "true" then return true end
            if name == "false" then return false end
            if name == "nil" then return nil end
        end
        return Reject("Expected a data value")
    end

    local ok, result = pcall(function()
        local parsed = ReadValue(0)
        Skip()
        if pos <= length then Reject("Unexpected text after data") end
        return parsed
    end)
    if not ok then
        if result == failure then return nil, failure.message end
        error(result, 0)
    end
    return result, nil
end
