local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "frFR", {

    ["INSPECTMOG_TITLE"] = "Inspecter l'équipement",
    ["INSPECTMOG_DESC"] = "Ajoute un panneau latéral à la fenêtre d'inspection répertoriant l'équipement porté par le joueur que vous inspectez. Enregistrez toute la liste dans une note de joueur OneWoW Notes, ou Maj-cliquez un objet pour l'ajouter à vos notes d'objets.",

    ["INSPECTMOG_ADD_ALL"] = "Tout ajouter",
    ["INSPECTMOG_PANEL_TITLE"] = "Outil d'inspection de transmog",
    ["INSPECTMOG_NO_DATA"] = "Aucune donnée d'inspection disponible.",
    ["INSPECTMOG_UNKNOWN_PLAYER"] = "Joueur inspecté",
    ["INSPECTMOG_NATIVE_APPEARANCE"] = "Apparence d'origine",
    ["INSPECTMOG_SOURCE_FORMAT"] = "Source #%d",
    ["INSPECTMOG_APPEARANCE_SOURCE_FORMAT"] = "Source d'apparence : %d",

    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED"] = "Maj-clic pour ajouter l'objet équipé à Notes > Objets",
    ["INSPECTMOG_TT_SHIFT_ADD_EQUIPPED_COLL"] = "Maj-clic pour ajouter l'apparence de cet objet à Notes > Objets de collection",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE"] = "Maj-clic pour ajouter l'apparence de transmog à Notes > Objets",
    ["INSPECTMOG_TT_SHIFT_ADD_APPEARANCE_COLL"] = "Maj-clic pour ajouter l'apparence de transmog à Notes > Objets de collection",
    ["INSPECTMOG_ROUTE_COLLECTIBLES"] = "Ajouter les apparences aux Objets de collection",
    ["INSPECTMOG_TT_PREVIEW_EQUIPPED"] = "Ctrl-clic pour prévisualiser l'objet équipé",
    ["INSPECTMOG_TT_PREVIEW_APPEARANCE"] = "Ctrl-clic pour prévisualiser l'apparence de transmog",
    ["INSPECTMOG_TT_HIDDEN_APPEARANCE"] = "Les apparences masquées ne sont pas ajoutées aux notes d'objets",
    ["INSPECTMOG_TT_ADD_ALL_TITLE"] = "Ajouter tout le transmog",
    ["INSPECTMOG_TT_ADD_ALL_DESC"] = "Ajoute tous les objets d'apparence de transmog visibles à Notes > Objets.",




})
