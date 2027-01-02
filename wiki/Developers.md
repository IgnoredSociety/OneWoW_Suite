This wiki is for **players**. Do not treat this page as a second Docs tree.

## How the suite is shaped

* **`OneWoW`** is always loaded: hub UI, shared `OneWoW_GUI` toolkit, themes, locales, Manage Features, and shared services (search/predicate engine, collectibles, overlays, and more).
* **Feature modules** (`OneWoW_Bags`, `OneWoW_QoL`, `OneWoW_Mail`, …) are separate Load-on-Demand addons. Disabling one in Manage Features **unloads** it.
* **Data stores** (`OneWoW_CatDB_*`, `OneWoW_AltTracker_*`) feed parent features (and some consumers like Shopping List / Mail) without their own player hub. Catalog databases are per-expansion CatDB addons, Other, and Tradeskills. Turning Catalog off stops those Catalog packs from loading.
* Cross-unit reads go through published `_API` surfaces and core services — not by reaching into another unit’s SavedVariables.

## Start here

| Topic | Page |
|-------|------|
| QoL module list | [MODULES.md](https://github.com/IgnoredSociety/OneWoW_Suite/blob/main/site/docs/MODULES.md) |
| Search syntax players type | [Bags Search Syntax](Bags-Search-Syntax) |
| Slash command inventory | [Slash commands](Slash-Commands) |
| In-game inspector (opt-in) | Player page: [DevTools](DevTool) · [OneWoW_Utility_DevTool/README.md](https://github.com/IgnoredSociety/OneWoW_Suite/blob/main/OneWoW_Utility_DevTool/README.md) |

## Conventions

| Location | Audience |
|----------|----------|
| GitHub Wiki (this site) | Players |
| Addon `README.md` | Players |
| [MODULES.md](https://github.com/IgnoredSociety/OneWoW_Suite/blob/main/site/docs/MODULES.md) | Players |

## Related

* [Home](Home) — player wiki entry
* [FAQ](FAQ)

### Sources

* [OneWoW_QoL/MODULES.md](https://github.com/IgnoredSociety/OneWoW_Suite/blob/main/site/docs/MODULES.md)
* [Slash commands](Slash-Commands)
