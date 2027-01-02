local _, ns = ...

-- ============================================================================
-- Disenchant allowlist and loot rules
-- ============================================================================
-- Generated from Blizzard game data (Item.db2, ItemSparse.db2,
-- ItemDisenchantLoot.db2). Allowlist IDs have ItemSparse
-- DISENCHANT_TO_LOOT_TABLE, quality Uncommon through Epic, and a
-- class/subclass that ItemDisenchantLoot does not already cover.
-- Loot rules list class/subclass/quality rows from ItemDisenchantLoot;
-- subclassID -1 means any subclass. Runtime allow/block overrides still win.
-- Generated file, do not edit by hand.
-- ============================================================================

ns.DisenchantAllowlist = {
    [137195] = true, -- Highmountain Armor
    [137221] = true, -- Enchanted Raven Sigil
    [137286] = true, -- Fel-Crusted Rune
    [181991] = true, -- Antique Stalker's Bow
    [182021] = true, -- Antique Kyrian Javelin
    [182043] = true, -- Antique Necromancer's Staff
    [182067] = true, -- Antique Duelist's Rapier
    [190336] = true, -- Thrumming Powerstone
    [198675] = true, -- Lava-Infused Seed
    [198689] = true, -- Stormbound Horn
    [198694] = true, -- Enriched Earthen Shard
    [198798] = true, -- Flashfrozen Scroll
    [198799] = true, -- Forgotten Arcane Tome
    [198800] = true, -- Fractured Titanic Sphere
    [200479] = true, -- Sophic Amalgamation
    [200939] = true, -- Chromatic Pocketwatch
    [200940] = true, -- Everflowing Inkwell
    [200941] = true, -- Seal of Order
    [200942] = true, -- Vibrant Emulsion
    [200943] = true, -- Whispering Band
    [200945] = true, -- Valiant Hammer
    [200946] = true, -- Thunderous Blade
    [200947] = true, -- Carving of Awakening
    [201356] = true, -- Glimmer of Fire
    [201357] = true, -- Glimmer of Frost
    [201358] = true, -- Glimmer of Air
    [201359] = true, -- Glimmer of Earth
    [201360] = true, -- Glimmer of Order
    [204990] = true, -- Lava-Drenched Shadow Crystal
    [204999] = true, -- Shimmering Aqueous Orb
    [205001] = true, -- Resonating Arcane Crystal
    [210228] = true, -- Pure Dream Water
    [210231] = true, -- Everburning Core
    [210234] = true, -- Essence of Dreams
    [242266] = true, -- World of Wardcraft
    [242267] = true, -- From Arcanist to Archmage
    [242268] = true, -- If You Give a Crusader an Enchant
    [242363] = true, -- Who, What, Where, When, and Die! Five Keys to a Good Inquisition
    [247883] = true, -- Crude Wax Effigy
    [275724] = true, -- Hexed Pendant
}

ns.DisenchantLootRules = {
    retail = {
        { classID = 2, subclassID = -1, quality = 2 },
        { classID = 2, subclassID = -1, quality = 3 },
        { classID = 2, subclassID = -1, quality = 4 },
        { classID = 3, subclassID = 11, quality = 2 },
        { classID = 3, subclassID = 11, quality = 3 },
        { classID = 3, subclassID = 11, quality = 4 },
        { classID = 4, subclassID = -1, quality = 2 },
        { classID = 4, subclassID = -1, quality = 3 },
        { classID = 4, subclassID = -1, quality = 4 },
        { classID = 19, subclassID = -1, quality = 2 },
        { classID = 19, subclassID = -1, quality = 3 },
        { classID = 19, subclassID = -1, quality = 4 },
    },
    forever = {
        { classID = 2, subclassID = -1, quality = 2 },
        { classID = 2, subclassID = -1, quality = 3 },
        { classID = 2, subclassID = -1, quality = 4 },
        { classID = 4, subclassID = -1, quality = 2 },
        { classID = 4, subclassID = -1, quality = 3 },
        { classID = 4, subclassID = -1, quality = 4 },
    },
}
