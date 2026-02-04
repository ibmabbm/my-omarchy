#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOT="$REPO_DIR/dotfiles/home"
MAN="$REPO_DIR/manifests"

echo "== my-omarchy apply =="
echo "Repo: $REPO_DIR"

# 1) Install packages (official)
if command -v pacman >/dev/null 2>&1; then
  echo "==> Updating system + installing official packages..."
  sudo pacman -Syu --noconfirm
  if [[ -f "$MAN/pkglist.txt" ]]; then
    sudo pacman -S --needed --noconfirm - < "$MAN/pkglist.txt"
  fi
else
  echo "pacman not found; skipping package install."
fi

# 2) Install AUR packages (optional)
if [[ -f "$MAN/aurlist.txt" ]]; then
  if command -v yay >/dev/null 2>&1; then
    echo "==> Installing AUR packages with yay..."
    yay -S --needed --noconfirm - < "$MAN/aurlist.txt"
  else
    echo "NOTE: yay not found. AUR packages not installed."
    echo "      Install yay, then run: yay -S --needed - < manifests/aurlist.txt"
  fi
fi

# 3) Sync dotfiles into $HOME (safe mode with backups)
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.my-omarchy-backup/$STAMP"
mkdir -p "$BACKUP_DIR"

echo "==> Syncing configs from repo into ~/.config (backing up overwritten files to $BACKUP_DIR)..."

# Only syncing ~/.config from tracked dotfiles
if [[ -d "$DOT/.config" ]]; then
  mkdir -p "$HOME/.config"

  # Backup any files that would be overwritten
  # (dry-run itemize, extract changed/created file paths)
  mapfile -t CHANGED < <(rsync -ani --delete "$DOT/.config/" "$HOME/.config/" \
    | awk '/^>f|^cL|^\*deleting/ {print $NF}' || true)

  if (( ${#CHANGED[@]} )); then
    echo "==> Backing up affected paths..."
    for p in "${CHANGED[@]}"; do
      # Skip deletions (we are not deleting in the actual sync below)
      [[ "$p" == *"deleting"* ]] && continue
      src="$HOME/.config/$p"
      if [[ -e "$src" || -L "$src" ]]; then
        mkdir -p "$BACKUP_DIR/.config/$(dirname "$p")"
        cp -a "$src" "$BACKUP_DIR/.config/$p" 2>/dev/null || true
      fi
    done
  fi

  # Actual sync: NO delete (safe)
  rsync -a "$DOT/.config/" "$HOME/.config/"
else
  echo "No dotfiles/home/.config found in repo; skipping config sync."
fi

echo "==> Done."
echo "Backup (if any): $BACKUP_DIR"
