local _, ns = ...
local L = ns.L
local TP = ns.TrackerPresets

local OneWoW_GUI = OneWoW_GUI

-- ============================================================================
-- TrackerStepTitle
-- ============================================================================
-- Default step labels from track type + params, and quest-name links that
-- open Catalog quest details. Empty editor titles use Build; hub and pin
-- rows use FormatLabel / BindLabel.
-- ============================================================================

ns.TrackerStepTitle = {}
local Titles = ns.TrackerStepTitle

local tonumber, tostring, ipairs, format = tonumber, tostring, ipairs, format
local strtrim = strtrim
local C_QuestLog = C_QuestLog
local C_Item = C_Item
local C_Spell = C_Spell
local C_CurrencyInfo = C_CurrencyInfo
local C_Map = C_Map
local C_Reputation = C_Reputation
local C_MajorFactions = C_MajorFactions
local C_CampaignInfo = C_CampaignInfo
local C_TradeSkillUI = C_TradeSkillUI

local QUEST_TYPES = {
    quest = true,
    quest_account = true,
    quest_world = true,
    quest_active = true,
    rare_quest = true,
    quest_pool = true,
    quest_pool_account = true,
    quest_progress = true,
}

local STANDING_MALE = {
    FACTION_STANDING_LABEL1,
    FACTION_STANDING_LABEL2,
    FACTION_STANDING_LABEL3,
    FACTION_STANDING_LABEL4,
    FACTION_STANDING_LABEL5,
    FACTION_STANDING_LABEL6,
    FACTION_STANDING_LABEL7,
    FACTION_STANDING_LABEL8,
}

local STANDING_FEMALE = {
    FACTION_STANDING_LABEL1_FEMALE,
    FACTION_STANDING_LABEL2_FEMALE,
    FACTION_STANDING_LABEL3_FEMALE,
    FACTION_STANDING_LABEL4_FEMALE,
    FACTION_STANDING_LABEL5_FEMALE,
    FACTION_STANDING_LABEL6_FEMALE,
    FACTION_STANDING_LABEL7_FEMALE,
    FACTION_STANDING_LABEL8_FEMALE,
}

local function NonEmpty(text)
    if type(text) ~= "string" then return nil end
    text = strtrim(text)
    if text == "" then return nil end
    return text
end

local function FallbackID(id)
    if not id then return nil end
    return tostring(id)
end

local function QuestName(questID)
    questID = tonumber(questID)
    if not questID then return nil end
    local title = NonEmpty(C_QuestLog.GetTitleForQuestID(questID))
    if title then return title end
    C_QuestLog.RequestLoadQuestByID(questID)
    return FallbackID(questID)
end

local function ItemName(itemID)
    itemID = tonumber(itemID)
    if not itemID then return nil end
    local name = NonEmpty(C_Item.GetItemInfo(itemID))
    if name then return name end
    C_Item.RequestLoadItemDataByID(itemID)
    return FallbackID(itemID)
end

local function SpellName(spellID)
    spellID = tonumber(spellID)
    if not spellID then return nil end
    local info = C_Spell.GetSpellInfo(spellID)
    return NonEmpty(info and info.name) or FallbackID(spellID)
end

local function CurrencyName(currencyID)
    currencyID = tonumber(currencyID)
    if not currencyID then return nil end
    local info = C_CurrencyInfo.GetCurrencyInfo(currencyID)
    return NonEmpty(info and info.name) or FallbackID(currencyID)
end

local function MapName(mapID)
    mapID = tonumber(mapID)
    if not mapID then return nil end
    local info = C_Map.GetMapInfo(mapID)
    return NonEmpty(info and info.name) or FallbackID(mapID)
end

local function AreaName(areaID)
    areaID = tonumber(areaID)
    if not areaID then return nil end
    return NonEmpty(C_Map.GetAreaInfo(areaID)) or FallbackID(areaID)
end

local function FactionName(factionID)
    factionID = tonumber(factionID)
    if not factionID then return nil end
    local major = C_MajorFactions.GetMajorFactionData(factionID)
    if major and NonEmpty(major.name) then
        return major.name
    end
    local data = C_Reputation.GetFactionDataByID(factionID)
    return NonEmpty(data and data.name) or FallbackID(factionID)
end

local function CampaignName(campaignID)
    campaignID = tonumber(campaignID)
    if not campaignID then return nil end
    local info = C_CampaignInfo.GetCampaignInfo(campaignID)
    return NonEmpty(info and info.name) or FallbackID(campaignID)
end

local function CollectibleName(prefix, id)
    id = tonumber(id)
    if not id then return nil end
    local display = OneWoW.Collectibles.ResolveDisplay(prefix .. id)
    return NonEmpty(display and display.name) or FallbackID(id)
