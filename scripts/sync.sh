#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

echo "== my-omarchy sync =="

# 1) Update package manifests
echo "==> Updating package manifests..."
pacman -Qqe > manifests/pkglist.txt
pacman -Qqm > manifests/aurlist.txt
pacman -Qq  > manifests/all-installed.txt

# 2) Capture configs into repo (curated list)
echo "==> Capturing configs into dotfiles/..."
DEST="$REPO_DIR/dotfiles/home/.config"
mkdir -p "$DEST"

rsync -a --delete --mkpath --exclude "shaders/" "$HOME/.config/hypr/"      "$DEST/hypr/"
rsync -a --delete --mkpath "$HOME/.config/alacritty/" "$DEST/alacritty/"
rsync -a --delete --mkpath "$HOME/.config/ghostty/"   "$DEST/ghostty/"
rsync -a --delete --mkpath "$HOME/.config/kitty/"     "$DEST/kitty/"

rsync -a --delete --mkpath --exclude "themes/current.theme" "$HOME/.config/btop/"       "$DEST/btop/"
rsync -a --delete --mkpath "$HOME/.config/fastfetch/"  "$DEST/fastfetch/"
rsync -a --delete --mkpath "$HOME/.config/imv/"        "$DEST/imv/"
rsync -a --delete --mkpath "$HOME/.config/lazygit/"    "$DEST/lazygit/"
rsync -a --delete --mkpath "$HOME/.config/mise/"       "$DEST/mise/"
rsync -a --delete --mkpath --exclude "menus/omarchy_themes.lua" "$HOME/.config/elephant/"   "$DEST/elephant/"
rsync -a --delete --mkpath "$HOME/.config/fontconfig/" "$DEST/fontconfig/"

rsync -a --delete --mkpath "$HOME/.config/autostart/" "$DEST/autostart/"
rsync -a "$HOME/.config/mimeapps.list" "$DEST/mimeapps.list" 2>/dev/null || true

rsync -a --delete --mkpath "$HOME/.config/environment.d/" "$DEST/environment.d/" 2>/dev/null || true
rsync -a --delete --mkpath "$HOME/.config/fcitx5/"        "$DEST/fcitx5/"        2>/dev/null || true

mkdir -p "$DEST/aether"
rsync -a "$HOME/.config/aether/theme.css"          "$DEST/aether/theme.css" 2>/dev/null || true
rsync -a "$HOME/.config/aether/theme.override.css" "$DEST/aether/theme.override.css" 2>/dev/null || true

rsync -a "$HOME/.config/brave-flags.conf"    "$DEST/brave-flags.conf" 2>/dev/null || true
rsync -a "$HOME/.config/chromium-flags.conf" "$DEST/chromium-flags.conf" 2>/dev/null || true

# 3) Run verify
echo "==> Running verify..."
./scripts/verify.sh

# 4) Show what changed (so you see it before committing)
echo
echo "==> Git summary:"
git status -sb
echo
git diff --stat -- . ":(exclude)dotfiles/home/.config/hypr/shaders" || true

echo
echo "Sync complete."
