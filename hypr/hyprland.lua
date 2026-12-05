-- ~/.config/hypr/hyprland.lua
-- Przepisane z hyprland.conf (hyprlang) na Lua API (Hyprland >= 0.55).
-- Tryb czytany jest z pliku ~/.config/hypr/mode (ustawia go mode.py).
-- Nowy tryb = nowy wpis w tabeli MODES poniżej (+ nazwa w mode.py).

---------------------
---- TRYBY ----------
---------------------

local MODES = {
    -- laptop + monitor 4K nad HDMI
    nvidia = {
        gpu = "nvidia",
        monitors = {
            { output = "eDP-1",    mode = "1920x1080@165", position = "3840x1300", scale = 1 },
            { output = "HDMI-A-1", mode = "3840x2160@60",  position = "0x0",       scale = 1 },
            -- pivot:
            -- { output = "HDMI-A-1", mode = "preferred", position = "-1080x-2350", scale = 1, transform = 1 },
        },
        workspaces = { ["1"] = "HDMI-A-1", ["2"] = "eDP-1", ["3"] = "eDP-1" },
    },

    -- laptop na iGPU + projektor
    intel = {
        gpu = "intel",
        monitors = {
            { output = "eDP-2",    mode = "1920x1080@165", position = "auto", scale = 1 },
            { output = "HDMI-A-1", mode = "preferred",     position = "auto", scale = 1 },
        },
        focus_monitor_binds = true,
    },

    -- biurko: lewy monitor pionowo (HDMI), prawy 165 Hz (USB-C), panel laptopa wyłączony
    desktop2 = {
        gpu = "nvidia",
        monitors = {
            { output = "HDMI-A-1", mode = "3840x2160@60",     position = "0x0",       scale = 1, transform = 1 },
            { output = "DP-1",     mode = "3840x2160@164.99", position = "2160x1000", scale = 1 },
            { output = "eDP-1",    disabled = true },
        },
    },

    -- TODO: desktop1, game, present — dopisz tutaj, gdy odtworzysz ich ustawienia
}

local DEFAULT_MODE = "desktop2"

local function read_mode()
    local cfg = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
    local f = io.open(cfg .. "/hypr/mode", "r")
    if not f then return DEFAULT_MODE end
    local m = (f:read("*l") or ""):match("^%s*([%w_]+)%s*$")
    f:close()
    if m and MODES[m] then return m end
    return DEFAULT_MODE
end

local MODE_NAME = read_mode()
local MODE = MODES[MODE_NAME]
local NVIDIA = (MODE.gpu == "nvidia")

------------------
---- MONITORY ----
------------------

for _, m in ipairs(MODE.monitors) do
    hl.monitor(m)
end

-------------------------------
---- ZMIENNE ŚRODOWISKOWE -----
-------------------------------

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")

if NVIDIA then
    hl.env("XCURSOR_SIZE", "24")

    -- 1) RTX jako primary, 2) Intel
    -- UWAGA: Hyprland od dawna (Aquamarine) ignoruje WLR_DRM_DEVICES, właściwa zmienna to AQ_DRM_DEVICES.
    -- Zostawiam stare zachowanie; odkomentuj AQ_DRM_DEVICES, jeśli faktycznie chcesz wymusić GPU
    -- (sprawdź najpierw numerację w /dev/dri/by-path).
    hl.env("WLR_DRM_DEVICES", "/dev/dri/card0:/dev/dri/card1")
    -- hl.env("AQ_DRM_DEVICES", "/dev/dri/card0:/dev/dri/card1")
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("GBM_BACKEND", "nvidia-drm")
    hl.env("WLR_RENDERER_ALLOW_SOFTWARE", "0")
    -- hl.env("WLR_NO_HARDWARE_CURSORS", "1")
else
    hl.env("LIBVA_DRIVER_NAME", "iHD")
    hl.env("WLR_DRM_DEVICES", "/dev/dri/card2")
    -- hl.env("AQ_DRM_DEVICES", "/dev/dri/card2")
    hl.env("WLR_RENDERER_ALLOW_SOFTWARE", "0")
    hl.env("WLR_NO_HARDWARE_CURSORS", "1")

    hl.env("HYPRCURSOR_SIZE", "40")
    hl.env("XCURSOR_SIZE", "40")
end

-------------------
---- AUTOSTART ----
-------------------

local WALLPAPER = "~/Pictures/screenshot_1795625964.png"
-- poprzednia tapeta: "~/Pictures/linus.png"

hl.on("hyprland.start", function()
    hl.exec_cmd("foot")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaybg -m fill -i " .. WALLPAPER)
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("dunst")
    hl.exec_cmd("xdg-desktop-portal-hyprland")
    hl.exec_cmd("xdg-desktop-portal")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("hypridle")
end)

-----------------------
---- WYGLĄD / INPUT ---
-----------------------

