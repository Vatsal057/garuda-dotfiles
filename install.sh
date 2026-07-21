#!/usr/bin/env bash
#
# Dotfiles installer — recreates the Garuda / Arch KDE Plasma setup.
# Safe to run multiple times (idempotent). Existing files are backed up once.
#
#   ./install.sh                 full install
#   ./install.sh --configs-only  only deploy config files (skip packages)
#   ./install.sh --packages-only only install packages
#   ./install.sh --no-packages   deploy configs + services, skip packages
#   ./install.sh --dry-run       show what would happen, change nothing
#
set -uo pipefail

# ---------------------------------------------------------------- helpers
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.dotfiles-backup/$STAMP"
DRY=0; DO_PKGS=1; DO_CONFIGS=1; DO_SERVICES=1

c(){ printf '\033[%sm%s\033[0m' "$1" "$2"; }
info(){ printf '%s %s\n' "$(c '1;34' '::')" "$*"; }
ok(){   printf '%s %s\n' "$(c '1;32' '✓')" "$*"; }
warn(){ printf '%s %s\n' "$(c '1;33' '!')" "$*"; }
err(){  printf '%s %s\n' "$(c '1;31' '✗')" "$*" >&2; }
run(){ if [ "$DRY" = 1 ]; then printf '   [dry-run] %s\n' "$*"; else eval "$@"; fi; }

for a in "$@"; do case "$a" in
  --dry-run) DRY=1 ;;
  --no-packages) DO_PKGS=0 ;;
  --configs-only) DO_PKGS=0; DO_SERVICES=0 ;;
  --packages-only) DO_CONFIGS=0; DO_SERVICES=0 ;;
  -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
  *) err "unknown option: $a"; exit 1 ;;
esac; done

# ---------------------------------------------------------------- sanity
if [ "$(id -u)" = 0 ]; then err "Do not run as root. Run as your normal user."; exit 1; fi

if command -v pacman >/dev/null 2>&1; then
  ok "Arch-based distribution detected."
else
  warn "pacman not found — this repo targets Arch/Garuda. Skipping package install."
  DO_PKGS=0
fi

# ---------------------------------------------------------------- packages
aur_helper(){ for h in paru yay; do command -v "$h" >/dev/null 2>&1 && { echo "$h"; return; }; done; }

bootstrap_aur(){
  local h; h="$(aur_helper)"; [ -n "$h" ] && { echo "$h"; return; }
  info "No AUR helper found — bootstrapping paru…"
  run "sudo pacman -S --needed --noconfirm base-devel git"
  local t; t="$(mktemp -d)"
  run "git clone https://aur.archlinux.org/paru-bin.git '$t/paru-bin'"
  run "cd '$t/paru-bin' && makepkg -si --noconfirm"
  aur_helper
}

install_packages(){
  local list="$1" cmd="$2" label="$3"
  [ -f "$list" ] || { warn "$list not found, skipping."; return; }
  mapfile -t pkgs < <(grep -vE '^\s*#|^\s*$' "$list" | awk '{print $1}')
  [ "${#pkgs[@]}" -gt 0 ] || return
  info "Installing ${#pkgs[@]} $label packages (already-present are skipped)…"
  run "$cmd --needed --noconfirm ${pkgs[*]}" || warn "Some $label packages failed; continue."
}

if [ "$DO_PKGS" = 1 ]; then
  install_packages "$REPO/packages/pacman.txt" "sudo pacman -S" "official"
  helper="$(bootstrap_aur || true)"
  if [ -n "${helper:-}" ]; then
    install_packages "$REPO/packages/aur.txt" "$helper -S" "AUR"
  else
    warn "AUR helper unavailable — skipped AUR packages."
  fi
fi

# ---------------------------------------------------------------- config deploy
backup_one(){ # backup_one <dest-abs>
  local dest="$1"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local rel="${dest#$HOME/}"
    run "mkdir -p '$BACKUP/$(dirname "$rel")'"
    run "cp -a '$dest' '$BACKUP/$rel' 2>/dev/null || true"
  fi
}

# Copy a payload dir (mirrors a destination root) with __HOME__ substitution.
deploy_tree(){ # deploy_tree <src-dir> <dest-root>
  local src="$1" destroot="$2"
  [ -d "$src" ] || return 0
  local stage; stage="$(mktemp -d)"
  cp -a "$src/." "$stage/"
  # substitute template token in text files only
  grep -rlIZ '__HOME__' "$stage" 2>/dev/null | xargs -0 -r sed -i "s#__HOME__#$HOME#g"
  ( cd "$stage" && find . -mindepth 1 -maxdepth 1 -printf '%P\0' ) | while IFS= read -r -d '' item; do
    backup_one "$destroot/$item"
  done
  run "mkdir -p '$destroot'"
  if [ "$DRY" = 1 ]; then
    printf '   [dry-run] copy %s/* -> %s (with __HOME__ -> %s)\n' "$src" "$destroot" "$HOME"
  else
    cp -a "$stage/." "$destroot/"
  fi
  rm -rf "$stage"
}

if [ "$DO_CONFIGS" = 1 ]; then
  info "Backing up existing files to $BACKUP …"
  # ~/.bashrc
  if [ -f "$REPO/home/.bashrc" ]; then
    backup_one "$HOME/.bashrc"
    if [ "$DRY" = 1 ]; then printf '   [dry-run] install .bashrc\n'
    else sed "s#__HOME__#$HOME#g" "$REPO/home/.bashrc" > "$HOME/.bashrc"; fi
  fi
  deploy_tree "$REPO/config"       "$HOME/.config"
  deploy_tree "$REPO/local"        "$HOME/.local"
  ok "Configuration files deployed."

  # refresh caches that depend on deployed content
  command -v fc-cache >/dev/null 2>&1 && run "fc-cache -f '$HOME/.local/share/fonts' >/dev/null 2>&1 || true"
  command -v bat      >/dev/null 2>&1 && run "bat cache --build >/dev/null 2>&1 || true"
fi

# ---------------------------------------------------------------- services
if [ "$DO_SERVICES" = 1 ]; then
  info "Enabling user services…"
  # auto-extract service ships in config/systemd/user
  if [ -f "$HOME/.config/systemd/user/auto-extract.service" ]; then
    run "chmod +x '$HOME/.local/bin/auto_extract' 2>/dev/null || true"
    run "systemctl --user daemon-reload 2>/dev/null || true"
    run "systemctl --user enable --now auto-extract.service 2>/dev/null || true"
    ok "auto-extract.service enabled."
  fi
  # make user scripts executable
  run "chmod +x '$HOME'/.local/bin/* 2>/dev/null || true"
fi

echo
ok "Done."
[ "$DO_CONFIGS" = 1 ] && info "Log out and back in (or reboot) for Plasma/KDE settings to fully apply."
[ -d "$BACKUP" ] && info "Previous files were backed up to: $BACKUP"
