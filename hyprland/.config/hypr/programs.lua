-- Program names shared by autostart and keybinds
return {
    terminal    = "alacritty",
    fileManager = "nautilus",
    menu        = "hyprlauncher",
    lock        = "pidof hyprlock || hyprlock",
    -- gnome-control-center only shows its panels when it believes it runs on GNOME
    settings    = "env XDG_CURRENT_DESKTOP=GNOME gnome-control-center",
}
