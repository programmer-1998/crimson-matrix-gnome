<div align="center">

# 🩸 Crimson Matrix GNOME

**A cyber-red hacker desktop rice for GNOME Shell 46 (Ubuntu 24.04 & Zorin OS 18)**  
Live 25 FPS Ruby-Red Lua/Cairo Matrix code rain • Conky HUD telemetry • Frosted-glass GTK3/4 translucency • Crimson-patched *Blur my Shell* • **9,000+ scalable `Glass-Squircle-Red` SVG icons** with automatic fallback wrapping for *every* app on your system.

<p>
  <a href="https://github.com/programmer-1998/crimson-matrix-gnome/stargazers"><img src="https://img.shields.io/github/stars/programmer-1998/crimson-matrix-gnome?style=for-the-badge&color=e01b24&labelColor=0d0d10" alt="GitHub Stars"></a>
  <a href="https://github.com/programmer-1998/crimson-matrix-gnome/network/members"><img src="https://img.shields.io/github/forks/programmer-1998/crimson-matrix-gnome?style=for-the-badge&color=c01c28&labelColor=0d0d10" alt="GitHub Forks"></a>
  <img src="https://img.shields.io/badge/GNOME-46-e01b24?style=for-the-badge&logo=gnome&logoColor=white&labelColor=0d0d10" alt="GNOME 46">
  <img src="https://img.shields.io/badge/Icons-9%2C100%2B%20SVGs-ff3b45?style=for-the-badge&labelColor=0d0d10" alt="9,100+ SVG Icons">
  <img src="https://img.shields.io/badge/Conky-Lua%20%2B%20Cairo%2025FPS-b8111b?style=for-the-badge&labelColor=0d0d10" alt="Conky Lua Cairo">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT%20%2F%20GPL--3.0-8a0810?style=for-the-badge&labelColor=0d0d10" alt="License"></a>
</p>

<p>
  <a href="#-features">Features</a> •
  <a href="#-gallery">Gallery</a> •
  <a href="#-requirements--supported-os">Requirements</a> •
  <a href="#-quick-install">Quick Install</a> •
  <a href="#-universal-icon-auto-wrapper">Icon Auto-Wrapper</a> •
  <a href="#-ai-agent-setup">AI Agent Setup</a> •
  <a href="#-customization">Customization</a> •
  <a href="#-troubleshooting">Troubleshooting</a>
</p>

<br>

<img src="assets/desktop-preview.gif" alt="Crimson Matrix GNOME desktop preview with animated Ruby-Red Matrix rain, Conky HUD, frosted crimson Quick Settings, and Glass-Squircle-Red dock icons" width="100%">

<sub>*Animated preview rendered directly from the bundled wallpaper, Lua/Cairo Matrix stream coordinates, Conky fonts, and scalable `Glass-Squircle-Red` SVG icons.*</sub>

</div>

---

## ✨ Features

