# Modern Battery Pill (KDE Plasma 6 Widget)

**English** | [Tiếng Việt](README.md)

A modern pill-shaped battery widget for KDE Plasma 6 displaying power draw/charging wattage (W), battery health, cycle count, and quick Power Profile switching.

## Screenshots

![Modern Battery Pill Screenshot](screenshot/battery-pill.png)

| Hover | Popup |
| :---: | :---: |
| ![Modern Battery Pill Hover](screenshot/battery-pill_hover.png) | ![Modern Battery Pill Popup](screenshot/battery-pill_click.png) |

## Features

- **Modern Battery Pill Bar:**
  - Visually displays the battery level with smooth animations; supports placing the percentage label **inside**, **before**, or **after** the battery bar.
  - Flexible customization: toggle the `%` symbol and battery terminal nub, auto-fit width to content or use a fixed size, and adjust height, corner radius, and border thickness.
  - **Vertical Panel Support:** automatically switches to a compact vertical battery pill (fill grows bottom-to-top, supporting `%` inside / above / below) and auto-fits text to the panel width.
- **Customizable Charging & AC Plugged Icons:**
  - Separate icons for **charging** and **AC plugged (not charging)** states (defaults to the bundled SVG icon [`icons/plug-horizontal.svg`](icons/plug-horizontal.svg) preserving its original colors).
  - Supports built-in presets, KDE icon theme names, text/emoji characters, or custom image/vector files (`SVG`, `PNG`, `WebP`, `ICO`, etc.) with optional tinting to match text color.
- **Typography & Colors:**
  - Customize font family, font size, font weight (`300`–`800`), italic style, and text outline/shadow for improved contrast.
  - Configure individual colors for each state (normal, charging/AC, low battery with configurable threshold %), pill background, border, and text color.
- **Detailed Battery Info & Power Profiles:**
  - Popup displays power state (distinct **Full** vs **Not charging** labels), charging/discharging rate (`W`), estimated time to full/empty, battery health (`%`), energy capacity (`Wh`), charge cycle count, and voltage (`V`).
  - Built-in quick switching for performance modes (**Power Saver** / **Balanced** / **Performance**) directly over D-Bus (`UPower` / `power-profiles-daemon`).
- **Integrated Power Management (On AC & On Battery):**
  - Available both in the **Popup** (expandable via the compact wrench icon button next to *Power Profile*) and as a dedicated **Power Management** page in Widget Settings.
  - Two separate tabs for **On AC Power** and **On Battery**, syncing two-way with KDE PowerDevil (`~/.config/powerdevilrc`) for 3 key controls: **When laptop lid closed**, **When power button pressed**, and **Turn off screen after**.
  - **Widget-exclusive lid action — Lock & turn off screen (keep running):** sets PowerDevil's lid action to `Do nothing` and manages a lightweight `systemd --user` service (no `sudo` required, event-driven) listening to `UPower` to lock the session and power off the display (`kscreen-doctor --dpms off`) on lid close without affecting manual lock (`Super + L`). Automatically stops when disabled or cleaned up via `./uninstall.sh`.
- **Bilingual (English & Vietnamese):**
  - Automatically detects the OS language by default and falls back to English for other languages.
  - Manually switchable between English and Vietnamese in the widget settings.

## Installation / Update / Uninstall

```bash
# First-time installation
./install.sh

# Update after modifying source (automatically restarts Plasma Shell)
./update.sh

# Completely remove widget and saved configuration
./uninstall.sh

# Build a .plasmoid package
./build.sh
```

Or use `kpackagetool6` directly:

```bash
kpackagetool6 --type Plasma/Applet --install .
kpackagetool6 --type Plasma/Applet --upgrade .
kpackagetool6 --type Plasma/Applet --remove com.duy.batterypill
```

## Credits & Licenses

- **Widget License:** Copyright (C) 2026 [duynguyenvp](https://github.com/duynguyenvp) — [GNU General Public License v3.0 or later (GPL-3.0-or-later)](LICENSE).
- **Repository:** [github.com/duynguyenvp/kde-modern-battery-pill](https://github.com/duynguyenvp/kde-modern-battery-pill)
