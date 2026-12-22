-- Hyprland config, the whole thing (no HyDE)
-- size in window rules is width then height, as a share of the screen or in pixels ("900 600")

-- ============================================
-- LOOK AND FEEL
-- ============================================
hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 2,
        ["col.active_border"] = "rgba(ffffff44)",
        ["col.inactive_border"] = "rgba(ffffff11)",
        layout = "dwindle",
        resize_on_border = true,
        snap = {
            enabled = true,
            window_gap = 1,
            monitor_gap = 1,
            respect_gaps = true,
            border_overlap = true,
        },
    },
    decoration = {
        rounding = 12, -- the theme menus read this from ~/.local/bin/theme, change both
        active_opacity = 1,
        inactive_opacity = 0.87,
        fullscreen_opacity = 1,
        dim_special = 0.3,
        blur = {
            enabled = true,
            size = 6,
            passes = 3,
            new_optimizations = true,
            ignore_opacity = true,
            xray = false,
            special = true,
        },
        shadow = { enabled = false },
        glow = { enabled = false },
    },
    animations = {
        enabled = false,
    },
    input = {
        kb_layout = "us",
        repeat_delay = 300, -- ms before a held key repeats (volume, brightness, typing)
        repeat_rate = 35, -- repeats a second
        sensitivity = 0.35,
        accel_profile = "flat",
        numlock_by_default = true,
        touchpad = {
            natural_scroll = true,
            scroll_factor = 0.4,
        },
    },
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
    misc = {
        vrr = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color = "rgb(000000)", -- black behind the lock screen while it starts at boot
        anr_missed_pings = 5,
        allow_session_lock_restore = true,
        font_family = "Cantarell",
    },
    xwayland = {
        force_zero_scaling = true,
    },
})

-- ============================================
-- MONITORS
-- ============================================
-- laptop screen at 1.25, or 1920x1080 at 1 while mirrored, so it fills the 16:9 external monitor
local function apply_laptop_scale()
    local laptop = hl.get_monitor("eDP-1")
    local docked = laptop ~= nil and #laptop.mirrors > 0
    hl.monitor({
        output = "eDP-1",
        mode = docked and "1920x1080@60" or "preferred",
        position = "auto",
        scale = docked and 1 or 1.25,
    })
end

apply_laptop_scale()
hl.on("monitor.added", apply_laptop_scale)
hl.on("monitor.removed", apply_laptop_scale)

hl.monitor({ output = "desc:Samsung Electric Company LF24T450F HCPXB00872", mode = "1920x1080@75", mirror = "eDP-1" })
hl.monitor({ output = "desc:LG Electronics LG Ultra HD 0x0000382E", mode = "1920x1080@60", mirror = "eDP-1" })

-- ============================================
-- KEYBINDS
-- ============================================
-- every bind with a description shows in the cheat sheet (SUPER+/)
local function bind(keys, action, description, opts)
    opts = opts or {}
    opts.description = description
    hl.bind(keys, action, opts)
end
local exec = hl.dsp.exec_cmd
local hw = { locked = true, repeating = true }

-- apps
bind("SUPER + T", exec("kitty"), "terminal")
bind("SUPER + E", exec("kitty --class yazi-float -o confirm_os_window_close=0 -e yazi"), "file manager")
bind("SUPER + B", exec("firefox"), "browser")
bind("SUPER + A", exec("rofi -show drun"), "app launcher")
bind("SUPER + V", exec("clipboard"), "clipboard history")
bind("SUPER + SHIFT + K", exec("qalculate-gtk"), "calculator")
bind("SUPER + Y", exec("~/Documents/SXCTXT/launcher.sh"), "textbook launcher")
bind("CTRL + SHIFT + ESCAPE", exec("kitty -e btop"), "system monitor")
bind("SUPER + SLASH", exec("keybinds"), "keybind cheat sheet")

-- windows
bind("SUPER + Q", hl.dsp.window.close(), "close window")
bind("ALT + F4", hl.dsp.window.close(), "close window")
bind("SUPER + SHIFT + Q", hl.dsp.window.kill(), "force kill window")
bind("SUPER + W", hl.dsp.window.float({ action = "toggle" }), "toggle floating")
bind("SUPER + J", hl.dsp.layout("togglesplit"), "toggle split")
bind("SUPER + Left", hl.dsp.focus({ direction = "left" }), "focus left")
bind("SUPER + Right", hl.dsp.focus({ direction = "right" }), "focus right")
bind("SUPER + Up", hl.dsp.focus({ direction = "up" }), "focus up")
bind("SUPER + Down", hl.dsp.focus({ direction = "down" }), "focus down")
bind("SUPER + SHIFT + Left", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), "resize left", { repeating = true })
bind("SUPER + SHIFT + Right", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), "resize right", { repeating = true })
bind("SUPER + SHIFT + Up", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), "resize up", { repeating = true })
bind("SUPER + SHIFT + Down", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), "resize down", { repeating = true })
bind("SUPER + mouse:272", hl.dsp.window.drag(), "move window", { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "resize window", { mouse = true })

-- workspaces 1 to 5
for i = 1, 5 do
    bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }), "go to workspace " .. i)
    bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }), "move window to workspace " .. i)
    bind("SUPER + ALT + " .. i, hl.dsp.window.move({ workspace = i, follow = false }), "move window to workspace " .. i .. " and stay")
end

