#!/usr/bin/env bash
# reverse of sync.sh: copy the configs in this repo back into place
# the /etc files are skipped, install those by hand with sudo (see MIGRATION.md)
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
cd "$repo"
source "$repo/files.sh"

for ((i = 0; i < ${#files[@]}; i += 2)); do
    dest="${files[i]}"
    src="${files[i + 1]}"
    [[ $dest == /etc/* ]] && continue
    mkdir -p "$(dirname "$dest")"
    rsync -a "$src" "$dest"
done
