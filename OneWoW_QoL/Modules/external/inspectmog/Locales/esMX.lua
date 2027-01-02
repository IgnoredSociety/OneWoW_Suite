local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "esMX", {

    ["INSPECTMOG_TITLE"] = "Inspeccionar equipo",
    ["INSPECTMOG_DESC"] = "Añade un panel lateral a la ventana de inspección que lista el equipo puesto del jugador que estás inspeccionando. Guarda toda la lista en una nota de jugador de OneWoW Notes, o Mayús-clic en cualquier objeto para añadirlo a tus notas de objetos.",

    ["INSPECTMOG_ADD_ALL"] = "Añadir todo",
    ["INSPECTMOG_PANEL_TITLE"] = "Herramienta de inspección de transfig.",
    ["INSPECTMOG_NO_DATA"] = "No hay datos de inspección disponibles.",
    ["INSPECTMOG_UNKNOWN_PLAYER"] = "Jugador inspeccionado",
    ["INSPECTMOG_NATIVE_APPEARANCE"] = "Apariencia original",
    ["INSPECTMOG_SOURCE_FORMAT"] = "Fuente #%d",
    ["INSPECTMOG_APPEARANCE_SOURCE_FORMAT"] = "Fuente de apariencia: %d",

    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED"] = "Mayús-clic para añadir el objeto puesto a Notes > Objetos",
    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED_COLL"] = "Mayús-clic para añadir la apariencia de este objeto a Notes > Coleccionables",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE"] = "Mayús-clic para añadir la apariencia de transfiguración a Notes > Objetos",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE_COLL"] = "Mayús-clic para añadir la apariencia de transfiguración a Notes > Coleccionables",
    ["INSPECTMOG_ROUTE_COLLECTIBLES"] = "Añadir apariencias a Coleccionables",
    ["INSPECTMOG_TT_PREVIEW_EQUIPPED"] = "Ctrl-clic para previsualizar el objeto puesto",
    ["INSPECTMOG_TT_PREVIEW_APPEARANCE"] = "Ctrl-clic para previsualizar la apariencia de transfiguración",
    ["INSPECTMOG_TT_HIDDEN_APPEARANCE"] = "Las apariencias ocultas no se añaden a las notas de objetos",
    ["INSPECTMOG_TT_ADD_ALL_TITLE"] = "Añadir toda la transfiguración",
    ["INSPECTMOG_TT_ADD_ALL_DESC"] = "Añade todos los objetos de apariencia de transfiguración visibles a Notes > Objetos.",




})
