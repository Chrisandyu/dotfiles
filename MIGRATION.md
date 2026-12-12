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
Drop `xf86-video-intel` (old laptop leftover, the new one is AMD).

```bash
cd ~/Documents/backup
grep -vx xf86-video-intel packages-repo.txt | sudo pacman -S --needed -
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
for p in .local/share/wallthemes .local/share/fonts .local/share/icons .local/bin/canvas \
         Documents Pictures Desktop Dev .ssh .gnupg Passwords.kdbx .zsh_history .mozilla; do
    rsync -a --info=progress2 --exclude node_modules --exclude target --exclude .venv "chris@OLD:$p" "$HOME/$(dirname "$p")/"
done
```

Then check nothing got corrupted, because the old laptop's RAM is suspect (it flipped bits in a downloaded ISO).
This lists any file whose content differs, it should print nothing:

```bash
rsync -ac --dry-run --itemize-changes --exclude node_modules --exclude target --exclude .venv chris@OLD:Documents/ ~/Documents/
```

Repeat for each folder.
Fix permissions after: `chmod 700 ~/.ssh ~/.gnupg && chmod 600 ~/.ssh/id_ed25519`.

Leave behind: `~/HyDE`, `hyde-rollback.tar.zst`, `~/.cache`, `~/.local/share/zed`, `~/.config/hyde`, `~/.config/hypr.bak`.
Firefox can be copied (`~/.mozilla`) or just signed into with Firefox Sync, which is cleaner.

## 5. Services

```bash
sudo systemctl enable sddm bluetooth NetworkManager power-profiles-daemon tailscaled
systemctl --user enable hyprsunset.service yazi-apps.path claude-reap.timer claude-remote.service xdg-user-dirs.service
sudo tailscale up
```

`claude-remote.service` names the session after the hostname (`%H`), so this one shows up as `arch2`.
pipewire, wireplumber and gnome-keyring are enabled by their packages.

## 6. Hardware differences

Screen is 1920x1200, so use scale 1.25 instead of 1.33.
Check the panel name with `hyprctl monitors` (probably still `eDP-1`) and edit `apply_laptop_scale` in `~/.config/hypr/hyprland.lua`.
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
