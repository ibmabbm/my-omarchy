# my-omarchy

This repo captures my Omarchy setup so I can reproduce it on a new machine.

Contents:
- dotfiles/   : configs (mostly ~/.config + shell files)
- manifests/  : package lists for reinstall
- scripts/    : bootstrap scripts (install + link configs)
- notes/      : human notes / checklists

## Restore on a fresh Omarchy install

1) Install git and rsync if needed:
   sudo pacman -S git rsync

2) Clone/copy this repo onto the new machine (USB, etc.)

3) Run verify:
   ./scripts/verify.sh

4) Apply (installs packages + syncs configs into ~/.config):
   ./scripts/apply.sh

Notes:
- apply.sh backs up any overwritten files to ~/.my-omarchy-backup/<timestamp>/
- AUR packages require yay (install it first if you want them auto-installed)
