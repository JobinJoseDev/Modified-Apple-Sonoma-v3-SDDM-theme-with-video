# Apple-Sonoma-v3 (SDDM Theme)

Apple-Sonoma-v3 is a custom SDDM theme with:

- Video or image background support
- Day/night + optional "rogue mode" palette
- Intro animation
- Portable avatar fallback logic (works across usernames/machines)
- Auto-discovered local videos from `videos/` folder

## Compatibility

- Display manager: **SDDM**
- Theme API: **2.0** (`metadata.desktop`)
- Desktop/session: any session exposed to SDDM (X11/Wayland)

This repo is designed to be portable across Linux machines. The theme no longer depends on a specific username.

## Requirements

- `sddm`
- `qt5-quickcontrols2`
- `qt5-graphicaleffects`
- `qt5-multimedia`

Package names vary by distro.

## Install

1. Copy the theme folder into your system SDDM themes directory:

```bash
sudo mkdir -p /usr/share/sddm/themes
sudo cp -r Apple-Sonoma-v3 /usr/share/sddm/themes/
```

2. Set SDDM to use this theme:

```bash
sudo mkdir -p /etc/sddm.conf.d
printf "[Theme]\nCurrent=Apple-Sonoma-v3\n" | sudo tee /etc/sddm.conf.d/10-theme.conf
```

3. Restart SDDM (or reboot):

```bash
sudo systemctl restart sddm
```

## Local test mode (recommended)

Run before deploying:

```bash
sddm-greeter --test-mode --theme /absolute/path/to/Apple-Sonoma-v3
```

## Theme configuration

Edit `theme.conf`:

```ini
[General]
InputMethod=
style=System
background=images/background-fallback.svg
enableVideo=false
enableBlur=true
blurRadius=16
videoFiles=COD01.mp4,4MC130.mp4,Jpn01.mp4
showIntro=true
introDurationMs=2200
rogueMode=false
```

### Config notes

- `background`: fallback image used when video is disabled/unavailable.
- `videoFiles`: optional fallback list (comma-separated) used when `videos/` folder is empty.
- `enableVideo=false`: default safe mode for clean deploys without video assets.
- `rogueMode=true`: starts with rogue palette enabled.
- Runtime toggle: press `Ctrl+Alt+R` in the greeter.

### Video folder workflow (Git-safe)

1. Put your personal video files into `videos/` (example: `videos/myclip.mp4`).
2. Test with `sddm-greeter --test-mode --theme /absolute/path/to/Apple-Sonoma-v3`.

The theme auto-loads all `*.mp4`, `*.webm`, `*.mkv`, and `*.mov` files in `videos/`.
If `videos/` contains files, video mode auto-enables even when `enableVideo=false`.

`videos/` is ignored by Git (except `videos/.gitkeep`), so your large/private media will not be pushed to GitHub.

## Portability notes

- Avatar selection now prefers the user icon provided by `userModel`.
- If no icon is available, it tries AccountsService icon path.
- Final fallback is bundled `images/avatar-fallback.svg`.

This avoids hard dependency on a single username and prevents broken-avatar UI on fresh systems.

## Troubleshooting

- `Cannot open .../icons/<user>`:
  - Non-fatal; fallback avatar should display.
- `Resource not found` for videos:
  - Verify there is at least one supported video file in `videos/`.
  - Or provide fallback entries in `videoFiles`.
  - Or set `enableVideo=false`.
- Wayland `requestActivate` warnings:
  - Benign in test mode.
- PipeWire/Pulse/Mesa warnings in test mode:
  - Usually environment-specific and not theme logic failures.

## Repo structure

- `Main.qml`: main theme entrypoint
- `components/`: reusable UI pieces
- `images/`: icons/fallback assets
- `metadata.desktop`: SDDM theme metadata
- `theme.conf`: user-facing configuration

