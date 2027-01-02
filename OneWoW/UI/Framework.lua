-- ============================================================================
-- OneWoW/UI/Framework.lua
-- INTERNAL BRIDGE ONLY - Do NOT add UI creation code here.
-- All shared UI functions belong in the OneWoW_GUI toolkit (OneWoW/GUI/).
-- Font functions (ApplyFont, ApplyFontToFrame, SafeSetFont, CreateFS) are
-- called directly from OneWoW_GUI. No per-addon bridges.
-- ============================================================================
local _, ns = ...

ns.UI = ns.UI or {}
