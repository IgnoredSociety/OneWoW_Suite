local _, ns = ...

-- ============================================================================
-- Disenchant
-- ============================================================================
-- Answers whether an item can be disenchanted for Bags search
-- (#disenchantable / #de) and Mail shipments.
--
-- Decision order:
--   1. Allowlist ID -> yes
--   2. Blocklist ID -> no
--   3. ItemDisenchantLoot class/subclass/quality row for this game
--   4. Shirts and cosmetics -> no
--
-- Bind state is ignored here. Callers that need unbound fodder add
-- !#soulbound or scan unbound slots. Knowing Disenchant is also ignored so a
-- non-enchanter can still mail gear to an enchanter alt.
-- ============================================================================

local PE = ns.PredicateEngine

local Disenchant = {}
ns.Disenchant = Disenchant

local allowlist = ns.DisenchantAllowlist
local blocklist = ns.DisenchantBlocklist
local lootRules = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE)
    and ns.DisenchantLootRules.retail
    or ns.DisenchantLootRules.forever

--- Resolve a numeric itemID from an itemID, link, or string.
---@param item number|string|nil
---@return number|nil itemID
local function ResolveItemID(item)
    if type(item) == "number" then
        return item
    end
    if type(item) ~= "string" or item == "" then
        return nil
    end
    local id = tonumber(item)
    if id then
        return id
    end
    return tonumber(item:match("item:(%d+)"))
end

local function MatchesLootRule(classID, subClassID, quality)
    for i = 1, #lootRules do
        local rule = lootRules[i]
        if rule.quality == quality and rule.classID == classID then
            if rule.subclassID < 0 or rule.subclassID == subClassID then
                return true
            end
        end
    end
    return false
end

--- Whether the item can be disenchanted (bind-agnostic).
---@param item number|string|nil itemID or item link
---@return boolean
function Disenchant:IsDisenchantable(item)
    local itemID = ResolveItemID(item)
    if not itemID then
        return false
    end

    if allowlist[itemID] then
        return true
    end
    if blocklist[itemID] then
        return false
    end

    local _, _, quality, _, _, _, _, _, _, _, _, classID, subClassID = C_Item.GetItemInfo(itemID)
    if not quality then
        return false
    end

    if not MatchesLootRule(classID, subClassID, quality) then
        return false
    end

    if C_Item.GetItemInventoryTypeByID(itemID) == Enum.InventoryType.IndexBodyType then
        return false
    end

    if C_Item.IsCosmeticItem(itemID) then
        return false
    end

    return true
end

PE:RegisterKeyword({"disenchantable", "de"}, function(p)
    return p.id and Disenchant:IsDisenchantable(p.id)
end)
