-- Keybindings. Where GNOME has a well-known shortcut it is kept
-- (Alt+Tab, Print, Super alone opens the launcher, media keys).

local P = require("programs")
local mainMod = "SUPER"

local bind = hl.bind
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

-- Session
bind(mainMod .. " + F5",     hl.dsp.reload_config())
bind(mainMod .. " + Escape", exec(P.lock))
bind(mainMod .. " + X",      exec("wlogout --protocol layer-shell"))
bind(mainMod .. " + M",      exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
bind(mainMod .. " + I",      exec(P.settings))
bind(mainMod .. " + N",      exec("swaync-client -t -sw"))           -- notification centre
bind(mainMod .. " + SHIFT + N", exec("swaync-client -d -sw"))        -- do not disturb

-- Programs
bind(mainMod .. " + Q", exec(P.terminal))
bind(mainMod .. " + E", exec(P.fileManager))
bind(mainMod .. " + R", exec(P.menu))
bind(mainMod .. " + SUPER_L", exec(P.menu), { release = true })
bind(mainMod .. " + SHIFT + V", exec("cliphist list | hyprlauncher --dmenu | cliphist decode | wl-copy"))
bind(mainMod .. " + SHIFT + C", exec("hyprpicker -a"))

-- Windows
bind(mainMod .. " + C", hl.dsp.window.close())
bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
bind(mainMod .. " + F", hl.dsp.window.fullscreen())
bind(mainMod .. " + P", hl.dsp.window.pseudo())
bind(mainMod .. " + T", hl.dsp.layout("togglesplit"))   -- was Super+J, which also moves focus down
bind("ALT + Tab", hl.dsp.window.cycle_next())

local directions = { left = "left", right = "right", up = "up", down = "down",
                     h = "left", l = "right", k = "up", j = "down" }
for key, dir in pairs(directions) do
    bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = dir }))
end

bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspaces
for i = 1, 10 do
    local key = i % 10
    bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
bind("CTRL + ALT + right", hl.dsp.focus({ workspace = "r+1" }))
bind("CTRL + ALT + left",  hl.dsp.focus({ workspace = "r-1" }))
bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scratchpad terminal (window rule in rules.lua)
bind("CTRL + Return", exec([[hyprctl clients | grep -q "scratchpad-term" || (alacritty --class scratchpad-term -T scratchpad-term &); hyprctl dispatch 'hl.dsp.workspace.toggle_special("term")']]))
bind("CTRL + SHIFT + Return", exec("alacritty --class scratchpad-term -T scratchpad-term"))

-- Media keys with on-screen display
local media = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume",  exec("swayosd-client --output-volume raise"), media)
bind("XF86AudioLowerVolume",  exec("swayosd-client --output-volume lower"), media)
bind("XF86AudioMute",         exec("swayosd-client --output-volume mute-toggle"), { locked = true })
bind("XF86AudioMicMute",      exec("swayosd-client --input-volume mute-toggle"),  { locked = true })
bind("XF86MonBrightnessUp",   exec("swayosd-client --brightness raise"), media)
bind("XF86MonBrightnessDown", exec("swayosd-client --brightness lower"), media)
bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })

-- Screenshots into the same folder GNOME uses
local shots = [[dir="$(xdg-user-dir PICTURES)/Képernyőképek"; mkdir -p "$dir"; f="$dir/Képernyőkép-$(date +%Y-%m-%d-%H-%M-%S).png"; ]]
bind("Print",         exec(shots .. [[grim "$f" && wl-copy < "$f" && notify-send -i "$f" "Képernyőkép" "Teljes képernyő mentve"]]))
bind("SHIFT + Print", exec(shots .. [[grim -g "$(slurp)" "$f" && wl-copy < "$f" && notify-send -i "$f" "Képernyőkép" "Kijelölt terület mentve"]]))
bind("CTRL + Print",  exec(shots .. [[grim -g "$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')" "$f" && wl-copy < "$f" && notify-send -i "$f" "Képernyőkép" "Aktív ablak mentve"]]))
bind("ALT + Print",   exec([[grim -g "$(slurp)" - | satty --filename - --output-filename "$(xdg-user-dir PICTURES)/Képernyőképek/Képernyőkép-$(date +%Y-%m-%d-%H-%M-%S).png" --copy-command wl-copy]]))

-- Passthrough for remote desktops and VMs: Super+F12 sends every shortcut
-- to the focused window (Remmina, xfreerdp) until Super+F12 is pressed again.
hl.define_submap("passthrough", function()
    bind(mainMod .. " + F12", hl.dsp.submap("reset"))
end)
bind(mainMod .. " + F12", hl.dsp.submap("passthrough"))
