-- Host: gadamer (desktop, 2 monitors)
-- Left monitor: workspaces 1-4, right monitor: 5-10

hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60", position = "0x0",    scale = 1 })
hl.monitor({ output = "DP-3",     mode = "1920x1080@60", position = "1920x0", scale = 1 })

for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor   = i <= 4 and "HDMI-A-2" or "DP-3",
        default   = (i == 1 or i == 5),
    })
end

-- DP-3 is the primary monitor in GNOME; start with the cursor and focus there
hl.config({ cursor = { default_monitor = "DP-3" } })
