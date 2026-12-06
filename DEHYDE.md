# Removing HyDE from this laptop (ThinkPad T14 Gen 1)

## Status (2026-12-06)

Done: rollback copy at `~/hyde-rollback.tar.zst`, new configs in place (sections 1 to 3 below), HyDE no longer loaded from the next login. Left: log in again and run the checklist, then section 4 (clean up) after a few days.

What replaced HyDE:
- `~/.config/hypr/hyprland.lua`: the whole Hyprland config (settings, binds, rules, startup). `hypridle.conf`, `hyprlock.conf` next to it.
- `~/.local/bin/theme`: theme / wallpaper / mode pickers and colour templates (`~/.config/theme/templates`), wallpapers in `~/.local/share/wallthemes`, cache in `~/.cache/theme`.
- `~/.local/bin/keybinds` (cheat sheet), `screenshot`, `osd` (volume/brightness).
- `~/.config/uwsm/env`, `env-hyprland`; `~/.zshrc`, `~/.zshenv`.
- Dropped: alt-tab, OCR, battery-low notifier, udiskie, pyprland dropdown, HyDE's extra binds not in `keybinds.txt`.

Goal: same look and keybinds, no HyDE. HyDE stays installed and working until the new setup is built and tested, so every step before "Switch" is safe and reversible.

## 0. Before anything

- Commit `~/Documents/backup`.
- Rollback copy: `tar -C ~ -caf ~/hyde-rollback.tar.zst .config/hyde .local/share/hyde .local/lib/hyde .local/share/hypr .config/uwsm .config/hypr .config/waybar .config/zsh .local/state/hyde` (~750 MB is the theme wallpapers; skip `.cache/hyde`, it regenerates).

## 1. What HyDE does today, and what replaces it

| HyDE part | Where | Replacement |
|---|---|---|
| Session entry: `HYPRLAND_CONFIG=~/.local/share/hypr/hyde.lua`, `hyde/shell/activate` | `~/.config/uwsm/env-hyprland.d/00-hyde.sh` | Delete; keep its Qt/Wayland env lines in a new `env-hyprland.d/10-env.sh` |
| PATH with `~/.local/bin` | `~/.config/uwsm/env.d/00-hyde.sh` | Keep the PATH line in `env.d/10-path.sh` |
| Hyprland defaults (opacity, snap, dwindle preserve_split, misc logo off, xwayland zero scaling, numlock) | `~/.local/share/hypr/lua/defaults.lua` | Copy into `hyprland.lua` |
| Keybinds | `lua/key_binds.lua` | Only the ones in `~/Downloads/keybinds.txt` + my own, in `hypr/binds.lua` |
| Window rules (floating dialogs, pavucontrol, PiP pin, modals) | `lua/window_rules.lua` | Copy the useful ones into `hypr/rules.lua` |
| Layer rules (blur waybar, rofi, mako, wlogout) | `lua/layer_rules.lua` | Copy into `hypr/rules.lua` (namespace `notifications` is mako) |
| Startup apps (run as `hyde-Hyprland-*` services) | `lua/start_up.lua` | `hl.on("hyprland.start")`: awww-daemon, waybar, mako, hyprpolkitagent, hypridle, cliphist x2, nm-applet, blueman-applet, udiskie; hyprsunset stays a user service |
| Border colours from wallpaper | `lua/dynamic.lua` + `lua_state.colors` | Theme script writes `hypr/colors.lua`, `hyprland.lua` requires it |
| Theme / wallpaper / wallbash-mode pickers | `~/.local/lib/hyde/*.sh` (~1000 lines) | One `theme` script: rofi pick theme, wallpaper, or mode (dark / light / auto) → `awww img` → vendored `wallbash.sh` → render templates → reload |
| Colour generation | `~/.local/lib/hyde/wallbash.sh` | Copy as-is (156 lines, ImageMagick), so colours stay identical |
| Colour templates (`.dcol`: first line `target|command`, then text with `<wallbash_pry1>`-style placeholders) | `~/.local/share/wallbash/`, `~/.config/hyde/wallbash/` | Keep HyDE's template format and a small renderer in the `theme` script, so the existing templates keep working. Keep: Wallbash-Gtk (gtk2/3/4), gtk-css (waybar), rasi (rofi), waybar theme.css, hypr border colours, hyprlock, qtct + Kvantum (KeePassXC, Krita, OBS), custom-colors. Drop: kitty (now Kanagawa), dunst, swaync, cava, vim, spotify, discord, wayle, chrome, code (VS Code removed), icon recolouring (icons are Tela-circle-blue), scss, shell-colors. No Firefox theming |
| Themes (wallpapers) | `~/.config/hyde/themes/*` | Move to `~/.local/share/wallthemes/<name>/` with a `theme.env` (GTK theme, icons). Drop Synth Wave, Gruvbox Retro, Edge Runner |
| GTK theme | `Wallbash-Gtk` (recoloured from wallpaper) in a **separate dconf profile** (`DCONF_PROFILE=hyde_hyprland`) | **Keep Wallbash-Gtk**, recoloured by the gtk templates; re-apply all `gsettings` in the normal dconf profile, otherwise GTK apps fall back to Adwaita |
| Volume / brightness / screenshot / lock / clipboard / keybind hint scripts | `hyde-shell …` | `wpctl`+`notify-send` progress, `brightnessctl`, `grimblast-git` (AUR, same script HyDE bundles) + `satty`, `hyprlock`, my `clipboard`, small rofi cheat sheet from `hyprctl binds -j`. OCR dropped |
| hypridle | `hyde-shell lockscreen.sh` | `hyprlock`; real timers (dim 5 min, lock 10, suspend 20 on battery) |
| hyprlock | sources `~/.local/share/hypr/hyprlock.conf` | One merged `hyprlock.conf` with my colours |
| Waybar | `style.css` imports HyDE cache, started by HyDE | `style.css` imports `~/.cache/theme/waybar.css` + `custom-colors.css` |
| Rofi | `@import ~/.cache/hyde/wallbash/wallbash.rasi` | `@import ~/.cache/theme/rofi.rasi` |
| custom-colors | reads `~/.local/state/hyde/staterc`, `~/.cache/hyde/wall.set` | Read the theme script's state file |
| Zsh | `ZDOTDIR=~/.config/zsh` (HyDE zsh; prompt is **Starship**, p10k file unused) | Plain `~/.zshrc`: Starship (`~/.config/starship/starship.toml` unchanged), `sudo` plugin, the few aliases in use (`c`, `l`, `ll`, `vc`, `fastfetch`) |
| HyDE services | `hyde-config.service`, `hyde-ipc.service` | Disable and delete |
| SDDM | `/etc/sddm.conf.d/the_hyde_project.conf`, theme `Corners` | **Keep as-is** |

