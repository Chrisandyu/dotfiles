#!/usr/bin/env bash
# copy my configs into this repo, then commit by hand
# not in here (too big for git, copy by hand): ~/.local/share/wallthemes (wallpapers), ~/.local/share/icons
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
cd "$repo"

source "$repo/files.sh"

for ((i = 0; i < ${#files[@]}; i += 2)); do
    src="${files[i]}"
    dest="${files[i + 1]}"
    mkdir -p "$(dirname "$dest")"
    rsync -a --delete "$src" "$dest"
done

# explicit installs only, so the new laptop can reinstall from them
pacman -Qqen > packages-repo.txt
pacman -Qqem | grep -v -- '-debug$' > packages-aur.txt
