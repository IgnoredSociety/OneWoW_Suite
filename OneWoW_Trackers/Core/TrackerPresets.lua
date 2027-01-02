local _, ns = ...
local L = ns.L

ns.TrackerPresets = {}
local TP = ns.TrackerPresets

local tinsert, wipe, ipairs, sort, format, tonumber = tinsert, wipe, ipairs, sort, format, tonumber
local C_Map = C_Map
local C_TradeSkillUI = C_TradeSkillUI

local SECTION_PRESETS = {
    {
        id = "farm_value",
        titleKey = "TRACKER_LIST_FARMVALUE",
        listType = "farmvalue",
        category = "Farming",
        sections = {},
    },
    {
        id = "great_vault",
        titleKey = "TRACKER_P_GREAT_VAULT",
        listType = "weekly",
        category = "Gearing",
        sections = {
            {
                labelKey = "TRACKER_P_GREAT_VAULT",
                steps = {
                    { labelKey = "TRACKER_P_RAID_BOSSES",     trackType = "vault_raid",    max = 8 },
                    { labelKey = "TRACKER_P_MYTHIC_DUNGEONS", trackType = "vault_dungeon", max = 8 },
                    { labelKey = "TRACKER_P_WORLD_CONTENT",   trackType = "vault_world",   max = 8 },
                },
            },
        },
    },
    {
        id = "midnight_weeklies",
        titleKey = "TRACKER_P_MIDNIGHT_WEEKLIES",
        listType = "weekly",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_P_WEEKLY_QUESTS",
                steps = {
                    { labelKey = "TRACKER_P_ABUNDANCE",        trackType = "quest", trackParams = { questIDs = { 86387 } }, max = 1 },
                    { labelKey = "TRACKER_P_LOST_LEGENDS",     trackType = "quest", trackParams = { questIDs = { 86388 } }, max = 1 },
                    { labelKey = "TRACKER_P_THEATER_TROUPE",   trackType = "quest", trackParams = { questIDs = { 83240 } }, max = 1 },
                    { labelKey = "TRACKER_P_SPREADING_LIGHT",  trackType = "quest", trackParams = { questIDs = { 82946 } }, max = 1 },
                    { labelKey = "TRACKER_P_WORLD_BOSS",       trackType = "quest", trackParams = { questIDs = { 86389 } }, max = 1 },
                },
            },
        },
    },
    {
        id = "midnight_rares",
        titleKey = "TRACKER_QS_MIDNIGHT_RARES_TITLE",
        listType = "daily",
        category = "General",
    },
    {
        id = "prey_system",
        titleKey = "TRACKER_P_PREY_SYSTEM",
        listType = "weekly",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_P_HUNTS",
                steps = {
                    { labelKey = "TRACKER_P_NORMAL_HUNT",    trackType = "quest", trackParams = { questIDs = { 86313 } }, max = 1 },
                    { labelKey = "TRACKER_P_HARD_HUNT",      trackType = "quest", trackParams = { questIDs = { 86314 } }, max = 1 },
                    { labelKey = "TRACKER_P_NIGHTMARE_HUNT", trackType = "quest", trackParams = { questIDs = { 86315 } }, max = 1 },
                },
            },
            {
                labelKey = "TRACKER_P_REMNANTS",
                steps = {
                    { labelKey = "TRACKER_P_REMNANT_CURRENCY", trackType = "currency", trackParams = { currencyID = 3220 }, max = 0, noMax = true },
                },
            },
        },
    },
    {
        id = "renown_tracking",
        titleKey = "TRACKER_P_RENOWN_TRACKING",
        listType = "weekly",
        category = "Reputation",
        sections = {
            {
                labelKey = "TRACKER_P_MIDNIGHT_FACTIONS",
                steps = {
                    { labelKey = "TRACKER_P_SILVERMOON_COURT", trackType = "renown", trackParams = { factionID = 2710 }, max = 0, noMax = true },
                    { labelKey = "TRACKER_P_DAWNFALL",         trackType = "renown", trackParams = { factionID = 2711 }, max = 0, noMax = true },
                    { labelKey = "TRACKER_P_LAMPLIGHTERS",     trackType = "renown", trackParams = { factionID = 2712 }, max = 0, noMax = true },
                    { labelKey = "TRACKER_P_NIGHTWATCH",       trackType = "renown", trackParams = { factionID = 2713 }, max = 0, noMax = true },
                },
            },
        },
    },
    {
        id = "daily_tasks",
        titleKey = "TRACKER_P_DAILY_TEMPLATE",
        listType = "daily",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_QS_DAILY_TITLE",
                steps = {
                    { labelKey = "TRACKER_P_DAILY_HUB",    trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_WORLD_QUESTS", trackType = "manual", max = 4 },
                    { labelKey = "TRACKER_P_DUNGEON_RUN",  trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_PROF_CDS",     trackType = "manual", max = 1 },
                },
            },
        },
    },
    {
        id = "todo_template",
        titleKey = "TRACKER_P_TODO_TEMPLATE",
        listType = "todo",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_DEFAULT_SECTION",
                steps = {
                    { labelKey = "TRACKER_P_TASK", labelN = 1, trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_TASK", labelN = 2, trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_TASK", labelN = 3, trackType = "manual", max = 1 },
                },
            },
        },
    },
}

