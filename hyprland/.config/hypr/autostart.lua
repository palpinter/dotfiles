-- Session components. They start here and not as enabled user units, because an
-- enabled unit would hang off graphical-session.target and start under GNOME too.
-- `uwsm app --` puts each one in its own systemd scope so logs land in the journal.

local P = require("programs")
local host = require("host")

local hypr_dir = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"

local function app(cmd)
    hl.exec_cmd("uwsm app -- " .. cmd)
end

-- hosts/<hostname>-<file> replaces the shared <file> for daemons that take -c,
-- so each machine can mirror its own GNOME settings (e.g. the idle timeout)
local function host_config(file)
    local path = hypr_dir .. "/hosts/" .. host .. "-" .. file
    local f = io.open(path)
    if not f then return "" end
    f:close()
    return " -c " .. path
end

hl.on("hyprland.start", function()
    app("waybar")
    app("hyprpaper")
    app("swaync")
    app("hypridle" .. host_config("hypridle.conf"))
    app("hyprsunset")
    app("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    app("swayosd-server")
    app("nm-applet --indicator")
    -- Only on machines with a Bluetooth adapter (siddhartha has none)
    hl.exec_cmd("[ -e /sys/class/bluetooth/hci0 ] && uwsm app -- blueman-applet")
    app("udiskie --tray")
    -- Clipboard history (GNOME: clipboard-indicator)
    app("wl-paste --type text --watch cliphist store")
    app("wl-paste --type image --watch cliphist store")
    app(P.terminal)
end)