-- system
bind("SUPER + L", exec("loginctl lock-session"), "lock")
bind("SUPER + BACKSPACE", exec("wlogout-custom"), "logout menu")
bind("SUPER + C", exec("pkill -USR1 -x waybar"), "hide or show bar")
bind("SUPER + M", exec('hyprctl setcursor "Adwaita" 20'), "fix mouse cursor")

-- theming
bind("SUPER + SHIFT + T", exec("theme"), "pick theme")
bind("SUPER + SHIFT + W", exec("theme wall"), "pick wallpaper")
bind("SUPER + SHIFT + R", exec("theme mode"), "colour mode (auto, dark, light)")
bind("SUPER + SHIFT + C", exec("custom-colors"), "custom bar and kitty colours")

-- screenshots
bind("SUPER + P", exec("screenshot area"), "screenshot area", { release = true })
bind("SUPER + CTRL + P", exec("screenshot freeze"), "freeze screen and screenshot area", { release = true })
bind("SUPER + ALT + P", exec("screenshot monitor"), "screenshot monitor", { release = true })
bind("Print", exec("screenshot all"), "screenshot all monitors", { release = true })

-- volume, media, brightness (work on the lock screen too)
bind("F10", exec("osd mute"), "mute", { locked = true })
bind("F11", exec("osd down"), "volume down", hw)
bind("F12", exec("osd up"), "volume up", hw)
bind("XF86AudioMute", exec("osd mute"), "mute", { locked = true })
bind("XF86AudioLowerVolume", exec("osd down"), "volume down", hw)
bind("XF86AudioRaiseVolume", exec("osd up"), "volume up", hw)
bind("XF86AudioMicMute", exec("osd mic"), "mute microphone", { locked = true })
bind("XF86AudioPlay", exec("playerctl play-pause"), "play or pause", { locked = true })
bind("XF86AudioPause", exec("playerctl play-pause"), "play or pause", { locked = true })
bind("XF86AudioNext", exec("playerctl next"), "next track", { locked = true })
bind("XF86AudioPrev", exec("playerctl previous"), "previous track", { locked = true })
bind("XF86MonBrightnessUp", exec("osd bright-up"), "brightness up", hw)
bind("XF86MonBrightnessDown", exec("osd bright-down"), "brightness down", hw)

-- ============================================
-- WINDOW RULES
-- ============================================
hl.window_rule({
    name = "float_apps",
    match = { class = "^(org\\.keepassxc\\.KeePassXC|hyprland-share-picker|blueman-manager|com\\.gabm\\.satty|vlc|kvantummanager|qt[56]ct|nwg-(look|displays)|org\\.kde\\.ark|org\\.pulseaudio\\.pavucontrol|pavucontrol-qt|nm-(applet|connection-editor)|hyprpolkitagent|.*dialog.*|[Xx]dg-desktop-portal-gtk|org\\.freedesktop\\.impl\\.portal\\.desktop\\.(hyprland|gtk))$" },
    float = true,
})

hl.window_rule({
    name = "float_dialogs",
    match = { title = "^(Choose Files|Save As.*|Confirm to replace files|File Operation Progress|Open|Open File|Authentication Required|File Upload.*|Library.*|.*dialog.*|Volume Control)$" },
    float = true,
})

hl.window_rule({
    name = "picture_in_picture",
    match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture(.*))$" },
    float = true,
    move = "(monitor_w*0.73) (monitor_h*0.72)",
    size = "(monitor_w*0.25) (monitor_h*0.25)",
    pin = true,
})

hl.window_rule({
    name = "modals",
    match = { modal = true },
    float = true,
    center = true,
})

hl.window_rule({
    name = "yazi_float",
    match = { class = "^(yazi-float)$" },
    float = true,
    size = "(monitor_w*0.43) (monitor_h*0.62)",
    center = true,
})

hl.window_rule({
    name = "nmtui_float",
    match = { class = "^(nmtui-float)$" },
    float = true,
    size = "(monitor_w*0.4) (monitor_h*0.55)",
    center = true,
})

hl.window_rule({
    name = "qalculate_float",
    match = { class = "^(qalculate-gtk)$" },
    float = true,
    size = "(monitor_w*0.35) (monitor_h*0.5)",
    center = true,
})

-- blur behind the bar, menus, notifications and logout screen
hl.layer_rule({
    name = "blur_overlays",
    match = { namespace = "^(rofi|notifications|waybar|logout_dialog)$" },
    blur = true,
    ignore_alpha = true,
})

hl.layer_rule({
    name = "no_anim_selection",
    match = { namespace = "selection" },
    no_anim = true,
})

-- ============================================
-- STARTUP
-- ============================================
hl.on("hyprland.start", function()
    -- boot logs in by itself (sddm autologin), so the lock screen is the login screen
    -- wallpaper and bar only start once it's unlocked, so nothing shows behind it while it loads
    hl.exec_cmd("hyprlock --no-fade-in; awww-daemon --format xrgb & theme apply; waybar")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP QT_QPA_PLATFORMTHEME")
    hl.exec_cmd("mako")
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("wl-clip-persist --clipboard regular")
    hl.exec_cmd("nm-applet --indicator") -- wifi password prompts
    hl.exec_cmd("blueman-applet") -- bluetooth pairing prompts
    -- kdeconnectd starts once at login from /etc/xdg/autostart, no restart if it crashes
    -- hyprsunset runs as its own user service (systemctl --user status hyprsunset)
end)
