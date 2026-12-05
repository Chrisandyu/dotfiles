#!/usr/bin/env bash

set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
cd "$repo"

# trailing / replaces all things in folder
files=(
    "$HOME/.config/hypr/hyprland.lua"                          "hyprland.lua"
    "$HOME/.config/hypr/hypridle.conf"                         "hypridle.conf"
    "$HOME/.config/hypr/hyprlock.conf"                         "hyprlock.conf"
    "$HOME/.config/hypr/hyprsunset.conf"                       "hyprsunset.conf"
    "$HOME/.config/hypr/pyprland.toml"                         "pyprland.toml"
    "$HOME/.config/hypr/hyprlock/"                             "hyprlock/"
    "$HOME/.config/wlogout/"                                   "wlogout/"
    "$HOME/.config/waybar/user-style.css"                      "waybar/user-style.css"
    "$HOME/.config/waybar/layouts/lay1.jsonc"                  "waybar/layouts/lay1.jsonc"
    "$HOME/.config/waybar/styles/lay1.css"                     "waybar/styles/lay1.css"
    "$HOME/.config/waybar/includes/"                           "waybar/includes/"
    "$HOME/.config/kitty/kitty.conf"                           "kitty/kitty.conf"
    "$HOME/.config/kitty/hyde.conf"                            "kitty/hyde.conf"
    "$HOME/.config/kitty/kanagawa-paper.conf"                  "kitty/kanagawa-paper.conf"
    "$HOME/.config/rofi/"                                      "rofi/"
    "$HOME/.config/mako/config"                                "mako/config"
    "$HOME/.config/yazi/theme.toml"                            "yazi/theme.toml"
    "$HOME/.config/yazi/yazi.toml"                             "yazi/yazi.toml"
    "$HOME/.config/yazi/keymap.toml"                           "yazi/keymap.toml"
    "$HOME/.config/yazi/package.toml"                          "yazi/package.toml"
    "$HOME/.config/gtk-3.0/settings.ini"                       "gtk-3.0/settings.ini"
    "$HOME/.config/zsh/user.zsh"                               "zsh/user.zsh"
    "$HOME/.config/zsh/.p10k.zsh"                              "zsh/.p10k.zsh"
    "$HOME/.local/bin/custom-colors"                           "custom-colors"
    "$HOME/.local/bin/wlogout-custom"                          "wlogout-custom"
    "$HOME/.local/bin/clipboard"                               "clipboard"
    "$HOME/.local/share/applications/yazi-float.desktop"       "applications/yazi-float.desktop"
    "$HOME/.config/custom-colors/"                             "custom-colors-picks/"
    "$HOME/.config/hyde/wallbash/always/custom-colors.dcol"    "custom-colors.dcol"
)

for ((i = 0; i < ${#files[@]}; i += 2)); do
    src="${files[i]}"
    dest="${files[i + 1]}"
    mkdir -p "$(dirname "$dest")"
    rsync -a --delete "$src" "$dest"
done

# explicit installs only, so the new laptop can reinstall from it
pacman -Qqe > packages.txt
