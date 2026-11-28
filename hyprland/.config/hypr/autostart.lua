-- Session components. They start here and not as enabled user units, because an
-- enabled unit would hang off graphical-session.target and start under GNOME too.
-- `uwsm app --` puts each one in its own systemd scope so logs land in the journal.

local P = require("programs")

local function app(cmd)
    hl.exec_cmd("uwsm app -- " .. cmd)
end

hl.on("hyprland.start", function()
    app("waybar")
    app("hyprpaper")
    app("swaync")
    app("hypridle")
    app("hyprsunset")
    app("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    app("swayosd-server")
    app("nm-applet --indicator")
    app("blueman-applet")
    app("udiskie --tray")
    -- Clipboard history (GNOME: clipboard-indicator)
    app("wl-paste --type text --watch cliphist store")
    app("wl-paste --type image --watch cliphist store")
    app(P.terminal)
end)
