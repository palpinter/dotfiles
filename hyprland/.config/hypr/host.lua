-- This machine's hostname; per-host files live under hosts/ (see hyprland.lua)
local f = io.open("/etc/hostname")
if not f then return "unknown" end
local name = f:read("*l") or "unknown"
f:close()
return name
