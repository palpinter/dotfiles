-- Window rules

hl.window_rule({
    name  = "scratchpad-term",
    match = { class = "^(scratchpad-term)$" },
    workspace = "special:term silent",
    float  = true,
    size   = "1400 900",
    center = true,
})

hl.window_rule({
    -- Ignore maximize requests from all apps
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

-- Small dialogs that GNOME shows floating
for _, class in ipairs({
    "org.pulseaudio.pavucontrol", "blueman-manager", "nm-connection-editor",
    "hyprland-share-picker", "org.gnome.Settings", "nwg-look", "nwg-displays",
    "qt6ct", "kvantummanager", "com.gabm.satty",
}) do
    hl.window_rule({ name = "float-" .. class, match = { class = "^(" .. class .. ")$" }, float = true, center = true })
end

-- Browser picture-in-picture (Meet, YouTube) stays on top
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture.in.[Pp]icture|Kép a képben)$" },
    float = true,
    pin   = true,
    size  = "640 360",
    move  = "monitor_w-660 monitor_h-400",
})

-- Meet "sharing this tab" bar floats instead of taking a tile
hl.window_rule({
    name  = "meet-sharing-bar",
    match = { title = ".*(is sharing|megosztja).*" },
    float = true,
})