| Component | What You Get |
| :--- | :--- |
| **Live Matrix Code Rain** | Custom **25 FPS Lua/Cairo Conky animation** (`hacker_stream.lua`) rendering staggered vertical columns of developer tokens (`0`, `1`, `</>`, `0x`, `{}`, `git`, `sudo`, `const`, `async`, `fn()`) with glowing crimson heads, ruby fade trails, and a smart **exclusion zone** so text never collides with your wallpaper focal graphics. |
| **Conky System HUD** | 6 unified desktop widgets (`clock_date`, `weekday`, `cpu4cores`, `disk`, `mem`, `procs`) styled with **Orore**, **Sportrop**, and **Laconic** fonts over a clean `own_window_type = 'desktop'` stack that launches cleanly underneath the Matrix layer. |
| **9,100+ Scalable SVG Icons** | Brand-new **`Glass-Squircle-Red`** vector icon pack with **50+ hand-crafted bespoke redesigns** (Files, Terminal, Settings, Clocks, Calendar, Planify, Contacts, Backup, Archive, Mail, Scanner, Android Studio, Antigravity, OpenCode, Gemini, Grok, Adobe `Ps`/`Pr`/`Ae`/`Acrobat`, Office `W`/`X`/`P`, VPN clients & more), **1,323+ stripped & luminance-mapped** Linux app SVGs (`Tela-circle` origin + 4,366 freedesktop/Flatpak/Snap symlinks), and **3,379+ developer & brand marks** (`Simple Icons` CC0) — all inside a uniform obsidian smoked-glass squircle frame (**~23 MB**, razor-sharp at 1080p–4K). |
| **Universal Icon Auto-Wrapper** | Never see a mismatched icon again. `scripts/wrap-missing-icons.py` scans every `.desktop` file on your machine (`apt`, Flatpak, Snap, AppImage), wraps any missing app's real icon into the exact dark glass squircle + crimson luminance ramp, and falls back to a sleek **monogram badge** or **blank glass squircle** if an app ships no icon at all. Includes an optional **systemd user watcher** to auto-style newly installed apps. |
| **Frosted-Glass GTK3 & GTK4** | Ultra-translucent glass styling (`10%` window/view, `8%` sidebar, `15%` headerbar) for Nautilus, Settings, Terminal, and Libadwaita apps paired with `Blur my Shell`. |
| **macOS Traffic-Light Controls** | Theme-independent red (`#ff5f57`), yellow (`#febc2e`), and green (`#28c840`) circle buttons (`close`, `minimize`, `maximize`) loaded at GTK `USER` priority (800) with hover glyphs, pressed & backdrop states — works across **GTK3, GTK4/Libadwaita, X11, Qt and Flatpak apps regardless of theme** ([exceptions](#macos-traffic-light-window-controls-theme-independent)). |
| **Survives Updates** | `crimson-guard` restores reset settings and re-reddens Blur my Shell at login; an apt hook re-applies the Zorin and lock-screen edits after every package update. |
| **Crimson *Blur my Shell* Patch** | Version-agnostic `patch-bms-css.py` replaces GNOME's default `#3584e4` blue Quick Settings toggles and strips incompatible `-st-accent-*` declarations on GNOME 46, keeping Quick Settings, notifications, and app menus consistently crimson (`#e01b24`). |
| **Clean Unblurred Lockscreen & GDM** | `crimson-lock@sina` removes GNOME's own lock-screen blur, so the wallpaper stays crisp without patching other extensions. The login screen wallpaper is set through `com.ubuntu.login-screen`, the key Ubuntu-based GDM really reads. |
| **Blur Behind Every GTK 4 Window** | File pickers and other portal dialogs are blurred out of the box, and `crimson-lock@sina` adds each GTK 4 app to Blur my Shell the first time you focus it. |
| **Crimson Lock Screen** | `crimson-lock@sina` brings the desktop look to the lock screen, where Conky cannot draw: **Matrix rain** in the same side corridors and a **CPU / RAM / disk / uptime** strip, built from St/Clutter actors inside the unlock dialog. The stock clock is restyled in **Orore** with a crimson glow and a glass password field. |
| **One-Command Install & Rollback** | `install.sh` keeps your own themes, configs and settings in `~/.local/state/crimson-matrix` before replacing anything, and `uninstall.sh` puts exactly those back, including the login screen and system files. `--dry-run` preview and `apt` / `dnf` / `pacman` detection. |

---

## 🖼️ Gallery

### Glass-Squircle-Red Icon Pack (`9,100+` Scalable SVGs)
<p align="center">
  <img src="assets/icons-showcase.png" alt="Glass-Squircle-Red scalable SVG icon showcase featuring Files, Terminal, Settings, VS Code, Cursor, Zed, Firefox, Chrome, Brave, Discord, Telegram, Spotify, Steam, VLC, Blender, GIMP, Inkscape, OBS, Wireshark, Obsidian, Postman, Figma, Bitwarden, PyCharm, Tailscale, and Ollama" width="100%">
</p>

### macOS Traffic-Light Window Controls (Theme-Independent)
<p align="center">
  <img src="assets/macos-controls-preview.png" alt="macOS traffic-light window controls showing normal, hover, pressed, and backdrop states" width="460">
</p>

Works across **GTK3**, **GTK4 / Libadwaita**, **Mutter X11**, and **Flatpak** apps — even if you switch to a completely different GTK theme:
```bash
# Install standalone (keeps button position on the right)
./scripts/install-macos-controls.sh

# Or also move buttons to the macOS left side
./scripts/install-macos-controls.sh --left
```

| App type | Buttons |
| --- | --- |
| GTK3, GTK4/Libadwaita (native & Flatpak), X11 apps, Qt/KDE apps | Automatic. Qt runs through XWayland so GNOME draws its title bar. |
| Chrome, Brave | Turn on **Settings → Appearance → Use GTK**. |
| VS Code | Set `"window.titleBarStyle": "native"`. |
| Apps that paint their own title bar (Discord, Spotify…) | Not possible from outside the app. |

### Clean Unblurred Lockscreen (`Super + L`)
<p align="center">
  <img src="assets/lockscreen-preview.png" alt="Cyber-red GNOME lockscreen with unblurred wallpaper, Orore clock, Matrix rain and telemetry widgets" width="90%">
</p>

---

## 📋 Requirements & Supported OS

**In short:** this is a makeover for the **GNOME desktop on Linux**. It does not work on Windows or macOS. It changes how your desktop looks; your documents and apps are not touched.

### Will it work on my computer?

Open the **Terminal** app, paste this line and press Enter:

```bash
gnome-shell --version
```

- `GNOME Shell 46.x`: this is the tested version, go ahead.
- Another number: most of it may work, but nobody has tested it, and the lock-screen extension will not load.
- `command not found`: you are not using GNOME (for example KDE, XFCE or Cinnamon), so this project is not for you.

### Operating systems
| System | Status | Notes |
| :--- | :--- | :--- |
| **Zorin OS 18** | ✅ **Tested** | The system this was built on. Also styles the Zorin dock |
| **Ubuntu 24.04 LTS** | ☑️ **Should work, untested** | Same GNOME 46 as Zorin OS 18 |
| **Debian, Pop!_OS or Linux Mint with GNOME** | ⚠️ **Untested** | Add `--skip-gdm` if your login screen is not GDM |
| **Fedora, Arch Linux** | ⚠️ **Experimental** | The installer knows `dnf` and `pacman`, but these ship newer GNOME versions |
| **KDE, XFCE, Cinnamon, Windows, macOS** | ❌ **Not supported** | |

### Hardware
There is no official minimum, because it was only measured on one PC. If GNOME already runs smoothly for you, this should too.

| | What you need | Measured on the test PC (Intel i5-14400, built-in Intel graphics) |
| :--- | :--- | :--- |
| **Processor** | Any 64-bit Intel/AMD chip that runs GNOME comfortably | Matrix rain: about 4% of one core, all the time |
| **Memory** | What your system asks for ([Ubuntu: 6 GB](https://ubuntu.com/download/desktop), [Zorin OS: 2 GB](https://help.zorin.com/docs/getting-started/system-requirements/)) | All 7 Conky windows together: about 40 MB |
| **Graphics** | No separate graphics card needed | The blur effects use some GPU power, so very old graphics may feel slower |
| **Free disk space** | About 300 MB | Download, installed files and system packages |
| **Screen** | **1920×1080 at 100% scaling** | On smaller screens the bottom widgets fall off the edge. Other sizes need [manual changes](#-customization) |

ARM computers, several monitors and scaling above 100% are untested. On a laptop the animation uses a little battery; see [Troubleshooting](#-troubleshooting) to slow it down or turn it off.

### What gets installed
You only install the two GNOME extensions below yourself. `install.sh` adds the rest:

| Tool | Why it is needed |
| :--- | :--- |
| `conky-all` (`conky` on Fedora/Arch) | Draws the Matrix rain, clock and system widgets |
| JetBrains Mono, Inter | Fonts for the terminal and the interface |
| `dconf-cli` | Saves and applies GNOME settings |
| `python3-pil`, `python3-numpy`, `librsvg2-bin`, `gtk-update-icon-cache` | Make red icons for apps that have none |
| `lm-sensors` | Reads the CPU temperature |
| `x11-utils` | Lets the widgets wait until the desktop is ready |
| `gnome-shell-extensions` | Provides the User Themes extension |

---

## 🚀 Quick Install

You need an internet connection and your computer's password. It takes a few minutes. Before changing anything, the installer saves your current look, so you can [go back](#-troubleshooting) later.

**Step 1. Install Git and Extension Manager** (Ubuntu / Zorin OS / Debian). In the Terminal:
```bash
sudo apt install -y git gnome-shell-extension-manager
```
It asks for your password. Nothing appears while you type it; that is normal. Press Enter when done.

**Step 2. Add the two extensions.** Open the app called **Extension Manager**, go to **Browse**, then search for and install:
- [User Themes](https://extensions.gnome.org/extension/19/user-theme/)
- [Blur my Shell](https://extensions.gnome.org/extension/3193/blur-my-shell/)

If one is already under **Installed**, just make sure it is switched on.

**Step 3. Download and install.** Run these lines one at a time:
```bash
git clone https://github.com/programmer-1998/crimson-matrix-gnome.git
```
```bash
cd crimson-matrix-gnome
```
```bash
./install.sh
```
Do **not** put `sudo` in front of `./install.sh`. It asks for the password itself when it needs it. To see what it would do without changing anything, run `./install.sh --dry-run` first.

**Step 4. Restart the computer.** A restart is needed to see the new login screen; for everything else, logging out and back in is enough.

**What you should see:** about 20 seconds after login, red code falling on both sides of the wallpaper, a clock and system widgets, red icons, and red/yellow/green window buttons. If something is missing, see [Troubleshooting](#-troubleshooting).

Keep the `crimson-matrix-gnome` folder: you need it to uninstall.

### Installer Flags
| Flag | Description |
| :--- | :--- |
| `--dry-run` | Preview every action without modifying your system |
| `--skip-packages` | Skip installing system packages (`apt` / `dnf` / `pacman`) |
| `--skip-gdm` | Skip `sudo` GDM login wallpaper, system-wide font copy, and the apt hook that keeps the Zorin edits |
| `--blank-fallback` | Use a clean **blank smoked-glass squircle** instead of crimson monograms for apps with no icon file |
| `--watch-icons` | Enable a `systemd --user` watcher so newly installed apps automatically receive `Glass-Squircle-Red` icons |
| `-h`, `--help` | Show CLI usage help |

**Recommended full experience with automatic icon watcher:**
```bash
./install.sh --watch-icons
```

---

## 🧩 Universal Icon Auto-Wrapper

Have niche apps, local AppImages, custom scripts, or extra Flatpak/Snap packages installed? **`scripts/wrap-missing-icons.py`** ensures **zero mismatched or missing icons**:

1. Scans all visible `.desktop` files in:
   - `/usr/share/applications` & `/usr/local/share/applications`
   - `~/.local/share/applications`
   - Flatpak (system & user exports) & Snap desktop directories
2. For any app whose `Icon=` isn't already among the **9,068** SVGs in `Glass-Squircle-Red`:
   - Finds its real icon (`hicolor`, `Papirus`, `Adwaita`, `pixmaps`, or absolute path).
   - Tight-crops, maps luminance + saturation onto the 6-stop **obsidian-to-neon-crimson ramp**, and embeds it inside the exact `Glass-Squircle-Red` vector glass squircle frame.
3. If an app has **no icon file at all**:
   - `--fallback monogram` *(default)* generates a crisp crimson 1–2 letter monogram inside the glass squircle.
   - `--fallback blank` uses the empty obsidian smoked-glass squircle (`icons/templates/glass-squircle-empty.svg`).

```bash
# Preview missing apps on your machine
python3 scripts/wrap-missing-icons.py --dry-run

# Wrap missing apps using their real icons (monogram fallback if none exists)
python3 scripts/wrap-missing-icons.py --rewrite-desktop

# Wrap missing apps (empty glass squircle fallback if none exists)
python3 scripts/wrap-missing-icons.py --fallback blank --rewrite-desktop

# Auto-run whenever you install a new app (systemd user path unit)
python3 scripts/wrap-missing-icons.py --install-watcher
```

---

## 🛠️ Manual Installation

Prefer doing everything step by step?

<details>
<summary><b>Click to expand manual setup steps</b></summary>

1. **Install dependencies (Ubuntu / Debian / Zorin):**
   ```bash
   sudo apt update
   sudo apt install -y conky-all fonts-jetbrains-mono fonts-inter dconf-cli \
       gnome-shell-extensions python3-pil python3-numpy librsvg2-bin lm-sensors gtk-update-icon-cache x11-utils
   ```
2. **Copy wallpaper & fonts:**
   ```bash
   cp wallpaper/wallpaper.png "$HOME/Pictures/crimson-matrix-wallpaper.png"
   mkdir -p "$HOME/.local/share/fonts/crimson-matrix"
   cp fonts/* "$HOME/.local/share/fonts/crimson-matrix/"
   fc-cache -fv "$HOME/.local/share/fonts"
   ```
3. **Copy theme, icons, and cursors:**
   ```bash
   mkdir -p "$HOME/.themes" "$HOME/.local/share/icons" "$HOME/.icons"
   cp -a themes/Colloid-Red-Dark "$HOME/.themes/"
   cp -a icons/Glass-Squircle-Red "$HOME/.local/share/icons/"
   cp -a icons/Layan-white-cursors "$HOME/.icons/"
   python3 scripts/wrap-missing-icons.py --rewrite-desktop
   gtk-update-icon-cache -f -t "$HOME/.local/share/icons/Glass-Squircle-Red"
   ```
4. **Install GTK3/GTK4 glass CSS:**
   ```bash
   mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
   sed "s|__HOME__|$HOME|g" gtk-config/gtk-3.0/gtk.css > "$HOME/.config/gtk-3.0/gtk.css"
   cp gtk-config/gtk-4.0/gtk.css "$HOME/.config/gtk-4.0/gtk.css"
   ```
5. **Install Conky HUD & Matrix rain:**
   ```bash
   mkdir -p "$HOME/.conky/widgets/lua" "$HOME/.config/conky/hacker_matrix" "$HOME/.config/autostart"
   cp conky/widgets/*.conkyrc "$HOME/.conky/widgets/"
   cp conky/widgets/lua/cores.lua "$HOME/.conky/widgets/lua/"
   cp conky/hacker_matrix/hacker_stream.lua "$HOME/.config/conky/hacker_matrix/"
   sed "s|__HOME__|$HOME|g" conky/hacker_matrix/conky.conf > "$HOME/.config/conky/hacker_matrix/conky.conf"
   cp conky/conky-startup.sh "$HOME/.conky/conky-startup.sh" && chmod +x "$HOME/.conky/conky-startup.sh"
   sed "s|__HOME__|$HOME|g" conky/autostart/conky.desktop > "$HOME/.config/autostart/conky.desktop"
   ```
6. **Apply GNOME settings & Blur my Shell patches:**
   ```bash
   gsettings set org.gnome.desktop.interface gtk-theme 'Colloid-Red-Dark'
   gsettings set org.gnome.desktop.interface icon-theme 'Glass-Squircle-Red'
   gsettings set org.gnome.desktop.interface cursor-theme 'Layan-white-cursors'
   gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
   gsettings set org.gnome.desktop.interface font-name 'Inter 10'
   gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrains Mono 10'
   gsettings set org.gnome.desktop.background picture-uri "file://$HOME/Pictures/crimson-matrix-wallpaper.png"
   gsettings set org.gnome.desktop.background picture-uri-dark "file://$HOME/Pictures/crimson-matrix-wallpaper.png"
   gsettings set org.gnome.desktop.screensaver picture-uri "file://$HOME/Pictures/crimson-matrix-wallpaper.png"
   gsettings set org.gnome.shell.extensions.user-theme name 'Colloid-Red-Dark'

   dconf load /org/gnome/shell/extensions/blur-my-shell/ < dconf/blur-my-shell.dconf
   python3 extensions-patches/blur-my-shell/patch-bms-css.py
   mkdir -p ~/.local/share/crimson-matrix
   cp scripts/crimson-guard.py extensions-patches/blur-my-shell/patch-bms-css.py ~/.local/share/crimson-matrix/
   python3 ~/.local/share/crimson-matrix/crimson-guard.py --install
   sudo ./scripts/persist-root.sh wallpaper/wallpaper.png
   ```
7. **Start Conky now:**
   ```bash
   CONKY_SKIP_DELAY=1 nohup sh "$HOME/.conky/conky-startup.sh" >/dev/null 2>&1 &
   ```
</details>

---

## 🤖 AI Agent Setup

Using **Antigravity**, **Claude Code**, **Cursor**, **Aider**, or **GitHub Copilot**? Just paste this prompt:

```text
Clone https://github.com/programmer-1998/crimson-matrix-gnome, inspect README.md
and install.sh, run `./install.sh --dry-run` first to verify my OS/GNOME version
and extensions, then apply the full setup (with `--watch-icons` so any extra apps
on my system get Glass-Squircle-Red icons automatically). Start Conky and verify
that all 7 Conky processes run, Quick Settings toggles are red, and the lockscreen
wallpaper is unblurred.
```

---

## 🎨 Customization

- **Change the Matrix rain exclusion zone or colors:** Edit `~/.config/conky/hacker_matrix/hacker_stream.lua` (`EXCLUDE_X0`, `EXCLUDE_X1`, `EXCLUDE_Y0`, `EXCLUDE_Y1`, `COL_RUBY_1..4`, `SYMBOLS`, `KEYWORDS`).
- **Adjust 1440p / 4K layouts:** Update `minimum_width`/`minimum_height` in `~/.config/conky/hacker_matrix/conky.conf`, column `x`/`y0`/`y1` in `hacker_stream.lua`, and `gap_x`/`gap_y` in `~/.conky/widgets/*.conkyrc`.
- **Tune frosted glass opacity:** Edit `@define-color window_bg_color`, `sidebar_bg_color`, and `headerbar_bg_color` inside `~/.config/gtk-4.0/gtk.css` (default: `0.10` / `0.08` / `0.15`).
- **Swap the wallpaper:** Replace `~/Pictures/crimson-matrix-wallpaper.png` and `~/.themes/Colloid-Red-Dark/gnome-shell/assets/login-background.png`, then update `gsettings` and GDM if enabled.

---

## 🩺 Troubleshooting

- **Something went back to default after an update:**  
  Log out and back in; `crimson-guard` runs at every login. If it is still wrong, check `systemctl --user status crimson-guard`. For the login screen, re-run `sudo ./scripts/persist-root.sh wallpaper/wallpaper.png` and reboot.
- **Matrix animation disappears after login:**  
  Make sure there are no duplicate Conky autostart files in `~/.config/autostart/` and that `~/.conky/conky-startup.sh` launches `hacker_matrix` first. Check active processes:
  ```bash
  ps aux | grep "[c]onky -c"
  ```
  You should see **7 processes** (`conky.conf` + 6 widgets).
- **One specific app still shows an old icon:**  
  Some `.desktop` entries hardcode `Icon=/usr/share/pixmaps/app.png` instead of a theme icon name. Run:
  ```bash
  python3 scripts/wrap-missing-icons.py --rewrite-desktop
  ```
  then log out and back in.
- **The installer says "Blur my Shell extension not found":**  
  Do step 2 of [Quick Install](#-quick-install), then run `./install.sh --skip-packages --skip-gdm`.
- **The widgets are off-screen or in the wrong place:**  
  They are placed for a 1920×1080 screen at 100% scaling. Check **Settings → Displays**, or move them as described in [Customization](#-customization).
- **The Matrix animation uses too much battery or CPU:**  
  In `~/.config/conky/hacker_matrix/conky.conf`, raise `update_interval` from `0.04` to `0.1` for a slower animation. To turn it off, rename that file to `conky.conf.off`. Then log out and back in.
- **Uninstall and get your old look back** (run it inside the `crimson-matrix-gnome` folder, then restart):
  ```bash
  ./uninstall.sh
  ```
  This brings back the files and settings you had before the first install, and only stops this project's Conky windows. If you installed with a version older than this rollback, themes it had already replaced cannot be recovered.

---

## 📂 Repository Structure

```text
crimson-matrix-gnome/
├── assets/                          # README preview screenshots (desktop, icons, lockscreen)
├── wallpaper/                       # Public cyber-red wallpaper (wallpaper.png)
├── fonts/                           # Display fonts (Orore, Sportrop, Laconic, Bebas Neue) + OFL.txt
├── themes/Colloid-Red-Dark/         # GTK3/4 & GNOME Shell red theme + login background
├── icons/
│   ├── Glass-Squircle-Red/          # 9,068 scalable SVG icons (unique SVGs + symlinks)
│   ├── Layan-white-cursors/         # Crisp white cursor theme
│   └── templates/                   # Blank smoked-glass squircle SVG template
├── gtk-config/                      # Frosted-glass gtk-3.0 & gtk-4.0 CSS overrides
├── conky/
│   ├── hacker_matrix/               # 25 FPS Lua/Cairo Ruby-Red Matrix rain
│   ├── widgets/                     # 6 Conky HUD configs (clock, weekday, cpu, disk, mem, procs)
│   │   └── lua/cores.lua            # Builds the per-thread CPU grid for any core count
│   ├── autostart/                   # Universal XDG autostart entry
│   └── conky-startup.sh             # Ordered Z-stack launcher
├── extensions/
│   └── crimson-lock@sina/           # Matrix rain + telemetry on the GNOME lock screen
├── extensions-patches/
│   ├── blur-my-shell/               # Version-agnostic CSS patcher
│   ├── shell-theme/                 # Cyber-Red lock screen CSS (already applied to the theme)
│   ├── user-theme/                  # metadata.json reference with unlock-dialog mode
│   └── zorin-mode/                  # Zorin OS fallback theme reference
├── dconf/                           # Sanitized Blur my Shell & floating dock presets
├── scripts/
│   ├── crimson-guard.py             # Restores the look at login after updates
│   ├── persist-root.sh              # Login wallpaper + apt hook (sudo)
│   ├── rollback.sh                  # Saves and restores your own files & settings
│   ├── test-rollback.sh             # Checks install + uninstall in a throwaway home
│   ├── install-macos-controls.sh    # macOS window buttons for GTK, Qt & Flatpak
│   └── wrap-missing-icons.py        # Universal Glass-Squircle-Red icon auto-wrapper & watcher
├── install.sh                       # One-command installer with backups & dry-run
├── uninstall.sh                     # Clean uninstaller & backup restorer
├── LICENSES/                        # Full GPL-3.0 text
├── CREDITS.md                       # Upstream attributions & third-party licenses
├── CONTRIBUTING.md                  # Contribution guide
└── LICENSE                          # MIT License (original assets & scripts)
```

---

## 🤝 Credits & License

Original scripts, Lua/Cairo Matrix engine, `Glass-Squircle-Red` wrapper, CSS overrides, wallpaper, and documentation are licensed under the **[MIT License](LICENSE)**.  
Third-party base themes, vector glyphs, cursors, and fonts keep their upstream licenses — see **[CREDITS.md](CREDITS.md)**.

<div align="center">

<br>

**If this rice upgraded your Linux desktop, drop a ⭐ on the repo!**  
<sub>Keywords: `gnome-rice` • `zorin-os` • `ubuntu-24-04` • `cyberpunk-desktop` • `conky-theme` • `lua-cairo` • `matrix-rain` • `glassmorphism` • `icon-theme` • `svg-icons` • `blur-my-shell` • `dark-red-theme` • `unixporn`</sub>

</div>
