local _, ns = ...

local MapWorldToolsModule = ns.ModuleRegistry:Current()
if not MapWorldToolsModule then return end
local M = MapWorldToolsModule

-- Fog reveal paints unexplored overlay art from ns.MapWorldFogArt (uiMapID ->
-- overlay records). Explored pieces come from C_MapExplorationInfo; anything
-- still missing is drawn onto the exploration pin.

local worldFogTextures = {}
local battlefieldFogTextures = {}

local function GetToggle(id)
    return ns.ModuleRegistry:GetToggleValue("map_world_tools", id)
end

local function GetSettings()
    return M.GetSettings()
end

local function ResetPooledTexture(pool, texture)
    texture:SetVertexColor(1, 1, 1, 1)
    return Pool_HideAndClearAnchors(pool, texture)
end

local function UnexploredTintRGBA()
    local s = GetSettings()
    local r = (s.unexploredTintR or s.fogTintR or 255) / 255
    local g = (s.unexploredTintG or s.fogTintG or 255) / 255
    local b = (s.unexploredTintB or s.fogTintB or 255) / 255
    local a = s.unexploredTintA
    if a == nil then a = 1 end
    return r, g, b, a
end

function M.RefreshExploreTint()
    if not GetToggle("tintUnexplored") then return end
    local r, g, b, a = UnexploredTintRGBA()
    for i = 1, #worldFogTextures do
        worldFogTextures[i]:SetVertexColor(r, g, b, a)
    end
    for i = 1, #battlefieldFogTextures do
        battlefieldFogTextures[i]:SetVertexColor(r, g, b, a)
    end
end

local function ExploredOverlayKeys(mapID)
    local seen = {}
    local explored = C_MapExplorationInfo.GetExploredMapTextures(mapID)
    if not explored then
        return seen
    end
    for _, info in ipairs(explored) do
        seen[info.textureWidth .. ":" .. info.textureHeight .. ":" .. info.offsetX .. ":" .. info.offsetY] = true
    end
    return seen
end

local function OverlayKey(overlay)
    return overlay.w .. ":" .. overlay.h .. ":" .. overlay.x .. ":" .. overlay.y
end

local function PlayerFactionTag()
    local tag = UnitFactionGroup("player")
    return tag
end

local function OverlayAllowed(overlay)
    if overlay.faction and overlay.faction ~= PlayerFactionTag() then
        return false
    end
    return true
end

local function NextPow2AtLeast(value, floorValue)
    local size = floorValue
    while size < value do
        size = size * 2
    end
    return size
end

local function PaintOverlayTiles(pin, overlay, tileWidth, tileHeight, outList, fullUpdate, tintOn, tr, tg, tb, ta)
    local cols = math.ceil(overlay.w / tileWidth)
    local rows = math.ceil(overlay.h / tileHeight)
    local fileIndex = 1
    for row = 1, rows do
        local pixelH = tileHeight
        if row == rows then
            pixelH = overlay.h % tileHeight
            if pixelH == 0 then pixelH = tileHeight end
        end
        local fileH = (row == rows) and NextPow2AtLeast(pixelH, 16) or tileHeight
        for col = 1, cols do
            local pixelW = tileWidth
            if col == cols then
                pixelW = overlay.w % tileWidth
                if pixelW == 0 then pixelW = tileWidth end
            end
            local fileW = (col == cols) and NextPow2AtLeast(pixelW, 16) or tileWidth
            local texture = pin.overlayTexturePool:Acquire()
            tinsert(outList, texture)
            texture:SetSize(pixelW, pixelH)
            texture:SetTexCoord(0, pixelW / fileW, 0, pixelH / fileH)
            texture:SetPoint("TOPLEFT", overlay.x + tileWidth * (col - 1), -(overlay.y + tileHeight * (row - 1)))
            local fileID = overlay.files[fileIndex]
            if fileID then
                texture:SetTexture(fileID, nil, nil, "TRILINEAR")
            end
            fileIndex = fileIndex + 1
            texture:SetDrawLayer("ARTWORK", -1)
            texture:Show()
            if fullUpdate and pin.textureLoadGroup and pin.textureLoadGroup.AddTexture then
                pin.textureLoadGroup:AddTexture(texture)
            end
            if tintOn then
                texture:SetVertexColor(tr, tg, tb, ta)
            else
                texture:SetVertexColor(1, 1, 1, 1)
            end
        end
    end
end

