-- Hyprland config (Lua, Hyprland >= 0.57). Wiki: https://wiki.hypr.land/configuring/
--
-- Runs next to GNOME on the same account: nothing here may change global state
-- (environment.d, enabled user units). Session env lives in ~/.config/uwsm/env-hyprland.
--
-- Modules (require() resolves relative to this directory):
--   programs   shared program names
--   host       this machine's hostname
--   look, input, autostart, keybinds, rules
--   hosts/<hostname>   monitors, workspace placement and overrides for this machine;
--                      loaded last so its hl.config() values win over the shared ones
--   hosts/<hostname>-<file>   replaces a shared daemon config (see autostart.lua)

require("look")
require("input")
require("autostart")
require("keybinds")
require("rules")

local host = require("host")
local ok, err = pcall(require, "hosts." .. host)
if not ok then
    -- Unknown machine: let Hyprland pick sane defaults, but say so
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    hl.on("hyprland.start", function()
        hl.notification.create({ text = "Nincs hosts/" .. host .. ".lua – alapértelmezett monitorbeállítás", timeout = 8000 })
    end)
    if not tostring(err):find("not found") then error(err) end
end
