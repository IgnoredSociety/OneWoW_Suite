local _, ns = ...

ns.Integrations = ns.Integrations or {}
ns.Integrations.Baganator = ns.Integrations.Baganator or {}
local BaganatorImport = ns.Integrations.Baganator

local pairs, ipairs, type, tostring, tonumber, next = pairs, ipairs, type, tostring, tonumber, next
local tinsert = table.insert
local string_sub = string.sub
local string_match = string.match
local string_gsub = string.gsub

-- Export strings use these layout markers in `order`.
local SECTION_CLOSE = "__end"
local DIVIDER = "----"
local CLIP_PREFIX = "BGR!1!"
local CONTAINER_KEYS = { "backpack", "character_bank", "warband_bank" }

-- ----------------------------------------------------------------------------
-- Intermediate record
-- ----------------------------------------------------------------------------
-- Every import path (JSON v1/v2, CBOR v3, live profile) is reduced to the same
-- table so Planner can treat them alike:
--   custom_categories[source] = { name, search, items }
--   category_sections[index]  = { name, collapsed, showHeader, color }
--   category_display_order    = { "default_weapon", "_1", "__end", ... }
--   category_modifications[source] = { priority, group, color, hideIn, addedItems }
--   category_hidden[source]   = true

local function emptyIntermediate(source)
    return {
        source                 = source,
        custom_categories      = {},
        category_sections      = {},
        category_display_order = {},
        category_modifications = {},
        category_hidden        = {},
        display_hints          = {},
        exportedLocale         = nil,
        import_warnings        = {},
    }
end

