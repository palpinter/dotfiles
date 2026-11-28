-- Hyprland config (Lua, Hyprland >= 0.57). Wiki: https://wiki.hypr.land/configuring/
--
-- Runs next to GNOME on the same account: nothing here may change global state
-- (environment.d, enabled user units). Session env lives in ~/.config/uwsm/env-hyprland.
--
-- Modules (require() resolves relative to this directory):
--   programs   shared program names
--   hosts/<hostname>   monitors and workspace placement for this machine
--   look, input, autostart, keybinds, rules

local function hostname()
    local f = io.open("/etc/hostname")
    if not f then return "unknown" end
    local name = f:read("*l") or "unknown"
    f:close()
    return name
end

local host = hostname()
local ok, err = pcall(require, "hosts." .. host)
if not ok then
    -- Unknown machine: let Hyprland pick sane defaults, but say so
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    hl.on("hyprland.start", function()
        hl.notification.create({ text = "Nincs hosts/" .. host .. ".lua – alapértelmezett monitorbeállítás", timeout = 8000 })
    end)
    if not tostring(err):find("not found") then error(err) end
end

require("look")
require("input")
require("autostart")
require("keybinds")
require("rules")
