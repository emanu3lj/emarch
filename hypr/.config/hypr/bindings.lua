-- Personal keybinding overrides only.
-- Omarchy's defaults are loaded separately by hyprland.lua via
-- require("default.hypr.omarchy"), so nothing needs to be copied here.
--
-- Reference: omarchy menu keybindings --print

-- SUPER+SHIFT+A was ChatGPT by default — rebind to Claude
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai" })
