local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "screenshotachievements",
    games       = { "retail", "forever" },
    title       = "SCREENSHOTACH_TITLE",
    category    = "CONVENIENCE",
    description = "SCREENSHOTACH_DESC",
    version     = "1.0",
    author      = "1W Team",
    contact     = "support@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {},
    preview     = false,
    defaultEnabled = false,
    _frame      = nil,
})
