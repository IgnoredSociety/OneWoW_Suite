local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "koKR", {

    ["INSPECTMOG_TITLE"] = "장비 살펴보기",
    ["INSPECTMOG_DESC"] = "살펴보기 창에 측면 패널을 추가하여 살펴보는 플레이어가 착용한 장비를 나열합니다. 전체 목록을 OneWoW Notes 플레이어 쪽지에 저장하거나, 아이템을 Shift-클릭하여 아이템 쪽지에 추가하세요.",

    ["INSPECTMOG_ADD_ALL"] = "모두 추가",
    ["INSPECTMOG_PANEL_TITLE"] = "형상변환 살펴보기 도구",
    ["INSPECTMOG_NO_DATA"] = "사용할 수 있는 살펴보기 데이터가 없습니다.",
    ["INSPECTMOG_UNKNOWN_PLAYER"] = "살펴본 플레이어",
    ["INSPECTMOG_NATIVE_APPEARANCE"] = "기본 외형",
    ["INSPECTMOG_SOURCE_FORMAT"] = "원본 #%d",
    ["INSPECTMOG_APPEARANCE_SOURCE_FORMAT"] = "외형 원본: %d",

    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED"] = "Shift-클릭하여 착용한 아이템을 Notes > 아이템에 추가",
    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED_COLL"] = "Shift-클릭하여 이 아이템의 외형을 Notes > 수집품에 추가",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE"] = "Shift-클릭하여 형상변환 외형을 Notes > 아이템에 추가",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE_COLL"] = "Shift-클릭하여 형상변환 외형을 Notes > 수집품에 추가",
    ["INSPECTMOG_ROUTE_COLLECTIBLES"] = "외형을 수집품에 추가",
    ["INSPECTMOG_TT_PREVIEW_EQUIPPED"] = "Ctrl-클릭하여 착용한 아이템 미리 보기",
    ["INSPECTMOG_TT_PREVIEW_APPEARANCE"] = "Ctrl-클릭하여 형상변환 외형 미리 보기",
    ["INSPECTMOG_TT_HIDDEN_APPEARANCE"] = "숨겨진 외형은 아이템 쪽지에 추가되지 않습니다",
    ["INSPECTMOG_TT_ADD_ALL_TITLE"] = "모든 형상변환 추가",
    ["INSPECTMOG_TT_ADD_ALL_DESC"] = "보이는 모든 형상변환 외형 아이템을 Notes > 아이템에 추가합니다.",




})
