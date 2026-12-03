-- Host: siddhartha (Dell OptiPlex 7070, 2x Dell U2412M 1920x1200)
-- Same layout as GNOME (~/.config/monitors.xml) and as gadamer:
-- left monitor workspaces 1-4, right monitor (GNOME primary) 5-10

hl.monitor({ output = "DP-2", mode = "1920x1200@59.95", position = "0x0",    scale = 1 })
hl.monitor({ output = "DP-1", mode = "1920x1200@59.95", position = "1920x0", scale = 1 })

for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor   = i <= 4 and "DP-2" or "DP-1",
        default   = (i == 1 or i == 5),
    })
end

-- DP-1 is the primary monitor in GNOME; start with the cursor and focus there
hl.config({ cursor = { default_monitor = "DP-1" } })

-- Pointer speed as in GNOME (org.gnome.desktop.peripherals.mouse speed, same -1..1 scale)
hl.config({ input = { sensitivity = -0.36 } })

-- Idle timeout: hosts/siddhartha-hypridle.conf
