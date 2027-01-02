local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "autorepair",
    games       = { "retail", "forever" },
    title       = "AUTOREPAIR_TITLE",
    category    = "CONVENIENCE",
    description = "AUTOREPAIR_DESC",
    version     = "1.0",
    author      = "1W Team",
    contact     = "support@onewow.net",
    link        = "https://www.onewow.net",
    toggles = {
        { id = "use_guild_bank", games = { "retail", "forever" }, label = "AUTOREPAIR_TOGGLE_GUILD", description = "AUTOREPAIR_TOGGLE_GUILD_DESC", default = true },
        { id = "repairFallback", games = { "retail", "forever" }, label = "AUTOREPAIR_TOGGLE_FALLBACK", description = "AUTOREPAIR_TOGGLE_FALLBACK_DESC", default = true },
    },
    preview = false,
    _frame = nil,
})
