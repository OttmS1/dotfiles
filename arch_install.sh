#!/usr/bin/env bash
# Install everything listed in pkgs/ on Arch:
#   pkgs/pacman_pkgs  official repo packages (pacman)
#   pkgs/yay_pkgs     AUR packages (yay, installed first if missing)
#   pkgs/github_pkgs  git repo URLs, cloned into $CLONE_DIR and built with make
# One entry per line; blank lines and # comments are skipped.

set -euo pipefail

DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
PKGS="$DIR/pkgs"
CLONE_DIR="${CLONE_DIR:-$HOME/gitclones}"

[[ $EUID -ne 0 ]] || { echo "Run as your user, not root (makepkg refuses root)." >&2; exit 1; }

# Print a list file's entries, without comments and blank lines.
read_list() {
    [[ -f "$1" ]] || return 0
    sed 's/#.*//; s/[[:space:]]*$//; /^$/d' "$1"
}

mapfile -t pacman_pkgs < <(read_list "$PKGS/pacman_pkgs")
mapfile -t yay_pkgs    < <(read_list "$PKGS/yay_pkgs")
mapfile -t github_pkgs < <(read_list "$PKGS/github_pkgs")

# git and base-devel are needed to build yay and the github packages.
echo "==> pacman"
sudo pacman -S --needed git base-devel "${pacman_pkgs[@]}"

if ! command -v yay >/dev/null; then
    echo "==> installing yay"
    tmp="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay.git "$tmp/yay"
    (cd "$tmp/yay" && makepkg -si)
    rm -rf "$tmp"
fi

if (( ${#yay_pkgs[@]} )); then
    echo "==> yay"
    yay -S --needed "${yay_pkgs[@]}"
fi

mkdir -p "$CLONE_DIR"
for url in "${github_pkgs[@]}"; do
    name="$(basename "$url" .git)"
    dest="$CLONE_DIR/$name"
    echo "==> $name"
    if [[ -d "$dest/.git" ]]; then
        git -C "$dest" pull --recurse-submodules
        git -C "$dest" submodule update --init --recursive
    else
        git clone --recurse-submodules "$url" "$dest"
    fi
    (cd "$dest" && make)
done

echo "Done."
