local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "zhCN", {

    ["INSPECTMOG_TITLE"] = "查看装备",
    ["INSPECTMOG_DESC"] = "在查看窗口添加一个侧边面板，列出你所查看玩家已装备的装备。可将整个列表保存到 OneWoW Notes 的玩家笔记中，或 Shift 点击任意物品将其添加到你的物品笔记。",

    ["INSPECTMOG_ADD_ALL"] = "全部添加",
    ["INSPECTMOG_PANEL_TITLE"] = "幻化查看工具",
    ["INSPECTMOG_NO_DATA"] = "没有可用的查看数据。",
    ["INSPECTMOG_UNKNOWN_PLAYER"] = "被查看的玩家",
    ["INSPECTMOG_NATIVE_APPEARANCE"] = "原始外观",
    ["INSPECTMOG_SOURCE_FORMAT"] = "来源 #%d",
    ["INSPECTMOG_APPEARANCE_SOURCE_FORMAT"] = "外观来源：%d",

    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED"] = "Shift 点击以将已装备物品添加到 Notes > 物品",
    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED_COLL"] = "Shift 点击以将此物品的外观添加到 Notes > 收藏品",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE"] = "Shift 点击以将幻化外观添加到 Notes > 物品",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE_COLL"] = "Shift 点击以将幻化外观添加到 Notes > 收藏品",
    ["INSPECTMOG_ROUTE_COLLECTIBLES"] = "将外观添加到收藏品",
    ["INSPECTMOG_TT_PREVIEW_EQUIPPED"] = "Ctrl 点击以预览已装备物品",
    ["INSPECTMOG_TT_PREVIEW_APPEARANCE"] = "Ctrl 点击以预览幻化外观",
    ["INSPECTMOG_TT_HIDDEN_APPEARANCE"] = "隐藏的外观不会被添加到物品笔记",
    ["INSPECTMOG_TT_ADD_ALL_TITLE"] = "添加全部幻化",
    ["INSPECTMOG_TT_ADD_ALL_DESC"] = "将所有可见的幻化外观物品添加到 Notes > 物品。",




})