local function PaintMissingFog(pin, mapID, overlays, outList, fullUpdate)
    if not overlays then return end

    local explored = ExploredOverlayKeys(mapID)
    pin.layerIndex = pin:GetMap():GetCanvasContainer():GetCurrentLayerIndex()
    local layers = C_Map.GetMapArtLayers(mapID)
    local layerInfo = layers and layers[pin.layerIndex]
    if not layerInfo then return end

    local mapInfo = C_Map.GetMapInfo(mapID)
    local zoneMap = mapInfo and mapInfo.mapType == Enum.UIMapType.Zone
    local tintOn = GetToggle("tintUnexplored") and zoneMap
    local tr, tg, tb, ta = UnexploredTintRGBA()

    for _, overlay in ipairs(overlays) do
        if OverlayAllowed(overlay) and not explored[OverlayKey(overlay)] then
            PaintOverlayTiles(pin, overlay, layerInfo.tileWidth, layerInfo.tileHeight, outList, fullUpdate, tintOn, tr, tg, tb, ta)
        end
    end
end

local function ClearFogTextures(list)
    for _, tex in ipairs(list) do
        if tex and tex.SetVertexColor then
            tex:SetVertexColor(1, 1, 1, 1)
        end
    end
    wipe(list)
end

local function FogArtForMap(mapID)
    local catalog = ns.MapWorldFogArt
    if not catalog or not catalog.maps then return nil end
    return catalog.maps[mapID]
end

local function RevealFogOnMap(pin, mapID, outList, fullUpdate)
    if not ns.ModuleRegistry:IsEnabled("map_world_tools") then return end
    if not GetToggle("revealMap") then
        ClearFogTextures(outList)
        return
    end

    ClearFogTextures(outList)
    if not mapID then return end
    PaintMissingFog(pin, mapID, FogArtForMap(mapID), outList, fullUpdate)
end

local function WorldFogPostRefresh(pin, fullUpdate)
    local mapID = WorldMapFrame and WorldMapFrame.mapID
    RevealFogOnMap(pin, mapID, worldFogTextures, fullUpdate)
end

local function BattlefieldFogPostRefresh(pin, fullUpdate)
    local mapID = BattlefieldMapFrame and BattlefieldMapFrame.mapID
    RevealFogOnMap(pin, mapID, battlefieldFogTextures, fullUpdate)
end

-- Exploration pins own RefreshOverlays. Hook the live pin instances so the
-- fog pass runs after Blizzard finishes drawing explored pieces.
local function AttachFogPass(pin)
    if not pin or not pin.RefreshOverlays or pin._oneWoWFogHooked then return end
    pin._oneWoWFogHooked = true
    if pin.overlayTexturePool then
        pin.overlayTexturePool.resetterFunc = ResetPooledTexture
    end
    hooksecurefunc(pin, "RefreshOverlays", function(self, fullUpdate)
        if not self or not self.GetMap then return end
        local map = self:GetMap()
        C_Timer.After(0, function()
            if not self.GetMap then return end
            if self:GetMap() ~= map then return end
            if map == WorldMapFrame then
                WorldFogPostRefresh(self, fullUpdate)
            elseif BattlefieldMapFrame and map == BattlefieldMapFrame then
                BattlefieldFogPostRefresh(self, fullUpdate)
            end
        end)
    end)
end

local function AttachFogPassOnCanvas(frame)
    if not frame or not frame.EnumeratePinsByTemplate then return end
    for pin in frame:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
        AttachFogPass(pin)
    end
end

local function AttachFogPassOnOpenMaps()
    AttachFogPassOnCanvas(WorldMapFrame)
    AttachFogPassOnCanvas(BattlefieldMapFrame)
end

local fogHooksReady = false
local worldMapShowHooked = false
local battlefieldShowHooked = false

local function WatchBattlefieldMapShow()
    if battlefieldShowHooked or not BattlefieldMapFrame then return end
    battlefieldShowHooked = true
    hooksecurefunc(BattlefieldMapFrame, "Show", function()
        AttachFogPassOnCanvas(BattlefieldMapFrame)
    end)
end

local function InstallFogRevealHooks()
    if fogHooksReady then
        AttachFogPassOnOpenMaps()
        return
    end
    fogHooksReady = true

    AttachFogPassOnOpenMaps()

    if WorldMapFrame and not worldMapShowHooked then
        worldMapShowHooked = true
        hooksecurefunc(WorldMapFrame, "Show", function()
            AttachFogPassOnCanvas(WorldMapFrame)
        end)
    end

    WatchBattlefieldMapShow()

    -- Pins can appear one frame after the map canvas is shown.
    C_Timer.After(0, AttachFogPassOnOpenMaps)

    EventUtil.ContinueOnAddOnLoaded("Blizzard_BattlefieldMap", function()
        AttachFogPassOnCanvas(BattlefieldMapFrame)
        WatchBattlefieldMapShow()
    end)
end

function M.InstallExploreReveal()
    if M._exploreRevealInstalled then return end
    InstallFogRevealHooks()
    M._exploreRevealInstalled = true
end

function M.RefreshExploreAppearance()
    M.SafeRefreshWorldMap()
    if BattlefieldMapFrame and BattlefieldMapFrame.mapID then
        local sc = BattlefieldMapFrame.ScrollContainer
        if sc and sc.zoomLevels then
            BattlefieldMapFrame:RefreshAll()
        end
    end
end
