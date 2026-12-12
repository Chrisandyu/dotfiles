# shared by sync.sh and restore.sh
# source, then where it goes in the repo; a trailing / mirrors the whole folder
files=(
    # hyprland, lock, idle, night light
    "$HOME/.config/hypr/hyprland.lua"                          "hypr/hyprland.lua"
    "$HOME/.config/hypr/hypridle.conf"                         "hypr/hypridle.conf"
    "$HOME/.config/hypr/hyprlock.conf"                         "hypr/hyprlock.conf"
    "$HOME/.config/hypr/hyprsunset.conf"                       "hypr/hyprsunset.conf"
    "$HOME/.config/hypr/profile.png"                           "hypr/profile.png"
    "/etc/sddm.conf.d/zz-autologin.conf"                       "sddm/zz-autologin.conf"
    "/etc/pam.d/hyprlock"                                      "pam/hyprlock"
    "/etc/security/faillock.conf"                              "security/faillock.conf"
    "$HOME/.config/uwsm/env"                                   "uwsm/env"
    "$HOME/.config/uwsm/env-hyprland"                          "uwsm/env-hyprland"

    # bar, menus, notifications, logout screen
    "$HOME/.config/waybar/config.jsonc"                        "waybar/config.jsonc"
    "$HOME/.config/waybar/style.css"                           "waybar/style.css"
    "$HOME/.config/rofi/"                                      "rofi/"
    "$HOME/.config/mako/config"                                "mako/config"
    "$HOME/.config/wlogout/"                                   "wlogout/"

    # theming: wallpaper colours, gtk and qt
    "$HOME/.config/theme/templates/"                           "theme/templates/"
    "$HOME/.local/lib/theme/wallbash.sh"                       "theme/wallbash.sh"
    "$HOME/.local/share/themes/Wallbash-Gtk/"                  "theme/Wallbash-Gtk/"
    "$HOME/.config/custom-colors/"                             "custom-colors-picks/"
    "$HOME/.config/gtk-3.0/settings.ini"                       "gtk-3.0/settings.ini"
    "$HOME/.config/fontconfig/fonts.conf"                      "fontconfig/fonts.conf"
    "$HOME/.config/qt5ct/qt5ct.conf"                           "qt5ct/qt5ct.conf"
    "$HOME/.config/qt6ct/qt6ct.conf"                           "qt6ct/qt6ct.conf"
    "$HOME/.config/Kvantum/kvantum.kvconfig"                   "Kvantum/kvantum.kvconfig"

    # terminal, shell, file manager
    "$HOME/.config/kitty/kitty.conf"                           "kitty/kitty.conf"
    "$HOME/.config/kitty/kanagawa-paper.conf"                  "kitty/kanagawa-paper.conf"
    "$HOME/.config/kitty/launch-actions.conf"                  "kitty/launch-actions.conf"
    "$HOME/.zshrc"                                             "zsh/.zshrc"
    "$HOME/.zshenv"                                            "zsh/.zshenv"
    "$HOME/.config/starship/starship.toml"                     "starship/starship.toml"
    "$HOME/.config/yazi/theme.toml"                            "yazi/theme.toml"
    "$HOME/.config/yazi/yazi.toml"                             "yazi/yazi.toml"
    "$HOME/.config/yazi/keymap.toml"                           "yazi/keymap.toml"
    "$HOME/.config/yazi/package.toml"                          "yazi/package.toml"

    # my scripts (~/.local/bin)
    "$HOME/.local/bin/theme"                                   "bin/theme"
    "$HOME/.local/bin/custom-colors"                           "bin/custom-colors"
    "$HOME/.local/bin/keybinds"                                "bin/keybinds"
    "$HOME/.local/bin/clipboard"                               "bin/clipboard"
    "$HOME/.local/bin/screenshot"                              "bin/screenshot"
    "$HOME/.local/bin/osd"                                     "bin/osd"
    "$HOME/.local/bin/sound"                                   "bin/sound"
    "$HOME/.local/bin/wlogout-custom"                          "bin/wlogout-custom"
    "$HOME/.local/bin/yazi-apps"                               "bin/yazi-apps"
    "$HOME/.local/bin/jumpscare"                               "bin/jumpscare"
    "$HOME/.local/bin/remote"                                  "bin/remote"
    "$HOME/.local/bin/claude-reap"                             "bin/claude-reap"
    "$HOME/.local/bin/sessions"                                "bin/sessions"
    "$HOME/.config/systemd/user/claude-remote.service"         "systemd/claude-remote.service"
    "$HOME/.config/systemd/user/claude-reap.service"           "systemd/claude-reap.service"
    "$HOME/.config/systemd/user/claude-reap.timer"             "systemd/claude-reap.timer"

    # default apps, file picker, yazi app list
    "$HOME/.config/mimeapps.list"                              "mimeapps.list"
    "$HOME/.local/share/applications/yazi-float.desktop"       "applications/yazi-float.desktop"
    "$HOME/.local/share/applications/canvas.desktop"           "applications/canvas.desktop"
    "$HOME/.local/share/applications/vesktop.desktop"          "applications/vesktop.desktop"
    "$HOME/.config/zed/settings.json"                          "zed/settings.json"
    "$HOME/.config/systemd/user/yazi-apps.path"                "systemd/yazi-apps.path"
    "$HOME/.config/systemd/user/yazi-apps.service"             "systemd/yazi-apps.service"
    "$HOME/.config/xdg-desktop-portal-termfilechooser/"        "xdg-desktop-portal-termfilechooser/"
    "$HOME/.config/xdg-desktop-portal/portals.conf"            "xdg-desktop-portal/portals.conf"
)
