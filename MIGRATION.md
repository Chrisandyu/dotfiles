# Migration: old T14 → new ThinkPad (Arch, no HyDE)

Checklist for setting up the new laptop from this repo.
The old laptop is already HyDE-free, so this is restore, not rewrite.

Arch is installed with archinstall (hostname `arch2`, GRUB on its own 1 GiB ESP at `/boot`, zram only, NetworkManager, pipewire, power-profiles-daemon).
Windows is on its own ESP and is picked from the F12 boot menu.

## 1. Base tools

```bash
sudo pacman -Syu --needed base-devel git rsync openssh github-cli
git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin && (cd /tmp/yay-bin && makepkg -si)
```

## 2. Packages

`packages-repo.txt` is official repo packages, `packages-aur.txt` is AUR.
Both come from whichever laptop ran `./sync.sh` last.

```bash
cd ~/Documents/backup
sudo pacman -S --needed - < packages-repo.txt
yay -S --needed - < packages-aur.txt
```

Not in pacman, install by hand:
- Claude Code: `curl -fsSL https://claude.ai/install.sh | bash`
- Zed: `curl -f https://zed.dev/install.sh | sh` (lives in `~/.local/zed.app`)
- hyprconf2lua: `pipx install hyprconf2lua`
- canvas: 86 MB binary in `~/.local/bin`, copy it across with the big files

## 3. Configs and scripts

```bash
./restore.sh
ya pkg install   # yazi theme, from yazi/package.toml
ln -sfn ~/.local/share/themes/Wallbash-Gtk/gtk-4.0 ~/.config/gtk-4.0   # gtk4 apps follow the wallpaper colours too
```

It copies everything listed in `files.sh` back into `~/.config`, `~/.local/bin`, `~/.local/share` and `~/.zshrc`.
It skips the `/etc` files, install those by hand:

```bash
sudo install -Dm644 sddm/zz-autologin.conf /etc/sddm.conf.d/zz-autologin.conf
sudo install -m644 pam/hyprlock /etc/pam.d/hyprlock
sudo install -m644 security/faillock.conf /etc/security/faillock.conf
```

Autologin plus hyprlock first means the lock screen is the login screen.
`pam/hyprlock` unlocks the keyring on unlock, `faillock.conf` gives 10 tries then a 60 s wait.

## 4. Big files (not in git)

Copy these from the old laptop over the network (both on Tailscale, or same Wi-Fi):

```bash
# run on the new laptop, OLD = old laptop's hostname or IP
for p in .local/share/wallthemes .local/share/icons/Tela-circle-green .local/state/theme .local/bin/canvas .local/share/icons/hicolor \
         .oh-my-zsh .claude/CLAUDE.md .claude/settings.json .claude/hooks .claude/skills .claude/projects \
         .config/vesktop .config/keepassxc .config/obs-studio .config/qalculate .config/micro .config/mpv .config/fastfetch \
         Documents Pictures Desktop Dev .gnupg Passwords.kdbx .zsh_history; do
    rsync -a --info=progress2 --exclude node_modules --exclude target --exclude .venv "chris@OLD:$p" "$HOME/$(dirname "$p")/"
done
```

Then check nothing got corrupted, because the old laptop's RAM is suspect (it flipped bits in a downloaded ISO).
This lists any file whose content differs, it should print nothing:

```bash
rsync -ac --dry-run --itemize-changes --exclude node_modules --exclude target --exclude .venv chris@OLD:Documents/ ~/Documents/
```

Repeat for each folder.
It asks for the password once per item, so a mistyped one skips that item silently. The check catches it.
Fix permissions after: `chmod 700 ~/.gnupg`.

`.oh-my-zsh` is needed by `.zshrc`. The `.claude` items bring over Claude settings, memory and old chats (log in to Claude separately). The `.config` ones are app settings, so Discord, KeePassXC and OBS stay set up.
`.local/state/theme` holds the current theme and wallpaper. Without it `theme apply` fails, so there's no wallpaper and waybar won't start.
Fonts come from pacman (`ttf-cascadia-code-nerd`, `ttf-jetbrains-mono-nerd`, `noto-fonts-cjk`), the rest of `~/.local/share/fonts` was HyDE's.
Only Tela-circle-green of the icon themes is used.
Each laptop gets its own SSH key (`ssh-keygen -t ed25519`, then `gh auth login` with SSH, which uploads it), so `.ssh` isn't copied.

Leave behind: `~/HyDE`, `hyde-rollback.tar.zst`, `~/.cache`, `~/.local/share/zed`, `~/.config/hyde`, `~/.config/hypr.bak`.
Firefox comes back through Firefox Sync, so `~/.mozilla` isn't copied.

## 5. Services

```bash
sudo systemctl enable sddm bluetooth NetworkManager power-profiles-daemon
systemctl --user enable hyprsunset.service yazi-apps.path claude-reap.timer claude-remote.service xdg-user-dirs.service
```

Tailscale is optional, it's only needed to reach the laptop from a different network (`sudo systemctl enable --now tailscaled && sudo tailscale up`).

Remote control won't start until `~/.claude.json` has `"remoteDialogSeen": true` and `projects["/home/chris"].hasTrustDialogAccepted: true` (run `claude remote-control` once in a terminal and answer the prompts, or set them by hand).
pipewire, wireplumber and gnome-keyring are enabled by their packages.

## 6. Hardware differences

Screen is 1920x1200 (`eDP-1`), scale 1.25, already set in `hyprland.lua`.
The Samsung and LG mirror lines work as-is.

Memory is zram only, no swapfile, so no hibernate.
Remove the hibernate button from `~/.config/wlogout/layout_1.json` and `style_1.css`.

Firmware: `sudo pacman -S fwupd && fwupdmgr refresh && fwupdmgr update`.
BIOS: UMA frame buffer 4 GB.
Secure Boot stays off for Arch, turn it on before booting Windows for Valorant.

## 7. Check

Reboot, unlock at the lock screen, then run `theme apply` and compare against `wall1.png` to `wall4.png`.
Check SUPER+/ (keybinds), screenshots, volume OSD, SUPER+SHIFT+R mode picker and the clipboard menu.

## Keeping it in sync

On whichever laptop you change something, run `./sync.sh`, review `git diff`, commit, push.
On the other one, pull and run `./restore.sh`.
