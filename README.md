# Dotfiles

Personal configuration for a **Garuda Linux / Arch-based KDE Plasma** desktop —
a macOS-inspired "Sleek / Mokka" theme with dynamic Material‑You colouring,
custom plasmoids, KWin scripts, a Fish + Starship shell, and a set of quality‑of‑life
tweaks. One command rebuilds the whole environment on a fresh install.

```bash
git clone https://github.com/<your-username>/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Log out and back in once the installer finishes so Plasma picks up every setting.

---

## What this sets up

- **Shell / CLI:** Fish (Catppuccin Mocha theme), Starship prompt, `.bashrc` aliases,
  `bat`, `micro`, `fastfetch`, `mpv`, `tmuxai`.
- **KDE Plasma:** panels, widgets, window rules, global shortcuts, KWin behaviour,
  Dolphin/Kate/Konsole/Okular/Spectacle, lock screen, power settings.
- **Theming:** Kvantum, GTK 3/4, colour schemes, Aurorae window decorations
  (MacVentura), `kde-material-you-colors`, `panel-colorizer` presets, custom fonts.
- **Custom widgets (plasmoids):** KdeControlStation, kMenu/darwinmenu, Nothing‑style
  clock/date/media/photo widgets, Big Clock, Ginti, and more.
- **KWin scripts:** krohnkite (tiling), macsimize6, truely‑maximized, dynamic
  workspaces, panelEdgeActivator, and others.
- **Services / automation:** a user `systemd` service that auto‑extracts archives
  dropped into `~/Downloads`, plus autostart entries.

---

## Repository structure

The payload mirrors its destination, so the installer is a simple, auditable copy.

```
dotfiles/
├── install.sh              # idempotent installer (packages + configs + services)
├── README.md
├── .gitignore
├── home/                   # → $HOME
│   └── .bashrc
├── config/                 # → ~/.config   (KDE rc files, app configs, systemd units)
│   ├── fish/  micro/  bat/  mpv/  starship.toml  tmuxai/
│   ├── kdeglobals  kwinrc  plasma-org.kde.plasma.desktop-appletsrc  … (KDE)
│   ├── Kvantum/  gtk-3.0/  gtk-4.0/  kde-material-you-colors/  panel-colorizer/
│   ├── Code|Cursor|Void/User/   # editor settings.json / keybindings / snippets only
│   └── systemd/user/       # auto-extract.service
├── local/                  # → ~/.local
│   ├── bin/auto_extract
│   └── share/              # fonts, color-schemes, aurorae, wallpapers,
│                           #   plasma/plasmoids, kwin/scripts, konsole
├── packages/
│   ├── pacman.txt          # official-repo packages
│   ├── aur.txt             # AUR packages
│   └── generate-lists.sh   # regenerate authoritative lists from a live machine
└── extras/
    └── scripts/            # helper scripts (win_up/down, RestartPlasma, panelEdgeActivator …)
```

### Path templating

Machine‑specific absolute paths were replaced with the token `__HOME__`. The
installer substitutes it with your real `$HOME` at deploy time, so the same repo
works for any username. If you edit a config by hand and add an absolute home path,
write `__HOME__` instead of `/home/you` to keep it portable.

---

## Prerequisites

- An **Arch-based** distribution (see below) with `sudo` access.
- `git` and `base-devel` (the installer installs these if missing).
- Internet access for package installation.
- KDE Plasma 6 desktop session.

No AUR helper is required up front — if neither `paru` nor `yay` is present the
installer bootstraps `paru` automatically.

## Supported distributions

| Distro | Status |
|---|---|
| **Garuda Linux** | ✅ Primary target (what this was captured from) |
| **Arch Linux** (+ KDE Plasma) | ✅ Supported |
| Manjaro / EndeavourOS / CachyOS | ✅ Should work (Arch + `pacman`) |
| Non‑Arch (Debian, Fedora, …) | ⚠️ Config files deploy, but package install is skipped — install equivalents manually |

The installer detects `pacman`; on non‑Arch systems it skips packages and only
deploys configuration (use `--configs-only`).

---

## Installation

```bash
./install.sh                 # full: packages + configs + services
./install.sh --no-packages   # configs + services only
./install.sh --configs-only  # just drop the config files
./install.sh --packages-only # just install packages
./install.sh --dry-run       # preview every action, change nothing
```

### Idempotency & safety

- Re‑running is safe. Package installs use `pacman -S --needed`, so present
  packages are skipped.
- Before overwriting anything, the current file is copied to
  `~/.dotfiles-backup/<timestamp>/`. Nothing you already have is lost.
- `--dry-run` prints exactly what would happen without touching your system.

---

## After installing

1. **Log out and back in** (or reboot) — Plasma reads most of these files at login.
2. If the panel/theme doesn't fully refresh, run `extras/scripts/RestartPlasma.sh`.
3. Rebuild caches if needed: `fc-cache -f`, `bat cache --build`,
   `kbuildsycoca6`.
4. Enable the archive auto‑extractor (the installer does this):
   `systemctl --user status auto-extract.service`.

---

## Customization notes

- **Packages:** `packages/pacman.txt` and `packages/aur.txt` are curated from the
  configs in this repo. To capture the *exact* set from your own machine, run
  `packages/generate-lists.sh` there and commit the generated `*-full.txt` files.
- **Editors:** VS Code / Cursor / Void ship only `settings.json`, `keybindings.json`
  and snippets — never workspace state or caches. Comment out editors you don't use
  in `packages/aur.txt`.
- **Icon / GTK themes:** large downloadable icon themes (WhiteSur, ColorFlow) are
  **not** committed — they're installed as packages (`whitesur-icon-theme`,
  `whitesur-gtk-theme`). Fonts and colour schemes *are* included since they're small
  and appearance‑critical.
- **Plasmoids & KWin scripts** live under `local/share/`. Add or remove folders there
  to change which widgets/scripts get installed.
- **Secrets:** API keys were removed. `.bashrc` and `config/tmuxai/config.yaml`
  contain `YOUR_API_KEY_HERE` placeholders — fill them in locally (they're
  git‑ignored patterns; keep real keys out of commits).

---

## What was intentionally left out

Caches, logs, browser profiles (Chrome/Edge/Firefox), IDE indexes (JetBrains),
the Baloo search index, `~/.local/share/Trash`, machine‑bound files (KDE Connect
private key, monitor layout), telemetry, and large binaries (Python tarballs, zips).
These are regenerated automatically or reinstalled via packages.

## License

Personal configuration files, shared as‑is. Use freely.