local PROFESSION_PRESETS = {
    { name = "Alchemy", nameKey = "TRACKER_P_ALCHEMY", baseSkillLineID = 171,  currencyConc = 2871, skillVariant = 2823 },
    { name = "Blacksmithing", nameKey = "TRACKER_P_BLACKSMITHING", baseSkillLineID = 164,  currencyConc = 2872, skillVariant = 2822 },
    { name = "Enchanting", nameKey = "TRACKER_P_ENCHANTING", baseSkillLineID = 333,  currencyConc = 2874, skillVariant = 2825 },
    { name = "Engineering", nameKey = "TRACKER_P_ENGINEERING", baseSkillLineID = 202,  currencyConc = 2875, skillVariant = 2827 },
    { name = "Herbalism", nameKey = "TRACKER_P_HERBALISM", baseSkillLineID = 182,  currencyConc = 2876, skillVariant = 2832 },
    { name = "Inscription", nameKey = "TRACKER_P_INSCRIPTION", baseSkillLineID = 773,  currencyConc = 2877, skillVariant = 2828 },
    { name = "Jewelcrafting", nameKey = "TRACKER_P_JEWELCRAFTING", baseSkillLineID = 755,  currencyConc = 2878, skillVariant = 2829 },
    { name = "Leatherworking", nameKey = "TRACKER_P_LEATHERWORKING", baseSkillLineID = 165,  currencyConc = 2879, skillVariant = 2830 },
    { name = "Mining", nameKey = "TRACKER_P_MINING", baseSkillLineID = 186,  currencyConc = 2880, skillVariant = 2833 },
    { name = "Skinning", nameKey = "TRACKER_P_SKINNING", baseSkillLineID = 393,  currencyConc = 2881, skillVariant = 2834 },
    { name = "Tailoring", nameKey = "TRACKER_P_TAILORING", baseSkillLineID = 197,  currencyConc = 2882, skillVariant = 2831 },
    { name = "Cooking", nameKey = "TRACKER_P_COOKING", baseSkillLineID = 185,  currencyConc = nil,  skillVariant = nil },
}


-- English strings stored by older preset/bundled lists. Display resolves them
-- through the current locale so a language change still updates those labels.
local PRESET_EN = {
    ["Farm value"] = "TRACKER_LIST_FARMVALUE",
    ["Great Vault"] = "TRACKER_P_GREAT_VAULT",
    ["Raid Bosses"] = "TRACKER_P_RAID_BOSSES",
    ["Mythic Dungeons"] = "TRACKER_P_MYTHIC_DUNGEONS",
    ["World Content"] = "TRACKER_P_WORLD_CONTENT",
    ["Midnight Weeklies"] = "TRACKER_P_MIDNIGHT_WEEKLIES",
    ["Weekly Quests"] = "TRACKER_P_WEEKLY_QUESTS",
    ["Abundance"] = "TRACKER_P_ABUNDANCE",
    ["Lost Legends"] = "TRACKER_P_LOST_LEGENDS",
    ["Theater Troupe"] = "TRACKER_P_THEATER_TROUPE",
    ["Spreading the Light"] = "TRACKER_P_SPREADING_LIGHT",
    ["World Boss"] = "TRACKER_P_WORLD_BOSS",
    ["Prey System"] = "TRACKER_P_PREY_SYSTEM",
    ["Hunts"] = "TRACKER_P_HUNTS",
    ["Normal Hunt"] = "TRACKER_P_NORMAL_HUNT",
    ["Hard Hunt"] = "TRACKER_P_HARD_HUNT",
    ["Nightmare Hunt"] = "TRACKER_P_NIGHTMARE_HUNT",
    ["Remnants"] = "TRACKER_P_REMNANTS",
    ["Remnant Currency"] = "TRACKER_P_REMNANT_CURRENCY",
    ["Renown Tracking"] = "TRACKER_P_RENOWN_TRACKING",
    ["Midnight Factions"] = "TRACKER_P_MIDNIGHT_FACTIONS",
    ["Silvermoon Court"] = "TRACKER_P_SILVERMOON_COURT",
    ["Dawnfall"] = "TRACKER_P_DAWNFALL",
    ["Lamplighters"] = "TRACKER_P_LAMPLIGHTERS",
    ["Nightwatch"] = "TRACKER_P_NIGHTWATCH",
    ["Daily Tasks Template"] = "TRACKER_P_DAILY_TEMPLATE",
    ["Daily Tasks"] = "TRACKER_QS_DAILY_TITLE",
    ["Daily Quest Hub"] = "TRACKER_P_DAILY_HUB",
    ["World Quests"] = "TRACKER_P_WORLD_QUESTS",
    ["Dungeon Run"] = "TRACKER_P_DUNGEON_RUN",
    ["Profession CDs"] = "TRACKER_P_PROF_CDS",
    ["To-Do List Template"] = "TRACKER_P_TODO_TEMPLATE",
    ["Tasks"] = "TRACKER_DEFAULT_SECTION",
    ["Knowledge Points"] = "TRACKER_P_KNOWLEDGE",
    ["Weekly Quest"] = "TRACKER_P_WEEKLY_QUEST",
    ["Treatise"] = "TRACKER_P_TREATISE",
    ["Concentration"] = "TRACKER_P_CONCENTRATION",
    ["Profession Tracker"] = "TRACKER_QS_PROF_TITLE",
    ["How to Use the Tracker"] = "TRACKER_P_HOWTO_TITLE",
    ["Learn how to create and use lists, guides, dailies, weeklies, and more."] = "TRACKER_P_HOWTO_DESC",
    ["Getting Started"] = "TRACKER_P_GETTING_STARTED",
    ["Understanding List Types"] = "TRACKER_P_LIST_TYPES",
    ["The Tracker supports five list types:\n- Guide: Step-by-step walkthroughs\n- Daily: Resets every day\n- Weekly: Resets on your region's weekly reset day\n- To-Do: Never resets, check off manually\n- Repeating: Custom interval reset"] = "TRACKER_P_LIST_TYPES_DESC",
    ["Creating Your First List"] = "TRACKER_P_FIRST_LIST",
    ["Click 'New' and choose a list type. Add sections to group related tasks, then add steps to each section."] = "TRACKER_P_FIRST_LIST_DESC",
    ["Auto-Tracking"] = "TRACKER_P_AUTOTRACK",
    ["Steps can auto-detect completion using quest IDs, currency amounts, item counts, coordinates, and more. Set the Track Type when adding a step."] = "TRACKER_P_AUTOTRACK_DESC",
    ["Advanced Features"] = "TRACKER_P_ADVANCED",
    ["Pinned Windows"] = "TRACKER_P_PINNED",
    ["Pin any list to show a floating window on screen. Drag to reposition, resize from the corner, and lock to prevent accidental moves."] = "TRACKER_P_PINNED_DESC",
    ["Map Waypoints"] = "TRACKER_P_WAYPOINTS",
    ["Steps with coordinates show pins on your world map and minimap. Walk near the pin to auto-complete the step."] = "TRACKER_P_WAYPOINTS_DESC",
    ["Import and Export"] = "TRACKER_P_IMPORT_EXPORT",
    ["Share lists with other players. Export produces a text string, Import reads it back. Use the markup format to write guides quickly."] = "TRACKER_P_IMPORT_EXPORT_DESC",
    ["Presets"] = "TRACKER_P_PRESETS",
    ["Use New to quickly add common tracking setups: Great Vault, Renown, Professions, Weeklies, and more."] = "TRACKER_P_PRESETS_DESC",
    ["Dusting for Moths - Collection Tracker"] = "TRACKER_P_MOTH_TITLE",
    ["Track all 120 Glowing Moths for the Dust Em Off achievement. Auto-tracks warband-wide completion. Click any moth to set a waypoint. Groups follow the Harandar moth sets and the Hara'ti renown ranks that show each set."] = "TRACKER_P_MOTH_DESC",
}

