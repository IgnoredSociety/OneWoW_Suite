local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L

ns.UI = ns.UI or {}

local function WrapHeight(fs, width)
    fs:SetWidth(width)
    local text = fs:GetText()
    if text then fs:SetText(text) end
    local h = fs:GetStringHeight() or 0
    if h < 1 then
        local _, size = fs:GetFont()
        h = (size or 12) + 2
    end
    return h
end

local function TextWidth(card)
    local width = (card:GetWidth() or 0) - 30
    if width < 40 then width = 180 end
    return width
end

local function AddTitle(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 16)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
    return fs
end

local function AddBody(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetSpacing(3)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

local function MakeCard(parent)
    return OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
end

function ns.UI.CreateSettingsTab(parent)
    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_AltTrackerSettingsScroll")

    local coreL = OneWoW.Locale:GetTable("OneWoW")
    local sharedL = OneWoW.Locale:GetTable("shared")
    local cards = {}

    local pointerFmt = coreL["SETTINGS_ROLES_ALTS_POINTER"]
    local linkLabel = coreL["ROLES_ALTS_SUBTAB"]
    local beforeText, afterText = pointerFmt:match("^(.-)%%s(.*)$")
    if not beforeText then
        beforeText = pointerFmt
        afterText = ""
    end

    local rolesCard = MakeCard(content)
    local rolesTitle = AddTitle(rolesCard, linkLabel)
    local rolesBefore = AddBody(rolesCard, beforeText)
    local rolesLink = OneWoW_GUI:CreateTextLink(rolesCard, {
        text = linkLabel,
        fontSize = 12,
        nav = true,
        onClick = function()
            OneWoW.UI:Show("settings")
            OneWoW.UI:SelectSubTab("settings", "rolesandalts")
        end,
    })
    local rolesAfter
    if afterText ~= "" then
        rolesAfter = AddBody(rolesCard, afterText)
        rolesAfter:SetWordWrap(false)
    end
    function rolesCard:Measure()
        local width = TextWidth(self)
        local y = -14
        rolesTitle:ClearAllPoints()
        rolesTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(rolesTitle, width) - 8
        rolesBefore:ClearAllPoints()
        rolesBefore:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(rolesBefore, width) - 6
        rolesLink:ClearAllPoints()
        rolesLink:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        local linkH = rolesLink:GetHeight() or 14
        if rolesAfter then
            rolesAfter:ClearAllPoints()
            rolesAfter:SetPoint("LEFT", rolesLink, "RIGHT", 0, 0)
        end
        y = y - linkH - 14
        return math.abs(y)
    end
    tinsert(cards, rolesCard)

    local pinCard = MakeCard(content)
    local pinToggle
    local function PinCurrentOn()
        return ns.db.global.altTrackerSettings.pinCurrentCharacter ~= false
    end
    function pinCard:Measure()
        local y = -14
        if not pinToggle then
            local cardW = self:GetWidth() or 0
            local contentW = cardW >= 80 and cardW or nil
            local nextY, refresh, refs = OneWoW_GUI:CreateToggleRow(self, {
                yOffset = y,
                contentWidth = contentW,
                label = L["AT_PIN_CURRENT"],
                description = L["AT_PIN_CURRENT_DESC"],
                value = PinCurrentOn(),
                onValueChange = function(on)
                    ns.db.global.altTrackerSettings.pinCurrentCharacter = on and true or false
                    ns.UI.RefreshAllFavoriteRosters()
                end,
            })
            pinToggle = {
                refresh = refresh,
                refs = refs,
                y = y,
                nextY = nextY,
                stretch = not contentW,
            }
            y = nextY
        else
            pinToggle.refresh(true, PinCurrentOn())
            local refs = pinToggle.refs
            refs.label:ClearAllPoints()
            refs.label:SetPoint("TOPLEFT", self, "TOPLEFT", 12, y)
            if pinToggle.stretch then
                refs.label:SetPoint("RIGHT", refs.button, "LEFT", -8, 0)
            end
            refs.button:ClearAllPoints()
            refs.button:SetPoint("TOPRIGHT", self, "TOPRIGHT", -12, y)
            local delta = y - pinToggle.y
            pinToggle.y = y
            pinToggle.nextY = pinToggle.nextY + delta
            y = pinToggle.nextY
        end
        y = y - 4
        return math.abs(y)
    end
    tinsert(cards, pinCard)

    local databases = {
        { key = "OneWoW_AltTracker", name = L["AT_DB_CORE_NAME"], desc = L["AT_DB_CORE_DESC"] },
        { key = "OneWoW_AltTracker_Character", name = L["AT_DB_CHARACTER_NAME"], desc = L["AT_DB_CHARACTER_DESC"] },
        { key = "OneWoW_AltTracker_Storage", name = L["AT_DB_STORAGE_NAME"], desc = L["AT_DB_STORAGE_DESC"] },
        { key = "OneWoW_AltTracker_Professions", name = L["AT_DB_PROFESSIONS_NAME"], desc = L["AT_DB_PROFESSIONS_DESC"] },
        { key = "OneWoW_AltTracker_Endgame", name = L["AT_DB_ENDGAME_NAME"], desc = L["AT_DB_ENDGAME_DESC"] },
        { key = "OneWoW_AltTracker_Accounting", name = L["AT_DB_ACCOUNTING_NAME"], desc = L["AT_DB_ACCOUNTING_DESC"] },
        { key = "OneWoW_AltTracker_Auctions", name = L["AT_DB_AUCTIONS_NAME"], desc = L["AT_DB_AUCTIONS_DESC"] },
        { key = "OneWoW_AltTracker_Collections", name = L["AT_DB_COLLECTIONS_NAME"], desc = L["AT_DB_COLLECTIONS_DESC"] },
    }

    local function GetEntryCount(dbKey)
        local db = _G[dbKey .. "_DB"]
        if not db then return nil end
        if db.characters then
            local size = 0
            for _ in pairs(db.characters) do size = size + 1 end
            return size
        end
        local size = 0
        for _ in pairs(db) do size = size + 1 end
        return math.max(0, size - 5)
    end

    local dbCard = MakeCard(content)
    local dbTitle = AddTitle(dbCard, sharedL["DATABASE_MANAGER_TITLE"])
    local dbDesc = AddBody(dbCard, sharedL["DATABASE_MANAGER_DESC"])
    local dbGrid = OneWoW_GUI:CreateCardGrid(dbCard, 2)
    for _, dbData in ipairs(databases) do
        local key = dbData.key
        local row = OneWoW_GUI:CreateDatabaseManagerRow(dbGrid, {
            name = dbData.name,
            description = dbData.desc,
            addonKey = key,
            yOffset = 0,
            getEntryCount = function()
                return GetEntryCount(key)
            end,
        })
        row:ClearAllPoints()
        dbGrid:Add(row)
    end
    function dbCard:Measure()
        local width = TextWidth(self)
        local y = -14
        dbTitle:ClearAllPoints()
        dbTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(dbTitle, width) - 8
        dbDesc:ClearAllPoints()
        dbDesc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(dbDesc, width) - 8
        local innerW = (self:GetWidth() or 0) - 30
        if innerW < 80 then innerW = width end
        dbGrid:ClearAllPoints()
        dbGrid:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        dbGrid:SetWidth(innerW)
        y = y - dbGrid:GetMeasuredHeight() - 14
        return math.abs(y)
    end
    tinsert(cards, dbCard)

    local overrideCard = MakeCard(content)
    local overrideTitle = AddTitle(overrideCard, L["STATUS_TITLE"])
    local overrideDesc = AddBody(overrideCard, L["OVERRIDE_SYSTEM_DESC"])
    local overrideBtn = OneWoW_GUI:CreateFitTextButton(overrideCard, {
        text = OPTIONS,
        height = 28,
        onClick = function()
            ns.UI.ShowProgressTrackingDialog()
        end,
    })
    function overrideCard:Measure()
        local width = TextWidth(self)
        local y = -14
        overrideTitle:ClearAllPoints()
        overrideTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(overrideTitle, width) - 8
        overrideDesc:ClearAllPoints()
        overrideDesc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(overrideDesc, width) - 8
        overrideBtn:ClearAllPoints()
        overrideBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - (overrideBtn:GetHeight() or 28) - 14
        return math.abs(y)
    end
    tinsert(cards, overrideCard)

    local layingOut = false
    local lastW = 0
    local function Relayout()
        OneWoW_GUI:LayoutSettingsCards(content, cards)
    end
    content:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and lastW and math.abs(w - lastW) < 1 then return end
        layingOut = true
        lastW = w or 0
        Relayout()
        layingOut = false
    end)
    Relayout()
    C_Timer.After(0, function()
        if layingOut then return end
        layingOut = true
        Relayout()
        layingOut = false
    end)

    parent.Activate = function()
        if layingOut then return end
        layingOut = true
        Relayout()
        layingOut = false
    end

end