## Menus (look stays the same, made faster)

- Theme and wallpaper pickers: reuse HyDE's own rofi layouts and thumbnail grid, so they look the same and show a preview of each theme. Speed: thumbnails made once and cached (HyDE re-checks every wallpaper each time), colours for each wallpaper cached after the first use, and nothing else runs before rofi opens.
- Keybind cheat sheet: plain list, no emoji or category clutter, in the style of the SUPER+SHIFT+Y animations menu (HyDE's `clipboard.rasi` style, opened near the cursor) with the window 10% more opaque.
- Small menus (custom colours, clipboard): sized to their rows, no empty gap (done already).

## 2. Build (HyDE still running)

1. Copy `wallbash.sh`, write `theme` script + templates, run it once, compare output colours with `~/.cache/hyde/wallbash/gtk.css`.
2. Write the new `hyprland.lua` + `binds.lua` + `rules.lua` + `colors.lua` as `~/.config/hypr-new/`. Check with `Hyprland --verify-config -c ~/.config/hypr-new/hyprland.lua`.
3. Write the replacement scripts, test each from a terminal.
4. Point waybar, rofi, hyprlock, hypridle, custom-colors at the new files; test each in the running session.

## 3. Switch (reversible)

1. Move `hypr-new` into place, delete `uwsm/env-hyprland.d/00-hyde.sh` and `env.d/00-hyde.sh` (new files replace them), disable `hyde-config` / `hyde-ipc`, write `~/.zshrc`, set `gsettings` in the normal dconf profile.
2. Log out, log back in from SDDM ("Hyprland (uwsm-managed)").
3. Checklist: bar, wallpaper, notifications, every keybind, lock, idle, theme picker, custom colours, GTK/Qt app colours, clipboard, screenshots, file picker, monitor mirroring.
4. If broken: restore from `hyde-rollback.tar.zst` and log in again.

## 4. Clean up (after a few days)

- Do **not** run HyDE's `Scripts/uninstall.sh`: it moves every config in `restore_cfg.lst` away, including my kitty, waybar, rofi and zsh files.
- Delete `~/.config/cfg_backups` (159 MB of old HyDE backups), `~/.local/share/hyde`, `~/.local/lib/hyde`, `~/.local/share/hypr`, `~/.config/hyde`, `~/.cache/hyde`, `~/.local/state/hyde`, `~/.local/share/waybar`, `~/HyDE`, `~/.config/dconf/profile/hyde_hyprland`.
- `~/.local/bin`: delete `hydectl`, `hyde-shell`, `hyde-ipc`, `logoutlaunch`, `volumecontrol`, HyDE's `xdg-terminal-exec` (check each first).
- Unused themes/icons in `~/.local/share/themes` and `icons`.
- Packages HyDE pulled in that nothing uses any more (compare `packages.txt` with HyDE's `pkg_core.lst`), e.g. `dunst`, `swaync`, `polkit-gnome`, `kvantum` if no Qt theming.
- System changes HyDE made (optional to undo): `/etc/pacman.conf` (Color, ILoveCandy, VerbosePkgLists, multilib, **chaotic-aur repo**; backup at `pacman.conf.hyde.bkp`), `/etc/default/grub` (Retroboot GRUB theme, remember last entry; backup at `grub.hyde.bkp`). Keep SDDM.
- Update `sync.sh` to the new paths; the same files then move to the P14s.