local function ResolveKeyed(key, n, n2)
    if not key then return nil end
    if n2 then
        return format(L[key], n, n2)
    end
    if n then
        return format(L[key], n)
    end
    return L[key]
end

local function ResolveLabel(data)
    if data.labelProf then
        return format(L["TRACKER_P_PROF_SKILL"], data.labelProf)
    end
    if data.labelKey then
        return ResolveKeyed(data.labelKey, data.labelN, data.labelN2)
    end
    return data.label
end

local function ResolveTitle(data)
    if data.titleKey then
        return L[data.titleKey]
    end
    return data.title
end

local function ResolveDesc(data)
    if data.descKey then
        return ResolveKeyed(data.descKey, data.descN, data.descN2)
    end
    return data.description
end

function TP:GetProfessionDisplayName(prof)
    local name = C_TradeSkillUI.GetTradeSkillDisplayName(prof.baseSkillLineID)
    if name and name ~= "" then
        return name
    end
    return L[prof.nameKey]
end

--- Localize a stored preset/bundled English label or description.
--- Custom player text is returned unchanged.
---@param text string|nil
---@return string|nil
function TP:DisplayText(text)
    if type(text) ~= "string" or text == "" then
        return text
    end
    local key = PRESET_EN[text]
    if key then
        return L[key]
    end
    local n = text:match("^Moth #(%d+)$")
    if n then
        return format(L["TRACKER_P_MOTH"], tonumber(n))
    end
    n = text:match("^Task (%d+)$")
    if n then
        return format(L["TRACKER_P_TASK"], tonumber(n))
    end
    local renown, moths = text:match("^Renown (%d+) %((%d+) Moths%)$")
    if renown then
        return format(L["TRACKER_P_RENOWN_MOTHS"], tonumber(renown), tonumber(moths))
    end
    n = text:match("^Reach Harati Renown (%d+)$")
    if n then
        return format(L["TRACKER_P_REACH_HARATI"], tonumber(n))
    end
    n = text:match("^You must reach Renown (%d+) with the Harati to collect these moths$")
    if n then
        return format(L["TRACKER_P_HARATI_GATE"], tonumber(n))
    end
    for _, prof in ipairs(PROFESSION_PRESETS) do
        if text == prof.name then
            return self:GetProfessionDisplayName(prof)
        end
        if text == prof.name .. " Skill" then
            return format(L["TRACKER_P_PROF_SKILL"], self:GetProfessionDisplayName(prof))
        end
    end
    return text
end

local function RareStepLabel(lock)
    local name = OneWoW.Collectibles.ResolveNPCName(lock.npcID)
    if name then return name end
    return format(L["TRACKER_RARE_FALLBACK"], lock.npcID)
end

local function RareStep(lock)
    local step = {
        label = RareStepLabel(lock),
        trackType = "rare_quest",
        trackParams = { questIDs = { lock.questID } },
        max = 1,
    }
    if lock.mapID and lock.x and lock.y then
        step.mapID = lock.mapID
        step.coordX = lock.x
        step.coordY = lock.y
    end
    return step
end

local function MapName(mapID)
    local info = C_Map.GetMapInfo(mapID)
    return info and info.name or nil
end

local function BuildMidnightRareSections()
    local locks = OneWoW.Collectibles.GetRareLocks({ expansion = Enum.ExpansionLevel.Midnight })
    local dailyByMap = {}
    local dailyOrder = {}
    local weekly = {}
    local noMap = {}
    for _, lock in ipairs(locks) do
        if lock.reset == "weekly" then
            tinsert(weekly, lock)
        elseif lock.mapID then
            if not dailyByMap[lock.mapID] then
                dailyByMap[lock.mapID] = {}
                tinsert(dailyOrder, lock.mapID)
            end
            tinsert(dailyByMap[lock.mapID], lock)
        else
            tinsert(noMap, lock)
        end
    end
    sort(dailyOrder, function(a, b)
        return (MapName(a) or "") < (MapName(b) or "")
    end)

    local sections = {}
    for _, mapID in ipairs(dailyOrder) do
        local steps = {}
        for _, lock in ipairs(dailyByMap[mapID]) do
            tinsert(steps, RareStep(lock))
        end
        tinsert(sections, {
            label = MapName(mapID) or L["TRACKER_PRESET_RARES_OTHER_ZONE"],
            steps = steps,
        })
    end
    if #noMap > 0 then
        local steps = {}
        for _, lock in ipairs(noMap) do
            tinsert(steps, RareStep(lock))
        end
        tinsert(sections, {
            label = L["TRACKER_PRESET_RARES_OTHER_ZONE"],
            steps = steps,
        })
    end
    if #weekly > 0 then
        local steps = {}
        for _, lock in ipairs(weekly) do
            tinsert(steps, RareStep(lock))
        end
        tinsert(sections, {
            label = L["TRACKER_PRESET_MIDNIGHT_RARES_WEEKLY"],
            steps = steps,
        })
    end
    return sections
end

for _, preset in ipairs(SECTION_PRESETS) do
    if preset.id == "midnight_rares" then
        preset.buildSections = BuildMidnightRareSections
        break
    end
end

function TP:GetSectionPresets()
    return SECTION_PRESETS