hl.config({
    input = {
        kb_layout     = "pl",
        follow_mouse  = 1,
        accel_profile = "flat",
        -- w starym configu było 2.5, ale zakres to [-1.0, 1.0] i Hyprland i tak przycinał to do 1.0
        sensitivity   = 1.0,

        touchpad = {
            natural_scroll = true,
            scroll_factor  = 0.5,
        },
    },

    general = {
        col = {
            active_border   = "rgba(000000ff)", -- wcześniej: "rgba(e9a6ffff)"
            inactive_border = "rgba(000000cc)",
        },
        border_size = 5,                        -- wcześniej: 3
        gaps_out    = 0,
        gaps_in     = 0,
    },

    animations = {
        enabled = true,
    },

    opengl = {
        nvidia_anti_flicker = false,
    },

    decoration = {
        rounding = 0,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = false,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    cursor = {
        -- nvidia: domyślnie (sprzętowy kursor), intel: wyłączony
        no_hardware_cursors = NVIDIA and 2 or 1,
    },
})

-- animacje (speed w decysekundach, jak wcześniej)
hl.animation({ leaf = "windows",    enabled = true,  speed = 3, bezier = "default", style = "popin" })
hl.animation({ leaf = "layers",     enabled = true,  speed = 3, bezier = "default", style = "slide" })
hl.animation({ leaf = "fade",       enabled = false })
hl.animation({ leaf = "border",     enabled = true,  speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true,  speed = 3, bezier = "default", style = "slide" })

-------------------
---- WORKSPACES ---
-------------------

for i = 1, 3 do
    local ws = tostring(i)
    local mon = MODE.workspaces and MODE.workspaces[ws]
    if mon then
        hl.workspace_rule({ workspace = ws, monitor = mon, persistent = true })
    else
        hl.workspace_rule({ workspace = ws, persistent = true })
    end
end

------------------
---- BINDY -------
------------------

local mod = "SUPER"

hl.bind(mod .. " + Return", hl.dsp.exec_cmd("foot"))
hl.bind(mod .. " + space",  hl.dsp.exec_cmd("wofi --show drun"))
hl.bind(mod .. " + W",      hl.dsp.window.close())
hl.bind(mod .. " + M",      hl.dsp.exit())
hl.bind("CTRL + F12",       hl.dsp.exec_cmd("guake"))
-- hl.bind(mod .. " + L",   hl.dsp.exec_cmd("hyprlock"))  -- wyłączone (kolidowało z focusem w prawo)
hl.bind(mod .. " + F",           hl.dsp.window.float({ action = "toggle" }))   -- togglefloating
hl.bind(mod .. " + SHIFT + F",   hl.dsp.window.float({ action = "disable" }))  -- settiled

-- focus (strzałki + vim)
local dirs = {
    { "left",  "H", "left"  },
    { "right", "L", "right" },
    { "up",    "K", "up"    },
    { "down",  "J", "down"  },
}

for _, d in ipairs(dirs) do
    local arrow, vim, dir = d[1], d[2], d[3]
    hl.bind(mod .. " + " .. arrow, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + " .. vim,   hl.dsp.focus({ direction = dir }))
end

-- przesuwanie okien
for _, d in ipairs(dirs) do
    local arrow, vim, dir = d[1], d[2], d[3]
    hl.bind(mod .. " + SHIFT + " .. arrow, hl.dsp.window.move({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. vim,   hl.dsp.window.move({ direction = dir }))
end

-- mysz: przesuwanie / zmiana rozmiaru
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- okna między monitorami
hl.bind("CTRL + SUPER + ALT + left",  hl.dsp.window.move({ monitor = "-1" }))
hl.bind("CTRL + SUPER + ALT + right", hl.dsp.window.move({ monitor = "+1" }))
hl.bind("CTRL + SUPER + ALT + H",     hl.dsp.window.move({ monitor = "-1" }))
hl.bind("CTRL + SUPER + ALT + L",     hl.dsp.window.move({ monitor = "+1" }))

-- tylko w trybach z focus_monitor_binds (intel): focus między monitorami
-- (tak jak w starym configu te bindy dokładają się do powyższych)
if MODE.focus_monitor_binds then
    hl.bind("CTRL + SUPER + ALT + left",  hl.dsp.focus({ monitor = "-1" }))
    hl.bind("CTRL + SUPER + ALT + right", hl.dsp.focus({ monitor = "+1" }))
end

-- screenshoty
hl.bind("Print",
    hl.dsp.exec_cmd([[grim -g "$(slurp)" /tmp/screenshot_$(date +%s).png && mv /tmp/screenshot_*.png ~/Pictures/]]))
hl.bind("SHIFT + Print",
    hl.dsp.exec_cmd([[grim -g "$(slurp)" /tmp/swap_ss.png && swappy -f /tmp/swap_ss.png]]))
hl.bind(mod .. " + SHIFT + S",
    hl.dsp.exec_cmd([[grim -g "$(slurp)" /tmp/clip_ss.png && wl-copy < /tmp/clip_ss.png]]))

-- multimedia
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play"))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"))
-- hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl pause"))
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +3%"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -3%"))

-- workspace'y
hl.bind("CTRL + ALT + left",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind("CTRL + ALT + right", hl.dsp.focus({ workspace = "e+1" }))

for i = 1, 3 do
    hl.bind("CTRL + ALT + " .. i, hl.dsp.focus({ workspace = tostring(i) }))
end

-- przenieś okno na sąsiedni workspace (i podąż za nim, jak movetoworkspace)
hl.bind("CTRL + SUPER + left",  hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("CTRL + SUPER + right", hl.dsp.window.move({ workspace = "r+1" }))
