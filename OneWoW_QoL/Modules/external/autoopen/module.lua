local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "autoopen",
    games       = { "retail", "forever" },
    title       = "AUTOOPEN_TITLE",
    category    = "CONVENIENCE",
    description = "AUTOOPEN_DESC",
    version     = "1.0",
    author      = "1W Team",
    contact     = "support@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {},
    preview     = false,
    _frame      = nil,
    _atMail     = false,
    _tempBlacklist = {},
})