local function asStringList(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    for _, entry in ipairs(raw) do
        if type(entry) == "string" then
            tinsert(out, entry)
        end
    end
    return out
end

local function asSectionMap(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    for key, section in pairs(raw) do
        if type(section) == "table" and type(section.name) == "string" then
            out[tostring(key)] = {
                name = section.name,
                collapsed = section.collapsed,
                showHeader = section.showHeader,
                color = section.color,
            }
        end
    end
    return out
end

local function asHiddenSet(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    if raw[1] ~= nil then
        for _, sourceId in ipairs(raw) do
            if type(sourceId) == "string" then
                out[sourceId] = true
            end
        end
        return out
    end
    for sourceId, hidden in pairs(raw) do
        if hidden then
            out[sourceId] = true
        end
    end
    return out
end

local function asHideInMap(raw)
    local hideIn = {}
    if type(raw) ~= "table" then
        return hideIn
    end
    if raw[1] ~= nil then
        for _, key in ipairs(raw) do
            for _, allowed in ipairs(CONTAINER_KEYS) do
                if key == allowed then
                    hideIn[key] = true
                end
            end
        end
        return hideIn
    end
    for key, enabled in pairs(raw) do
        if enabled then
            hideIn[key] = true
        end
    end
    return hideIn
end

local function pinItemID(bucket, raw)
    local itemID = tonumber(raw)
    if itemID then
        bucket[tostring(itemID)] = true
    end
end

local function collectPinnedItems(raw)
    local items = {}
    if type(raw) ~= "table" then
        return items
    end
    if raw[1] ~= nil then
        for _, value in ipairs(raw) do
            pinItemID(items, value)
        end
        return items
    end
    for key, enabled in pairs(raw) do
        if enabled then
            if type(key) == "string" and string_sub(key, 1, 2) == "i:" then
                pinItemID(items, string_sub(key, 3))
            else
                pinItemID(items, key)
            end
        end
    end
    return items
end

-- v1 category rows stored a coarse rank (larger numbers meant higher). Convert
-- any value outside OneWoW's -2..3 band by ranking the distinct export values.
local function remapLegacyPriorities(categories)
    local ranks = {}
    local seen = {}
    for _, category in ipairs(categories) do
        local priority = category.priority
        if type(priority) == "number" and (priority < -2 or priority > 3) and not seen[priority] then
            seen[priority] = true
            tinsert(ranks, priority)
        end
    end
    if #ranks == 0 then
        return
    end
    table.sort(ranks)
    local mapped = {}
    local last = #ranks
    for index, priority in ipairs(ranks) do
        -- Lowest export rank becomes -1; highest becomes 3 when five or more
        -- distinct ranks appear, otherwise spread across -1..last-2.
        mapped[priority] = index - 2
        if mapped[priority] > 3 then
            mapped[priority] = 3
        end
    end
    if last == 1 then
        mapped[ranks[1]] = 0
    end
    for _, category in ipairs(categories) do
        if type(category.priority) == "number" and mapped[category.priority] ~= nil then
            category.priority = mapped[category.priority]
        end
    end
end

-- v1 `order` used "_Section Name" markers. Later exports use "_1" plus a
-- `sections` table. Rewrite the v1 markers so Planner sees one layout grammar.
local function rewriteV1SectionMarkers(payload)
    if payload.version ~= 1 or type(payload.order) ~= "table" then
        return
    end
    payload.sections = payload.sections or {}
    local nextIndex = 1
    for index, entry in ipairs(payload.order) do
        if type(entry) == "string" and string_sub(entry, 1, 1) == "_" and entry ~= SECTION_CLOSE then
            local sectionName = string_match(entry, "^_(.*)")
            if sectionName and not tonumber(sectionName) then
                payload.sections[tostring(nextIndex)] = { name = sectionName }
                payload.order[index] = "_" .. tostring(nextIndex)
                nextIndex = nextIndex + 1
            end
        end
    end
end

local function sourceKeyOf(row)
    if type(row) ~= "table" then
        return nil
    end
    if type(row.source) == "string" and row.source ~= "" then
        return row.source
    end
    if type(row.source) == "number" then
        return tostring(row.source)
    end
    if type(row.name) == "string" and row.name ~= "" then
        return row.name
    end
    return nil
end

local function modificationFromExportRow(row)
    local mods = {}
    if type(row.priority) == "number" then
        mods.priority = row.priority
    end
    if type(row.group) == "string" then
        mods.group = row.group
    end
    if row.showGroupPrefix ~= nil then
        mods.showGroupPrefix = row.showGroupPrefix
    end
    if type(row.color) == "string" and #row.color == 6 then
        mods.color = row.color
    end
    if type(row.hideIn) == "table" then
        local hideIn = asHideInMap(row.hideIn)
        if next(hideIn) then
            mods.hideIn = hideIn
        end
    end
    if type(row.items) == "table" then
        mods.addedItems = mods.addedItems or {}
        for _, itemID in ipairs(row.items) do
            pinItemID(mods.addedItems, itemID)
            if tonumber(itemID) then
                mods.addedItems["i:" .. tostring(tonumber(itemID))] = true
            end
        end
    end
    if type(row.pets) == "table" then
        mods.addedItems = mods.addedItems or {}
        for _, petID in ipairs(row.pets) do
            local n = tonumber(petID)
            if n then
                mods.addedItems["p:" .. tostring(n)] = true
            end
        end
    end
    if next(mods) then
        return mods
    end
    return nil
end

-- ----------------------------------------------------------------------------
-- Export JSON / CBOR -> intermediate
-- ----------------------------------------------------------------------------

function BaganatorImport:NormalizeExportPayload(payload)
    rewriteV1SectionMarkers(payload)

    local categories = {}
    if type(payload.categories) == "table" then
        for _, row in ipairs(payload.categories) do
            if type(row) == "table" then
                tinsert(categories, row)
            end
        end
    end
    remapLegacyPriorities(categories)

    local intermediate = emptyIntermediate("baganator_string")
    intermediate.exportedLocale = payload.exportedLocale
    intermediate.category_sections = asSectionMap(payload.sections)
    intermediate.category_display_order = asStringList(payload.order)
    intermediate.category_hidden = asHiddenSet(payload.hidden)

    for _, row in ipairs(categories) do
        local sourceKey = sourceKeyOf(row)
        if sourceKey and type(row.name) == "string" and row.name ~= "" and type(row.search) == "string" then
            intermediate.custom_categories[sourceKey] = {
                name = row.name,
                search = row.search,
                items = collectPinnedItems(row.items),
            }
            if type(row.priority) == "number" then
                intermediate.category_modifications[sourceKey] = { priority = row.priority }
            end
        end
    end

    local modificationRows = payload.modifications
    if type(modificationRows) ~= "table" then
        modificationRows = categories
    end
    for _, row in ipairs(modificationRows) do
        local sourceKey = sourceKeyOf(row)
        local mods = modificationFromExportRow(row)
        if sourceKey and mods then
            local existing = intermediate.category_modifications[sourceKey]
            if existing then
                for key, value in pairs(mods) do
                    existing[key] = value
                end
            else
                intermediate.category_modifications[sourceKey] = mods
            end
        end
    end

    for sourceKey in pairs(intermediate.custom_categories) do
        local mods = intermediate.category_modifications[sourceKey]
        if not mods then
            intermediate.category_modifications[sourceKey] = { priority = 0 }
        elseif mods.priority == nil then
            mods.priority = 0
        end
    end

    return intermediate
end

-- ----------------------------------------------------------------------------
-- Live profile / SavedVariables shape -> intermediate
-- ----------------------------------------------------------------------------

local function customCategoriesFromProfile(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    for sourceKey, row in pairs(raw) do
        if type(row) == "table" then
            local items = collectPinnedItems(row.items)
            if type(row.rules) == "table" then
                for _, rule in ipairs(row.rules) do
                    if type(rule) == "table" and rule.type == "item" then
                        pinItemID(items, rule.itemID)
                    end
                end
            end
            out[sourceKey] = {
                name = row.name,
                items = items,
                search = row.search,
                hideIn = row.hideIn,
                priority = row.priority,
            }
        end
    end
    return out
end

local function modificationsFromProfile(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    if raw[1] ~= nil then
        for _, row in ipairs(raw) do
            local sourceKey = sourceKeyOf(row)
            local mods = modificationFromExportRow(row)
            if sourceKey and mods then
                out[sourceKey] = mods
            end
        end
        return out
    end
    for sourceKey, mods in pairs(raw) do
        if type(mods) == "table" then
            out[sourceKey] = mods
        end
    end
    return out
end

function BaganatorImport:NormalizeProfilePayload(profile, displayHints, source)
    local intermediate = emptyIntermediate(source or "baganator_string")
    intermediate.custom_categories = customCategoriesFromProfile(profile.custom_categories or profile.customCategories)
    intermediate.category_sections = asSectionMap(profile.category_sections or profile.categorySections)
    intermediate.category_display_order = asStringList(profile.category_display_order or profile.categoryDisplayOrder)
    local profileMods = profile.category_modifications or profile.categoryModifications
    intermediate.category_modifications = modificationsFromProfile(profileMods)
    intermediate.category_hidden = asHiddenSet(profile.category_hidden or profile.categoryHidden)
    intermediate.display_hints = displayHints or {}
    intermediate.exportedLocale = profile.exportedLocale
    return intermediate
end

-- ----------------------------------------------------------------------------
-- Clipboard decode
-- ----------------------------------------------------------------------------
-- v1/v2: JSON object, optionally missing the addon field.
-- v3: CLIP_PREFIX + Base64(Deflate(CBOR)). Chat copy doubles `|` to `||`.

function BaganatorImport:DecodeBaganatorPaste(text)
    if type(text) ~= "string" or text == "" then
        return nil, "empty input"
    end

    text = string_gsub(text, "^%s+", "")
    text = string_gsub(text, "%s+$", "")
    text = string_gsub(text, "||", "|")

    local encoding = C_EncodingUtil
    local payload
    local meta = { format = "json", missing_addon = false }

    if string_sub(text, 1, 1) == "{" then
        local ok, result = pcall(encoding.DeserializeJSON, text)
        if not ok or type(result) ~= "table" then
            return nil, "Could not decode Baganator string (invalid JSON)"
        end
        payload = result
        if payload.addon ~= "Baganator" and type(payload.categories) == "table" then
            meta.missing_addon = true
        end
    elseif string_match(text, "^" .. CLIP_PREFIX) then
        local ok, decoded = pcall(encoding.DecodeBase64, string_sub(text, #CLIP_PREFIX + 1))
        if not ok then
            return nil, "Could not decode Baganator string (invalid Base64)"
        end
        local ok2, decompressed = pcall(encoding.DecompressString, decoded)
        if not ok2 then
            return nil, "Could not decode Baganator string (decompress failed)"
        end
        local ok3, result = pcall(encoding.DeserializeCBOR, decompressed)
        if not ok3 or type(result) ~= "table" then
            return nil, "Could not decode Baganator string (invalid CBOR)"
        end
        payload = result
        meta.format = "cbor"
        if payload.addon ~= "Baganator" then
            return nil, "Could not decode Baganator string (missing addon marker)"
        end
    else
        return nil, "Could not decode Baganator string (expected JSON or BGR!1!)"
    end

    return payload, nil, meta
end

function BaganatorImport:DirectRead()
    local config = BAGANATOR_CONFIG
    if not config or type(config.Profiles) ~= "table" then
        return nil, "BAGANATOR_CONFIG.Profiles not available"
    end

    local profileName = BAGANATOR_CURRENT_PROFILE or "DEFAULT"
    local profile = config.Profiles[profileName]
    if not profile then
        profile = config.Profiles.DEFAULT
    end
    if not profile then
        return nil, "No Baganator profile found"
    end

    local displayHints = {}
    local defaults = BAGANATOR_DEFAULT_CATEGORY_NAMES
    if type(defaults) == "table" then
        for id, name in pairs(defaults) do
            displayHints[id] = name
        end
    end

    return self:NormalizeProfilePayload(profile, displayHints, "baganator_direct")
end

function BaganatorImport:ParseString(text)
    local payload, err, meta = self:DecodeBaganatorPaste(text)
    if not payload then
        return nil, err
    end

    if payload.kind == "profile" then
        return nil, "Full Baganator profile import is not supported; export categories only."
    end
    if type(payload.version) == "number" and payload.version > 2 and payload.kind ~= "categories" then
        return nil, "Full Baganator profile import is not supported; export categories only."
    end

    local importWarnings = {}
    if meta and meta.missing_addon then
        tinsert(importWarnings, "missing_addon")
    end

    local intermediate
    if type(payload.categories) == "table" then
        intermediate = self:NormalizeExportPayload(payload)
    elseif type(payload.custom_categories) == "table" or type(payload.customCategories) == "table" then
        intermediate = self:NormalizeProfilePayload(payload, payload.display_hints or {}, "baganator_string")
    else
        return nil, "Unrecognized Baganator category payload"
    end

    intermediate.source = "baganator_string"
    intermediate.import_warnings = importWarnings
    intermediate.decode_format = meta and meta.format or "json"
    return intermediate
end

-- ----------------------------------------------------------------------------
-- Layout helpers used by Planner
-- ----------------------------------------------------------------------------

function BaganatorImport:ResolveOrderToSections(order)
    local sections = {}
    local loose = {}
    local currentSection = nil

    for _, entry in ipairs(order or {}) do
        if string_sub(entry, 1, 2) == "__" then
            if entry == SECTION_CLOSE then
                currentSection = nil
            end
        elseif string_sub(entry, 1, 1) == "_" and entry ~= DIVIDER then
            local idx = string_sub(entry, 2)
            currentSection = idx
            sections[idx] = sections[idx] or {}
        elseif entry ~= DIVIDER then
            if currentSection then
                tinsert(sections[currentSection], entry)
            else
                tinsert(loose, entry)
            end
        end
    end

    return sections, loose
end

--- Map an export grouping key onto OneWoW groupBy.
--- Export "type" means item subclass; OneWoW "type" means item class.
---@param baganatorGroup string
---@return string|nil
function BaganatorImport:MapGroupBy(baganatorGroup)
    if baganatorGroup == "type" then
        return "subtype"
    end
    return baganatorGroup
end

function BaganatorImport:InvertHideIn(hideIn)
    if type(hideIn) ~= "table" then
        return nil
    end
    local appliesIn
    for _, key in ipairs(CONTAINER_KEYS) do
        local hidden
        if hideIn[1] then
            for _, value in ipairs(hideIn) do
                if value == key then
                    hidden = true
                    break
                end
            end
        else
            hidden = hideIn[key] and true or false
        end
        if hidden then
            appliesIn = appliesIn or {}
            appliesIn[key] = false
        end
    end
    return appliesIn
end
