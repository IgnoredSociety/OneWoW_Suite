local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "achieveuntrack",
    games       = { "retail", "forever" },
    title       = "ACHIEVEUNTRACK_TITLE",
    category    = "CONVENIENCE",
    description = "ACHIEVEUNTRACK_DESC",
    version     = "1.0",
    author      = "1W Team",
    contact     = "support@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {},
    preview     = false,
    _frame      = nil,
})
