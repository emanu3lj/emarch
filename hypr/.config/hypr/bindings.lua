-- require("default.hypr.omarchy"), so nothing needs to be copied here.
--
-- Reference: omarchy menu keybindings --print

-- SUPER+SHIFT+A was ChatGPT by default — rebind to Claude
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai" })

-- Push-to-talk dictation was held Right Alt, which is AltGr on the Swedish
-- layout (@ $ { [ ] } \ | ~). Move it to Right Ctrl, held alone for a moment
-- like AltGr was, so Right Ctrl combos still work. Alt + Space toggle stays.
if o.dictation_installed() then
  hl.unbind("ISO_Level3_Shift")
  hl.unbind("ALT + Alt_R")
  o.bind_hold(
    "Control_R",
    "Start dictation (push-to-talk)",
    "omarchy-dictation start",
    "Stop dictation (push-to-talk)",
    "omarchy-dictation stop",
    { ignore_mods = true, long_press = true, non_consuming = true }
  )
end

-- Omakey is a keybindings card, not a tiled app: float it centered the way the
-- Super+K menu opens. It draws its own border, so Hyprland's would double up.
o.window("omakey", { float = true, center = true, border_size = 0 })