end

local function NpcName(npcID)
    npcID = tonumber(npcID)
    if not npcID then return nil end
    return NonEmpty(OneWoW.Collectibles.ResolveNPCName(npcID)) or FallbackID(npcID)
end

local function InstanceName(instanceID)
    instanceID = tonumber(instanceID)
    if not instanceID then return nil end
    local name = EJ_GetInstanceInfo(instanceID)
    return NonEmpty(name) or FallbackID(instanceID)
end

local function EncounterName(encounterID)
    encounterID = tonumber(encounterID)
    if not encounterID then return nil end
    local name = EJ_GetEncounterInfo(encounterID)
    if name and OneWoW.Restriction.IsSecret(name) then
        return FallbackID(encounterID)
    end
    return NonEmpty(name) or FallbackID(encounterID)
end

local function AchievementName(achievementID)
    achievementID = tonumber(achievementID)
    if not achievementID then return nil end
    local _, name = GetAchievementInfo(achievementID)
    return NonEmpty(name) or FallbackID(achievementID)
end

local function ProfessionName(skillLineID)
    skillLineID = tonumber(skillLineID)
    if not skillLineID then return nil end
    for _, prof in ipairs(TP:GetProfessionPresets()) do
        if prof.baseSkillLineID == skillLineID then
            return TP:GetProfessionDisplayName(prof)
        end
    end
    return NonEmpty(C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID)) or FallbackID(skillLineID)
end

local function StandingName(standing)
    standing = tonumber(standing) or 6
    if standing < 1 then standing = 1 end
    if standing > 8 then standing = 8 end
    if UnitSex("player") == 3 then
        return STANDING_FEMALE[standing]
    end
    return STANDING_MALE[standing]
end

