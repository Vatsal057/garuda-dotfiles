# garuda-dotfiles

A complete, reproducible **Garuda Linux / Arch + KDE Plasma 6** desktop — a
macOS‑inspired *"Sleek / Mokka"* rice with dynamic Material‑You theming, custom
plasmoids, KWin tiling and window scripts, and a Fish + Starship shell. Clone it,
run one command, and a fresh machine looks and behaves like the original.

> **New here?** Jump to [Quick start](#quick-start). Everything is idempotent and
> backs up your existing files before touching anything.

---

## Features

- **Shell & terminal** — Fish (Catppuccin Mocha) with Starship prompt, a curated
  set of `.bashrc` aliases, and `bat`, `micro`, `fastfetch`, `mpv`, and `tmuxai`
  configured out of the box.
- **KDE Plasma desktop** — panels, widgets, window rules, global shortcuts, KWin
  behaviour, lock screen, and power profiles, plus Dolphin, Kate, Konsole,
  Okular, and Spectacle settings.
- **Theming** — Kvantum + GTK 3/4 themes, a large set of colour schemes,
  MacVentura Aurorae window decorations, `kde-material-you-colors` for dynamic
  accent colours, `panel-colorizer` presets, and bundled fonts.
- **Custom widgets & scripts** — 20 plasmoids (control station, macOS/Nothing‑style
  menus and clocks, weather, media, and more) and 8 KWin scripts including
  `krohnkite` tiling.
- **Automation** — a user `systemd` service that auto‑extracts archives dropped
  into `~/Downloads`, plus autostart entries.

## Screenshots

<!-- Add your own screenshots here so people can see what they're installing. -->
<!-- ![Desktop](docs/desktop.png) -->
<!-- ![Panel & widgets](docs/panel.png) -->

_Add screenshots to a `docs/` folder and link them here._

---

## Quick start

```bash
git clone https://github.com/Vatsal057/garuda-dotfiles.git ~/garuda-dotfiles
cd ~/garuda-dotfiles
./install.sh
```

Log out and back in (or reboot) once it finishes so Plasma applies every setting.

> Want to see what it would do first? Run `./install.sh --dry-run`.

---

## Requirements

- An **Arch‑based** distribution with `sudo` access (see [compatibility](#distribution-compatibility)).
- **KDE Plasma 6** desktop session.
- Internet access for package installation.
- `git` and `base-devel` — installed automatically if missing.

No AUR helper is required in advance: if neither `paru` nor `yay` is found, the
installer bootstraps `paru` for you.

### Distribution compatibility

| Distribution | Status |
|---|---|
| **Garuda Linux** | ✅ Primary target — captured from this |
| **Arch Linux** + KDE Plasma | ✅ Supported |
| Manjaro / EndeavourOS / CachyOS | ✅ Should work (Arch + `pacman`) |
| Non‑Arch (Debian, Fedora, openSUSE…) | ⚠️ Config files deploy, but package install is skipped — install equivalents yourself |

On non‑Arch systems the installer detects the missing `pacman`, skips packages,
and only deploys configuration. You can force this with `--configs-only`.

---

## Installation options

```bash
./install.sh                 # full: packages + configs + services
./install.sh --no-packages   # configs + services only
./install.sh --configs-only  # just drop the config files
./install.sh --packages-only # just install packages
./install.sh --dry-run       # preview every action, change nothing
```

### Safe and idempotent

- **Re‑runnable.** Package installs use `pacman -S --needed`, so anything already
  present is skipped.
- **Non‑destructive.** Before overwriting a file, the current version is copied to
  `~/.dotfiles-backup/<timestamp>/`. Nothing you already have is lost.
- **Previewable.** `--dry-run` prints exactly what would happen without changing
  your system.

---

## Repository structure

The payload mirrors its destination, so the installer is a simple, auditable copy
rather than a black box.

```
garuda-dotfiles/
├── install.sh              # idempotent installer (packages + configs + services)
├── README.md
├── .gitignore
├── home/                   # → $HOME
│   └── .bashrc
├── config/                 # → ~/.config
│   ├── fish/  micro/  bat/  mpv/  starship.toml  tmuxai/
│   ├── kdeglobals  kwinrc  plasma-org.kde.plasma.desktop-appletsrc  … (KDE rc files)
│   ├── Kvantum/  gtk-3.0/  gtk-4.0/  kde-material-you-colors/  panel-colorizer/
│   ├── Code|Cursor|Void/User/   # editor settings/keybindings/snippets only
│   └── systemd/user/       # auto-extract.service
├── local/                  # → ~/.local
│   ├── bin/auto_extract
│   └── share/              # fonts, color-schemes, aurorae, wallpapers,
│                           #   plasma/plasmoids, kwin/scripts, konsole
├── packages/
│   ├── pacman.txt          # official-repo packages
│   ├── aur.txt             # AUR packages
│   └── generate-lists.sh   # regenerate exact lists from a live machine
└── extras/
    └── scripts/            # helper scripts (win_up/down, RestartPlasma, panelEdgeActivator …)
```

### How portability works

Machine‑specific absolute paths were replaced with the token `__HOME__`. At install
time the script substitutes it with your real `$HOME`, so the same repo works for
**any username** — not just the one it was captured from. If you hand‑edit a config
and need a home path, write `__HOME__` instead of `/home/you` to keep it portable.

---

## After installing

1. **Log out and back in** (or reboot) — Plasma reads most of these files at login.
2. If the panel or theme doesn't fully refresh, run
   `extras/scripts/RestartPlasma.sh`.
3. Rebuild caches if needed: `fc-cache -f`, `bat cache --build`, `kbuildsycoca6`.
4. Confirm the archive auto‑extractor is running:
   `systemctl --user status auto-extract.service`.

---

## Customization

- **Packages** — `packages/pacman.txt` and `packages/aur.txt` are curated from the
  configs in this repo. To capture the *exact* set from your own machine, run
  `packages/generate-lists.sh` there and commit the generated `*-full.txt` files.
  Comment out anything you don't want before installing.
- **Editors** — VS Code / Cursor / Void ship only `settings.json`,
  `keybindings.json`, and snippets — never workspace state or caches. Disable ones
  you don't use in `packages/aur.txt`.
- **Icon / GTK themes** — large downloadable icon themes (WhiteSur, ColorFlow) are
  installed as packages rather than committed. Fonts and colour schemes *are*
  bundled since they're small and appearance‑critical.
- **Widgets & scripts** — plasmoids and KWin scripts live under `local/share/`. Add
  or remove folders there to change what gets installed.
- **API keys** — none are committed. `home/.bashrc` and
  `config/tmuxai/config.yaml` / `config.example.yaml` use a `YOUR_API_KEY_HERE`
  placeholder — fill it in locally and keep real keys out of commits (the
  `.gitignore` guards common secret patterns).

---

## Troubleshooting

- **Push blocked by secret scanning** — this repo ships placeholders only. If you
  add a real key, keep it out of Git and rotate anything that leaked.
- **Panel looks wrong after install** — log out/in, then run
  `extras/scripts/RestartPlasma.sh`.
- **A widget is missing** — install the matching AUR package; the plasmoid folders
  live under `local/share/plasma/plasmoids/`.
- **Fonts look off** — run `fc-cache -f` and re‑select fonts in System Settings.

---

## What is intentionally excluded

Caches, logs, browser profiles (Chrome/Edge/Firefox), IDE indexes (JetBrains), the
Baloo search index, Trash, machine‑bound files (KDE Connect private key, monitor
layout), telemetry, and large binaries (source tarballs, zips). These are
regenerated automatically or reinstalled via packages — keeping the repo small and
portable (~28 MB).

## Credits

This setup builds on excellent community work, including:

- [`kde-material-you-colors`](https://github.com/luisbocanegra/kde-material-you-colors)
- [`panel-colorizer`](https://github.com/luisbocanegra/plasma-panel-colorizer)
- [`krohnkite`](https://github.com/anametologin/krohnkite) tiling KWin script
- [`konsave`](https://github.com/Prayag2/konsave) for Plasma profile portability
- The many plasmoid and KWin‑script authors whose work is bundled under `local/share/`.

All third‑party components remain under their respective licenses.

## License

Configuration original to this project is shared under the [MIT License](LICENSE).
Bundled third‑party themes, plasmoids, and scripts retain their original licenses.