end

function TP:GetProfessionPresets()
    return PROFESSION_PRESETS
end

function TP:BuildProfessionSection(profName)
    for _, prof in ipairs(PROFESSION_PRESETS) do
        if prof.name == profName then
            local displayName = self:GetProfessionDisplayName(prof)
            local section = {
                label = displayName,
                steps = {
                    {
                        label = format(L["TRACKER_P_PROF_SKILL"], displayName),
                        trackType = "prof_skill",
                        trackParams = { baseSkillLineID = prof.baseSkillLineID },
                        max = 100,
                        noMax = true,
                    },
                },
            }

            if prof.currencyConc then
                tinsert(section.steps, {
                    label = L["TRACKER_P_CONCENTRATION"],
                    trackType = "prof_concentration",
                    trackParams = { currencyID = prof.currencyConc },
                    max = 1000,
                    noMax = true,
                })
            end

            if prof.skillVariant then
                tinsert(section.steps, {
                    label = L["TRACKER_P_KNOWLEDGE"],
                    trackType = "prof_knowledge",
                    trackParams = { skillLineVariantID = prof.skillVariant },
                    max = 0,
                    noMax = true,
                })
            end

            tinsert(section.steps, {
                label = L["TRACKER_P_WEEKLY_QUEST"],
                trackType = "manual",
                max = 1,
                resetOverride = "weekly",
            })

            tinsert(section.steps, {
                label = L["TRACKER_P_TREATISE"],
                trackType = "manual",
                max = 1,
                resetOverride = "weekly",
            })

            return section
        end
    end
    return nil
end

function TP:CreateListFromPreset(presetID)
    local TD = ns.TrackerData
    if not TD then return nil end

    for _, preset in ipairs(SECTION_PRESETS) do
        if preset.id == presetID then
            local list = TD:CreateList({
                title = L[preset.titleKey],
                listType = preset.listType,
                category = preset.category or "General",
            })
            if not list then return nil end

            local sections = preset.sections or {}
            if preset.buildSections then
                sections = preset.buildSections()
            end
            for _, secData in ipairs(sections) do
                local sec = TD:AddSection(list.id, { label = ResolveLabel(secData) })
                if sec then
                    for _, stepData in ipairs(secData.steps or {}) do
                        TD:AddStep(list.id, sec.key, {
                            label = ResolveLabel(stepData),
                            description = ResolveDesc(stepData),
                            trackType = stepData.trackType or "manual",
                            trackParams = stepData.trackParams or {},
                            max = stepData.max or 1,
                            noMax = stepData.noMax or false,
                            resetOverride = stepData.resetOverride,
                            mapID = stepData.mapID,
                            coordX = stepData.coordX,
                            coordY = stepData.coordY,
                        })
                    end
                end
            end

            if preset.listType == "farmvalue" then
                list.farmPanel = { mode = "watchlist", items = {} }
            end

            return list
        end
    end
    return nil
end

function TP:CreateProfessionList(professions)
    local TD = ns.TrackerData
    if not TD then return nil end
    if not professions or #professions == 0 then return nil end

    local list = TD:CreateList({
        title = L["TRACKER_QS_PROF_TITLE"],
        listType = "weekly",
        category = "Profession",
    })
    if not list then return nil end

    for _, profName in ipairs(professions) do
        local secData = self:BuildProfessionSection(profName)
        if secData then
            local sec = TD:AddSection(list.id, { label = secData.label })
            if sec then
                for _, stepData in ipairs(secData.steps or {}) do
                    TD:AddStep(list.id, sec.key, {
                        label = stepData.label,
                        trackType = stepData.trackType or "manual",
                        trackParams = stepData.trackParams or {},
                        max = stepData.max or 1,
                        noMax = stepData.noMax or false,
                        resetOverride = stepData.resetOverride,
                    })
                end
            end
        end
    end

    return list
end