local function QuestIDs(params)
    local ids = {}
    if type(params.questIDs) == "table" then
        for _, id in ipairs(params.questIDs) do
            local n = tonumber(id)
            if n then ids[#ids + 1] = n end
        end
    end
    local single = tonumber(params.questID)
    if single and #ids == 0 then
        ids[1] = single
    end
    return ids
end

local function QtyTitle(oneKey, manyKey, count, name)
    count = tonumber(count) or 1
    if count <= 1 then
        return format(L[oneKey], name)
    end
    return format(L[manyKey], count, name)
end

local function CoordText(n)
    n = tonumber(n)
    if not n then return nil end
    return format("%.1f", n)
end

--- First quest ID on a quest-family step, or nil.
---@param step table|nil
---@return number|nil
function Titles.QuestIDFromStep(step)
    if not step or not QUEST_TYPES[step.trackType] then
        return nil
    end
    local ids = QuestIDs(step.trackParams or {})
    return ids[1]
end

--- Default label for `trackType` and `params`, or nil when the identity is missing.
---@param trackType string|nil
---@param params table|nil
---@return string|nil
function Titles.Build(trackType, params)
    params = params or {}
    if trackType == "manual" then
        return L["TRACKER_SC_CHECKBOX_TITLE"]
    end

    if trackType == "quest" or trackType == "rare_quest" or trackType == "quest_account"
        or trackType == "quest_world" or trackType == "quest_active" then
        local ids = QuestIDs(params)
        if #ids == 0 then return nil end
        if #ids == 1 then
            local name = QuestName(ids[1])
            if trackType == "quest_account" then
                return format(L["TRACKER_DT_QUEST_ACCOUNT"], name)
            end
            if trackType == "quest_world" then
                return format(L["TRACKER_DT_QUEST_WORLD"], name)
            end
            if trackType == "quest_active" then
                return format(L["TRACKER_DT_QUEST_ACTIVE"], name)
            end
            return format(L["TRACKER_DT_QUEST"], name)
        end
        if #ids == 2 then
            return format(L["TRACKER_DT_QUEST_TWO"], QuestName(ids[1]), QuestName(ids[2]))
        end
        return format(L["TRACKER_DT_QUEST_MANY"], #ids)
    end

    if trackType == "quest_pool" or trackType == "quest_pool_account" then
        local ids = QuestIDs(params)
        if #ids == 0 then return nil end
        local pick = tonumber(params.pick) or #ids
        if trackType == "quest_pool_account" then
            return format(L["TRACKER_DT_POOL_ACCOUNT"], pick)
        end
        return format(L["TRACKER_DT_POOL"], pick)
    end

    if trackType == "quest_progress" then
        local questID = tonumber(params.questID)
        if not questID then return nil end
        local idx = tonumber(params.objectiveIndex) or 1
        return format(L["TRACKER_DT_QUEST_PROGRESS"], idx, QuestName(questID))
    end

    if trackType == "campaign" then
        local name = CampaignName(params.campaignID)
        if not name then return nil end
        return format(L["TRACKER_DT_CAMPAIGN"], name)
    end

    if trackType == "item" then
        local name = ItemName(params.itemID)
        if not name then return nil end
        return QtyTitle("TRACKER_DT_COLLECT", "TRACKER_DT_COLLECT_N", params.count, name)
    end

    if trackType == "currency" then
        local name = CurrencyName(params.currencyID)
        if not name then return nil end
        return QtyTitle("TRACKER_DT_EARN", "TRACKER_DT_EARN_N", params.amount, name)
    end

    if trackType == "achievement" then
        local name = AchievementName(params.achievementID)
        if not name then return nil end
        return format(L["TRACKER_DT_ACHIEVEMENT"], name)
    end

    if trackType == "vault_raid" then
        return L["TRACKER_DT_VAULT_RAID"]
    end
    if trackType == "vault_dungeon" then
        return L["TRACKER_DT_VAULT_DUNGEON"]
    end
    if trackType == "vault_world" then
        return L["TRACKER_DT_VAULT_WORLD"]
    end

    if trackType == "coordinates" then
        local mapName = MapName(params.mapID)
        local x = CoordText(params.x)
        local y = CoordText(params.y)
        if not mapName or not x or not y then return nil end
        return format(L["TRACKER_DT_VISIT"], mapName, x, y)
    end

    if trackType == "location" then
        local mapName = MapName(params.mapID)
        if not mapName then return nil end
        return format(L["TRACKER_DT_ZONE"], mapName)
    end

    if trackType == "exploration" then
        local name = AreaName(params.areaID)
        if not name then return nil end
        return format(L["TRACKER_DT_DISCOVER"], name)
    end

    if trackType == "npc_interact" then
        local name = NpcName(params.npcID)
        if not name then return nil end
        return format(L["TRACKER_TALK_TO_FORMAT"], name)
    end

    if trackType == "enter_instance" then
        local name = InstanceName(params.instanceID)
        if not name then return nil end
        return format(L["TRACKER_DT_ENTER"], name)
    end

    if trackType == "kill_encounter" then
        local name = EncounterName(params.encounterID or params.dungeonEncounterID)
        if not name then return nil end
        return format(L["TRACKER_DT_KILL"], name)
    end

    if trackType == "kill_creature" then
        local name = NpcName(params.creatureID)
        if not name then return nil end
        return format(L["TRACKER_DT_KILL"], name)
    end

    if trackType == "loot_item" then
        local name = ItemName(params.itemID)
        if not name then return nil end
        return format(L["TRACKER_DT_LOOT"], name)
    end

    if trackType == "mount" then
        local name = CollectibleName("mount:", params.mountID)
        if not name then return nil end
        return format(L["TRACKER_DT_COLLECT"], name)
    end

    if trackType == "pet" then
        local name = CollectibleName("pet:", params.speciesID)
        if not name then return nil end
        return format(L["TRACKER_DT_COLLECT"], name)
    end

    if trackType == "toy" then
        local name = CollectibleName("toy:", params.itemID)
        if not name then return nil end
        return format(L["TRACKER_DT_COLLECT"], name)
    end

    if trackType == "transmog" then
        local name = CollectibleName("appearance:source:", params.itemModifiedAppearanceID)
        if not name then return nil end
        return format(L["TRACKER_DT_COLLECT"], name)
    end

    if trackType == "reputation" then
        local name = FactionName(params.factionID)
        if not name then return nil end
        return format(L["TRACKER_DT_REP"], StandingName(params.standing), name)
    end

    if trackType == "renown" then
        local name = FactionName(params.factionID)
        if not name then return nil end
        local level = tonumber(params.level) or 1
        return format(L["TRACKER_DT_RENOWN"], level, name)
    end

    if trackType == "level" then
        local level = tonumber(params.level)
        if not level then return nil end
        return format(L["TRACKER_DT_LEVEL"], level)
    end

    if trackType == "ilvl" then
        local ilvl = tonumber(params.ilvl)
        if not ilvl then return nil end
        return format(L["TRACKER_DT_ILVL"], ilvl)
    end

    if trackType == "spell_known" then
        local name = SpellName(params.spellID)
        if not name then return nil end
        return format(L["TRACKER_DT_SPELL"], name)
    end

    if trackType == "prof_skill" then
        local name = ProfessionName(params.baseSkillLineID)
        if not name then return nil end
        return format(L["TRACKER_DT_PROF_SKILL"], name)
    end

    if trackType == "prof_concentration" then
        local profName
        for _, prof in ipairs(TP:GetProfessionPresets()) do
            if prof.currencyConc == tonumber(params.currencyID) then
                profName = TP:GetProfessionDisplayName(prof)
                break
            end
        end
        profName = profName or CurrencyName(params.currencyID)
        if not profName then return nil end
        return format(L["TRACKER_DT_PROF_CONC"], profName)
    end

    if trackType == "prof_knowledge" then
        local profName
        local variant = tonumber(params.skillLineVariantID)
        for _, prof in ipairs(TP:GetProfessionPresets()) do
            if prof.skillVariant == variant then
                profName = TP:GetProfessionDisplayName(prof)
                break
            end
        end
        if not profName then return nil end
        return format(L["TRACKER_DT_PROF_KNOW"], profName)
    end

    if trackType == "prof_firstcraft" then
        local ids = params.spellIDs
        if type(ids) ~= "table" or #ids == 0 then
            if params.spellID then
                ids = { params.spellID }
            else
                return nil
            end
        end
        if #ids == 1 then
            return format(L["TRACKER_DT_FIRSTCRAFT"], SpellName(ids[1]))
        end
        return format(L["TRACKER_DT_FIRSTCRAFT_N"], #ids)
    end

    if trackType == "prof_catchup" then
        local name = CurrencyName(params.currencyID)
        if not name then return nil end
        return format(L["TRACKER_DT_EARN"], name)
    end

    if trackType == "custom_timer" then
        local seconds = tonumber(params.interval) or 3600
        local hours = math.floor(seconds / 3600 + 0.5)
        if hours < 1 then hours = 1 end
        if hours == 1 then
            return L["TRACKER_DT_TIMER_ONE"]
        end
        return format(L["TRACKER_DT_TIMER"], hours)
    end

    return nil
end

local function LinkMarkup(questID, text)
    local r, g, b = OneWoW_GUI:GetThemeColor("LINK_IDLE")
    local hex = format("%02x%02x%02x", r * 255, g * 255, b * 255)
    return format("|HOneWoWQuest:%d|h|cff%s%s|r|h", questID, hex, text)
end

--- Display label with a Catalog link on the quest name when this is a quest step.
---@param step table|nil
---@param plain string|nil
---@return string
function Titles.FormatLabel(step, plain)
    plain = plain or ""
    local questID = Titles.QuestIDFromStep(step)
    if not questID or plain == "" then
        return plain
    end
    local name = QuestName(questID)
    if name and name ~= "" then
        local startAt, endAt = plain:find(name, 1, true)
        if startAt then
            return plain:sub(1, startAt - 1) .. LinkMarkup(questID, name) .. plain:sub(endAt + 1)
        end
    end
    return LinkMarkup(questID, plain)
end

--- Open Catalog quest details for `questID`.
---@param questID number
function Titles.OpenCatalogQuest(questID)
    questID = tonumber(questID)
    if not questID then return end
    OneWoW:WithAddon("OneWoW_Catalog", function()
        OneWoW_Catalog_API.OpenQuest(questID)
    end)
end

local function ParseQuestLink(link)
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("OneWoWQuest:(%d+)"))
end

--- Enable Catalog quest links on a step label FontString.
---@param fs FontString
---@param step table|nil
function Titles.BindLabel(fs, step)
    local questID = Titles.QuestIDFromStep(step)
    fs:SetHyperlinksEnabled(questID ~= nil)
    fs:EnableMouse(questID ~= nil)
    if not questID then
        fs:SetScript("OnHyperlinkClick", nil)
        fs:SetScript("OnHyperlinkEnter", nil)
        fs:SetScript("OnHyperlinkLeave", nil)
        fs:SetScript("OnEnter", nil)
        fs:SetScript("OnLeave", nil)
        return
    end
    local function Forward(scriptName, myself)
        local parent = myself:GetParent()
        local handler = parent and parent:GetScript(scriptName)
        if handler then
            handler(parent)
        end
    end
    fs:SetScript("OnEnter", function(myself)
        Forward("OnEnter", myself)
    end)
    fs:SetScript("OnLeave", function(myself)
        Forward("OnLeave", myself)
    end)
    fs:SetScript("OnHyperlinkClick", function(_, link)
        local id = ParseQuestLink(link)
        if id then
            Titles.OpenCatalogQuest(id)
        end
    end)
    fs:SetScript("OnHyperlinkEnter", function(myself, link)
        local id = ParseQuestLink(link) or questID
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink("quest:" .. id)
        GameTooltip:AddLine(L["TRACKER_DT_QUEST_OPEN"], OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
        GameTooltip:Show()
    end)
    fs:SetScript("OnHyperlinkLeave", function(myself)
        GameTooltip:Hide()
        Forward("OnEnter", myself)
    end)
end
