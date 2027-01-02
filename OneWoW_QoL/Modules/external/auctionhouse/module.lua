local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "auctionhouse",
    games       = { "retail" },
    title       = "AUCTIONHOUSE_TITLE",
    category    = "ECONOMY",
    description = "AUCTIONHOUSE_DESC",
    version     = "1.0",
    author      = "1W Team",
    contact     = "support@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {},
    preview     = false,
    defaultEnabled = true,
    _eventFrame = nil,
})