local BUNDLED_GUIDES = {
    {
        id = "bundled_tracker_howto",
        version = 1,
        data = {
            titleKey = "TRACKER_P_HOWTO_TITLE",
            descKey = "TRACKER_P_HOWTO_DESC",
            listType = "guide",
            category = "General",
            sections = {
                {
                    labelKey = "TRACKER_P_GETTING_STARTED",
                    steps = {
                        {
                            labelKey = "TRACKER_P_LIST_TYPES",
                            descKey = "TRACKER_P_LIST_TYPES_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_FIRST_LIST",
                            descKey = "TRACKER_P_FIRST_LIST_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_AUTOTRACK",
                            descKey = "TRACKER_P_AUTOTRACK_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                    },
                },
                {
                    labelKey = "TRACKER_P_ADVANCED",
                    steps = {
                        {
                            labelKey = "TRACKER_P_PINNED",
                            descKey = "TRACKER_P_PINNED_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_WAYPOINTS",
                            descKey = "TRACKER_P_WAYPOINTS_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_IMPORT_EXPORT",
                            descKey = "TRACKER_P_IMPORT_EXPORT_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_PRESETS",
                            descKey = "TRACKER_P_PRESETS_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                    },
                },
            },
        },
    },
    {
        id = "bundled_moth_tracker",
        version = 4,
        data = {
            titleKey = "TRACKER_P_MOTH_TITLE",
            descKey = "TRACKER_P_MOTH_DESC",
            listType = "guide",
            category = "Collection",
            author = "OneWoW",
            sections = {
                {
                    labelKey = "TRACKER_P_RENOWN_MOTHS", labelN = 2, labelN2 = 40,
                    steps = {
                        { labelKey = "TRACKER_P_REACH_HARATI", labelN = 2, descKey = "TRACKER_P_HARATI_GATE", descN = 2, trackType = "renown", trackParams = { factionID = 2704, level = 2 }, max = 2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 16, description = "30.3, 73.4", trackType = "quest_account", trackParams = { questID = 92211 }, max = 1, mapID = 2413, coordX = 30.3, coordY = 73.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 8, description = "31.8, 81.8", trackType = "quest_account", trackParams = { questID = 92203 }, max = 1, mapID = 2413, coordX = 31.8, coordY = 81.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 18, description = "32.1, 67.1", trackType = "quest_account", trackParams = { questID = 92213 }, max = 1, mapID = 2413, coordX = 32.1, coordY = 67.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 17, description = "32.6, 84.8", trackType = "quest_account", trackParams = { questID = 92212 }, max = 1, mapID = 2413, coordX = 32.6, coordY = 84.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 6, description = "33.4, 63.5", trackType = "quest_account", trackParams = { questID = 92201 }, max = 1, mapID = 2413, coordX = 33.4, coordY = 63.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 7, description = "33.4, 75.6", trackType = "quest_account", trackParams = { questID = 92202 }, max = 1, mapID = 2413, coordX = 33.4, coordY = 75.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 13, description = "34.0, 44.0", trackType = "quest_account", trackParams = { questID = 92208 }, max = 1, mapID = 2413, coordX = 34.0, coordY = 44.0 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 2, description = "36.1, 26.4", trackType = "quest_account", trackParams = { questID = 92197 }, max = 1, mapID = 2413, coordX = 36.1, coordY = 26.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 1, description = "36.4, 48.4", trackType = "quest_account", trackParams = { questID = 92196 }, max = 1, mapID = 2413, coordX = 36.4, coordY = 48.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 12, description = "38.3, 47.4", trackType = "quest_account", trackParams = { questID = 92207 }, max = 1, mapID = 2413, coordX = 38.3, coordY = 47.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 32, description = "40.4, 34.5", trackType = "quest_account", trackParams = { questID = 92300 }, max = 1, mapID = 2413, coordX = 40.4, coordY = 34.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 33, description = "41.6, 27.4", trackType = "quest_account", trackParams = { questID = 92301 }, max = 1, mapID = 2413, coordX = 41.6, coordY = 27.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 26, description = "41.6, 40.1", trackType = "quest_account", trackParams = { questID = 92230 }, max = 1, mapID = 2413, coordX = 41.6, coordY = 40.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 9, description = "42.2, 66.5", trackType = "quest_account", trackParams = { questID = 92204 }, max = 1, mapID = 2413, coordX = 42.2, coordY = 66.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 15, description = "43.2, 53.7", trackType = "quest_account", trackParams = { questID = 92210 }, max = 1, mapID = 2413, coordX = 43.2, coordY = 53.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 21, description = "46.4, 24.9", trackType = "quest_account", trackParams = { questID = 92225 }, max = 1, mapID = 2413, coordX = 46.4, coordY = 24.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 27, description = "47.6, 47.0", trackType = "quest_account", trackParams = { questID = 92231 }, max = 1, mapID = 2413, coordX = 47.6, coordY = 47.0 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 37, description = "48.5, 55.4", trackType = "quest_account", trackParams = { questID = 92307 }, max = 1, mapID = 2413, coordX = 48.5, coordY = 55.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 38, description = "49.3, 75.5", trackType = "quest_account", trackParams = { questID = 92235 }, max = 1, mapID = 2413, coordX = 49.3, coordY = 75.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 3, description = "49.9, 25.5", trackType = "quest_account", trackParams = { questID = 92198 }, max = 1, mapID = 2413, coordX = 49.9, coordY = 25.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 30, description = "50.3, 69.7", trackType = "quest_account", trackParams = { questID = 92234 }, max = 1, mapID = 2413, coordX = 50.3, coordY = 69.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 28, description = "50.4, 33.6", trackType = "quest_account", trackParams = { questID = 92232 }, max = 1, mapID = 2413, coordX = 50.4, coordY = 33.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 34, description = "50.6, 40.6", trackType = "quest_account", trackParams = { questID = 92302 }, max = 1, mapID = 2413, coordX = 50.6, coordY = 40.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 10, description = "52.4, 80.8", trackType = "quest_account", trackParams = { questID = 92205 }, max = 1, mapID = 2413, coordX = 52.4, coordY = 80.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 19, description = "52.9, 50.7", trackType = "quest_account", trackParams = { questID = 92214 }, max = 1, mapID = 2413, coordX = 52.9, coordY = 50.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 25, description = "53.8, 59.1", trackType = "quest_account", trackParams = { questID = 92229 }, max = 1, mapID = 2413, coordX = 53.8, coordY = 59.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 4, description = "55.0, 27.6", trackType = "quest_account", trackParams = { questID = 92199 }, max = 1, mapID = 2413, coordX = 55.0, coordY = 27.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 23, description = "55.1, 32.9", trackType = "quest_account", trackParams = { questID = 92227 }, max = 1, mapID = 2413, coordX = 55.1, coordY = 32.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 31, description = "56.6, 47.7", trackType = "quest_account", trackParams = { questID = 92299 }, max = 1, mapID = 2413, coordX = 56.6, coordY = 47.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 11, description = "59.4, 54.3", trackType = "quest_account", trackParams = { questID = 92206 }, max = 1, mapID = 2413, coordX = 59.4, coordY = 54.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 39, description = "60.0, 43.1", trackType = "quest_account", trackParams = { questID = 92305 }, max = 1, mapID = 2413, coordX = 60.0, coordY = 43.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 14, description = "60.3, 48.6", trackType = "quest_account", trackParams = { questID = 92209 }, max = 1, mapID = 2413, coordX = 60.3, coordY = 48.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 22, description = "62.3, 37.1", trackType = "quest_account", trackParams = { questID = 92226 }, max = 1, mapID = 2413, coordX = 62.3, coordY = 37.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 35, description = "65.4, 27.1", trackType = "quest_account", trackParams = { questID = 92303 }, max = 1, mapID = 2413, coordX = 65.4, coordY = 27.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 5, description = "66.3, 62.8", trackType = "quest_account", trackParams = { questID = 92200 }, max = 1, mapID = 2413, coordX = 66.3, coordY = 62.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 24, description = "67.0, 56.6", trackType = "quest_account", trackParams = { questID = 92228 }, max = 1, mapID = 2413, coordX = 67.0, coordY = 56.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 40, description = "67.7, 68.9", trackType = "quest_account", trackParams = { questID = 92306 }, max = 1, mapID = 2413, coordX = 67.7, coordY = 68.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 29, description = "68.7, 36.3", trackType = "quest_account", trackParams = { questID = 92233 }, max = 1, mapID = 2413, coordX = 68.7, coordY = 36.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 36, description = "69.0, 31.2", trackType = "quest_account", trackParams = { questID = 92304 }, max = 1, mapID = 2413, coordX = 69.0, coordY = 31.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 20, description = "71.4, 58.6", trackType = "quest_account", trackParams = { questID = 92215 }, max = 1, mapID = 2413, coordX = 71.4, coordY = 58.6 },
                    },
                },
                {
                    labelKey = "TRACKER_P_RENOWN_MOTHS", labelN = 6, labelN2 = 40,
                    steps = {
                        { labelKey = "TRACKER_P_REACH_HARATI", labelN = 6, descKey = "TRACKER_P_HARATI_GATE", descN = 6, trackType = "renown", trackParams = { factionID = 2704, level = 6 }, max = 6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 62, description = "30.8, 63.7", trackType = "quest_account", trackParams = { questID = 92248 }, max = 1, mapID = 2413, coordX = 30.8, coordY = 63.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 61, description = "35.9, 74.3", trackType = "quest_account", trackParams = { questID = 92247 }, max = 1, mapID = 2413, coordX = 35.9, coordY = 74.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 63, description = "36.1, 81.4", trackType = "quest_account", trackParams = { questID = 92249 }, max = 1, mapID = 2413, coordX = 36.1, coordY = 81.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 70, description = "37.0, 48.3", trackType = "quest_account", trackParams = { questID = 92256 }, max = 1, mapID = 2413, coordX = 37.0, coordY = 48.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 80, description = "39.1, 55.1", trackType = "quest_account", trackParams = { questID = 92266 }, max = 1, mapID = 2413, coordX = 39.1, coordY = 55.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 60, description = "41.3, 66.1", trackType = "quest_account", trackParams = { questID = 92246 }, max = 1, mapID = 2413, coordX = 41.3, coordY = 66.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 79, description = "41.3, 68.1", trackType = "quest_account", trackParams = { questID = 92265 }, max = 1, mapID = 2413, coordX = 41.3, coordY = 68.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 55, description = "42.0, 37.7", trackType = "quest_account", trackParams = { questID = 92241 }, max = 1, mapID = 2413, coordX = 42.0, coordY = 37.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 74, description = "42.2, 22.3", trackType = "quest_account", trackParams = { questID = 92259 }, max = 1, mapID = 2413, coordX = 42.2, coordY = 22.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 49, description = "43.1, 39.5", trackType = "quest_account", trackParams = { questID = 92224 }, max = 1, mapID = 2413, coordX = 43.1, coordY = 39.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 56, description = "43.3, 40.4", trackType = "quest_account", trackParams = { questID = 92242 }, max = 1, mapID = 2413, coordX = 43.3, coordY = 40.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 48, description = "44.0, 38.1", trackType = "quest_account", trackParams = { questID = 92223 }, max = 1, mapID = 2413, coordX = 44.0, coordY = 38.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 50, description = "44.8, 35.7", trackType = "quest_account", trackParams = { questID = 92236 }, max = 1, mapID = 2413, coordX = 44.8, coordY = 35.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 57, description = "46.9, 48.5", trackType = "quest_account", trackParams = { questID = 92243 }, max = 1, mapID = 2413, coordX = 46.9, coordY = 48.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 65, description = "48.3, 50.6", trackType = "quest_account", trackParams = { questID = 92251 }, max = 1, mapID = 2413, coordX = 48.3, coordY = 50.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 51, description = "51.4, 20.3", trackType = "quest_account", trackParams = { questID = 92237 }, max = 1, mapID = 2413, coordX = 51.4, coordY = 20.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 64, description = "51.9, 76.6", trackType = "quest_account", trackParams = { questID = 92250 }, max = 1, mapID = 2413, coordX = 51.9, coordY = 76.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 69, description = "54.5, 38.9", trackType = "quest_account", trackParams = { questID = 92255 }, max = 1, mapID = 2413, coordX = 54.5, coordY = 38.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 73, description = "54.5, 52.1", trackType = "quest_account", trackParams = { questID = 92258 }, max = 1, mapID = 2413, coordX = 54.5, coordY = 52.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 44, description = "55.6, 64.3", trackType = "quest_account", trackParams = { questID = 92219 }, max = 1, mapID = 2413, coordX = 55.6, coordY = 64.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 43, description = "55.8, 66.6", trackType = "quest_account", trackParams = { questID = 92218 }, max = 1, mapID = 2413, coordX = 55.8, coordY = 66.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 52, description = "58.7, 30.2", trackType = "quest_account", trackParams = { questID = 92238 }, max = 1, mapID = 2413, coordX = 58.7, coordY = 30.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 47, description = "60.3, 17.8", trackType = "quest_account", trackParams = { questID = 92222 }, max = 1, mapID = 2413, coordX = 60.3, coordY = 17.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 67, description = "60.7, 45.4", trackType = "quest_account", trackParams = { questID = 92253 }, max = 1, mapID = 2413, coordX = 60.7, coordY = 45.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 66, description = "61.2, 50.5", trackType = "quest_account", trackParams = { questID = 92252 }, max = 1, mapID = 2413, coordX = 61.2, coordY = 50.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 42, description = "61.3, 35.2", trackType = "quest_account", trackParams = { questID = 92217 }, max = 1, mapID = 2413, coordX = 61.3, coordY = 35.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 58, description = "61.4, 37.1", trackType = "quest_account", trackParams = { questID = 92244 }, max = 1, mapID = 2413, coordX = 61.4, coordY = 37.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 59, description = "62.4, 40.9", trackType = "quest_account", trackParams = { questID = 92245 }, max = 1, mapID = 2413, coordX = 62.4, coordY = 40.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 68, description = "62.5, 44.3", trackType = "quest_account", trackParams = { questID = 92254 }, max = 1, mapID = 2413, coordX = 62.5, coordY = 44.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 77, description = "62.5, 58.7", trackType = "quest_account", trackParams = { questID = 92263 }, max = 1, mapID = 2413, coordX = 62.5, coordY = 58.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 41, description = "63.7, 41.5", trackType = "quest_account", trackParams = { questID = 92216 }, max = 1, mapID = 2413, coordX = 63.7, coordY = 41.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 76, description = "64.0, 48.6", trackType = "quest_account", trackParams = { questID = 92262 }, max = 1, mapID = 2413, coordX = 64.0, coordY = 48.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 78, description = "65.3, 57.7", trackType = "quest_account", trackParams = { questID = 92264 }, max = 1, mapID = 2413, coordX = 65.3, coordY = 57.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 75, description = "65.9, 44.7", trackType = "quest_account", trackParams = { questID = 92261 }, max = 1, mapID = 2413, coordX = 65.9, coordY = 44.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 72, description = "68.0, 20.0", trackType = "quest_account", trackParams = { questID = 92257 }, max = 1, mapID = 2413, coordX = 68.0, coordY = 20.0 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 46, description = "71.7, 58.8", trackType = "quest_account", trackParams = { questID = 92221 }, max = 1, mapID = 2413, coordX = 71.7, coordY = 58.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 71, description = "72.9, 37.2", trackType = "quest_account", trackParams = { questID = 92260 }, max = 1, mapID = 2413, coordX = 72.9, coordY = 37.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 54, description = "73.7, 61.7", trackType = "quest_account", trackParams = { questID = 92240 }, max = 1, mapID = 2413, coordX = 73.7, coordY = 61.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 53, description = "73.7, 68.3", trackType = "quest_account", trackParams = { questID = 92239 }, max = 1, mapID = 2413, coordX = 73.7, coordY = 68.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 45, description = "74.0, 57.2", trackType = "quest_account", trackParams = { questID = 92220 }, max = 1, mapID = 2413, coordX = 74.0, coordY = 57.2 },
                    },
                },
                {
                    labelKey = "TRACKER_P_RENOWN_MOTHS", labelN = 11, labelN2 = 40,
                    steps = {
                        { labelKey = "TRACKER_P_REACH_HARATI", labelN = 11, descKey = "TRACKER_P_HARATI_GATE", descN = 11, trackType = "renown", trackParams = { factionID = 2704, level = 11 }, max = 11 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 102, description = "27.4, 70.3", trackType = "quest_account", trackParams = { questID = 92287 }, max = 1, mapID = 2413, coordX = 27.4, coordY = 70.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 116, description = "28.8, 66.9", trackType = "quest_account", trackParams = { questID = 92312 }, max = 1, mapID = 2413, coordX = 28.8, coordY = 66.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 99, description = "29.8, 87.7", trackType = "quest_account", trackParams = { questID = 92288 }, max = 1, mapID = 2413, coordX = 29.8, coordY = 87.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 110, description = "34.5, 69.0", trackType = "quest_account", trackParams = { questID = 92296 }, max = 1, mapID = 2413, coordX = 34.5, coordY = 69.0 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 100, description = "34.6, 24.2", trackType = "quest_account", trackParams = { questID = 92285 }, max = 1, mapID = 2413, coordX = 34.6, coordY = 24.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 109, description = "34.6, 48.5", trackType = "quest_account", trackParams = { questID = 92295 }, max = 1, mapID = 2413, coordX = 34.6, coordY = 48.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 111, description = "39.2, 18.4", trackType = "quest_account", trackParams = { questID = 92297 }, max = 1, mapID = 2413, coordX = 39.2, coordY = 18.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 112, description = "39.4, 61.4", trackType = "quest_account", trackParams = { questID = 92308 }, max = 1, mapID = 2413, coordX = 39.4, coordY = 61.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 118, description = "40.9, 51.5", trackType = "quest_account", trackParams = { questID = 92313 }, max = 1, mapID = 2413, coordX = 40.9, coordY = 51.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 119, description = "41.1, 67.4", trackType = "quest_account", trackParams = { questID = 92314 }, max = 1, mapID = 2413, coordX = 41.1, coordY = 67.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 92, description = "43.2, 27.3", trackType = "quest_account", trackParams = { questID = 92278 }, max = 1, mapID = 2413, coordX = 43.2, coordY = 27.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 101, description = "44.4, 45.2", trackType = "quest_account", trackParams = { questID = 92286 }, max = 1, mapID = 2413, coordX = 44.4, coordY = 45.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 87, description = "45.0, 58.1", trackType = "quest_account", trackParams = { questID = 92273 }, max = 1, mapID = 2413, coordX = 45.0, coordY = 58.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 90, description = "46.1, 71.8", trackType = "quest_account", trackParams = { questID = 92276 }, max = 1, mapID = 2413, coordX = 46.1, coordY = 71.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 81, description = "47.2, 66.1", trackType = "quest_account", trackParams = { questID = 92267 }, max = 1, mapID = 2413, coordX = 47.2, coordY = 66.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 82, description = "47.7, 32.9", trackType = "quest_account", trackParams = { questID = 92268 }, max = 1, mapID = 2413, coordX = 47.7, coordY = 32.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 98, description = "47.8, 23.4", trackType = "quest_account", trackParams = { questID = 92284 }, max = 1, mapID = 2413, coordX = 47.8, coordY = 23.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 97, description = "48.5, 28.3", trackType = "quest_account", trackParams = { questID = 92283 }, max = 1, mapID = 2413, coordX = 48.5, coordY = 28.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 107, description = "48.6, 26.2", trackType = "quest_account", trackParams = { questID = 92293 }, max = 1, mapID = 2413, coordX = 48.6, coordY = 26.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 108, description = "49.0, 70.7", trackType = "quest_account", trackParams = { questID = 92294 }, max = 1, mapID = 2413, coordX = 49.0, coordY = 70.7 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 89, description = "50.1, 80.2", trackType = "quest_account", trackParams = { questID = 92275 }, max = 1, mapID = 2413, coordX = 50.1, coordY = 80.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 83, description = "52.4, 29.2", trackType = "quest_account", trackParams = { questID = 92269 }, max = 1, mapID = 2413, coordX = 52.4, coordY = 29.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 91, description = "53.0, 56.0", trackType = "quest_account", trackParams = { questID = 92277 }, max = 1, mapID = 2413, coordX = 53.0, coordY = 56.0 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 88, description = "54.0, 73.0", trackType = "quest_account", trackParams = { questID = 92274 }, max = 1, mapID = 2413, coordX = 54.0, coordY = 73.0 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 84, description = "54.5, 31.8", trackType = "quest_account", trackParams = { questID = 92270 }, max = 1, mapID = 2413, coordX = 54.5, coordY = 31.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 96, description = "56.0, 24.5", trackType = "quest_account", trackParams = { questID = 92282 }, max = 1, mapID = 2413, coordX = 56.0, coordY = 24.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 113, description = "56.6, 57.2", trackType = "quest_account", trackParams = { questID = 92309 }, max = 1, mapID = 2413, coordX = 56.6, coordY = 57.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 115, description = "62.5, 53.8", trackType = "quest_account", trackParams = { questID = 92311 }, max = 1, mapID = 2413, coordX = 62.5, coordY = 53.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 104, description = "62.6, 64.6", trackType = "quest_account", trackParams = { questID = 92290 }, max = 1, mapID = 2413, coordX = 62.6, coordY = 64.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 103, description = "65.1, 50.9", trackType = "quest_account", trackParams = { questID = 92289 }, max = 1, mapID = 2413, coordX = 65.1, coordY = 50.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 93, description = "66.5, 33.1", trackType = "quest_account", trackParams = { questID = 92279 }, max = 1, mapID = 2413, coordX = 66.5, coordY = 33.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 86, description = "67.0, 48.4", trackType = "quest_account", trackParams = { questID = 92272 }, max = 1, mapID = 2413, coordX = 67.0, coordY = 48.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 95, description = "68.3, 27.8", trackType = "quest_account", trackParams = { questID = 92281 }, max = 1, mapID = 2413, coordX = 68.3, coordY = 27.8 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 120, description = "69.4, 49.0", trackType = "quest_account", trackParams = { questID = 92315 }, max = 1, mapID = 2413, coordX = 69.4, coordY = 49.0 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 106, description = "69.4, 62.9", trackType = "quest_account", trackParams = { questID = 92292 }, max = 1, mapID = 2413, coordX = 69.4, coordY = 62.9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 85, description = "71.2, 39.1", trackType = "quest_account", trackParams = { questID = 92271 }, max = 1, mapID = 2413, coordX = 71.2, coordY = 39.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 105, description = "71.7, 67.5", trackType = "quest_account", trackParams = { questID = 92291 }, max = 1, mapID = 2413, coordX = 71.7, coordY = 67.5 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 94, description = "72.0, 33.1", trackType = "quest_account", trackParams = { questID = 92280 }, max = 1, mapID = 2413, coordX = 72.0, coordY = 33.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 114, description = "74.1, 53.4", trackType = "quest_account", trackParams = { questID = 92310 }, max = 1, mapID = 2413, coordX = 74.1, coordY = 53.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 117, description = "75.8, 50.2", trackType = "quest_account", trackParams = { questID = 92316 }, max = 1, mapID = 2413, coordX = 75.8, coordY = 50.2 },
                    },
                },
            },
        },
    },
}


local function ResolveBundledData(src)
    local data = {
        title = ResolveTitle(src),
        description = ResolveDesc(src) or "",
        listType = src.listType,
        category = src.category,
        author = src.author,
        sections = {},
    }
    for _, secData in ipairs(src.sections) do
        local sec = {
            label = ResolveLabel(secData),
            steps = {},
        }
        for _, stepData in ipairs(secData.steps or {}) do
            tinsert(sec.steps, {
                label = ResolveLabel(stepData),
                description = ResolveDesc(stepData),
                trackType = stepData.trackType,
                trackParams = stepData.trackParams,
                max = stepData.max,
                noMax = stepData.noMax,
                optional = stepData.optional,
                faction = stepData.faction,
                mapID = stepData.mapID,
                coordX = stepData.coordX,
                coordY = stepData.coordY,
                waypointRadius = stepData.waypointRadius,
                objectives = stepData.objectives,
            })
        end
        tinsert(data.sections, sec)
    end
    return data
end

function TP:LoadBundledContent()
    local TD = ns.TrackerData
    if not TD then return end

    local db = ns.db
    local versions = db.global.trackerBundledVersions
    local deleted = db.global.trackerBundledDeleted

    local known = {}
    for _, bundled in ipairs(BUNDLED_GUIDES) do
        known[bundled.id] = true
    end
    for bundledID in pairs(versions) do
        if not known[bundledID] then
            versions[bundledID] = nil
        end
    end
    for bundledID in pairs(deleted) do
        if not known[bundledID] then
            deleted[bundledID] = nil
        end
    end
    local lists = TD:GetListsDB()
    for _, list in pairs(lists) do
        if list._bundledID and not known[list._bundledID] then
            list._bundledID = nil
        end
    end

    for _, bundled in ipairs(BUNDLED_GUIDES) do
        if not deleted[bundled.id] then
            local existing = nil
            local listsInner = TD:GetListsDB()
            for _, list in pairs(listsInner) do
                if list._bundledID == bundled.id then
                    existing = list
                    break
                end
            end

            local currentVer = versions[bundled.id] or 0
            local missing = not existing
            local outdated = existing and bundled.version > currentVer
            if missing or outdated then
                if existing then
                    TD:RemoveList(existing.id)
                end

                local list = nil
                if bundled.data then
                    list = TD:CreateListFromParsed(ResolveBundledData(bundled.data))
                elseif bundled.importString then
                    list = TD:ImportList(bundled.importString)
                end

                if list then
                    list._bundledID = bundled.id
                    list.author = bundled.data and bundled.data.author or list.author or "OneWoW"
                    versions[bundled.id] = bundled.version
                end
            end
        end
    end
end

function TP:OnBundledDeleted(bundledID)
    ns.db.global.trackerBundledDeleted[bundledID] = true
end

function TP:RestoreBundledContent()
    local db = ns.db
    wipe(db.global.trackerBundledVersions)
    wipe(db.global.trackerBundledDeleted)
    self:LoadBundledContent()
end
