# 🔵 Zorin_Beauty (`v002`) — Zorin OS Edition (Lite XFCE & Core GNOME)

1-command lightweight optimizer, Brave Browser installer, and Windows-style 3D beauty suite tailored for **Zorin OS 16 / 17 / 18+** (both **Zorin OS Lite XFCE** and **Zorin OS Core GNOME**).

## 🎨 What It Does
1. **System Optimization:** Enables `zram-tools` (`zstd` 50% RAM), sets `vm.swappiness=10`, disables unnecessary bloat services (`apport`, `whoopsie`, `cups-browsed`), and cleans APT cache.
2. **Brave Browser:** Verifies `brave-browser` is installed (installs from the official Brave repository if missing).
3. **Windows-Style Look & Feel:**
   - Installs **Orchis-Dark** (3D cards & shadows, Windows-style right-side window controls `O|HMC`, without macOS tweaks).
   - Installs **Papirus-Dark** icons, **DMZ-White** cursors, `rgba`/`slight` font smoothing, and **oxygen** crystalline system sounds.
   - **Zorin Lite (XFCE):** Configures a single Windows-style bottom taskbar (`p=10`) with **Whisker Start Menu** pinned bottom-left, pinned Brave/Files/Terminal launchers, and creates a `Log Out.desktop` shortcut on the Desktop for instant low-RAM session exit.

## 🚀 1-Click Usage (Run as Administrator / `sudo`)

```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Zorin_Beauty/Zorin_Beauty.sh | sudo bash
```

Reset to original Zorin OS defaults (`ZorinBlue-Dark`):
```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Zorin_Beauty/Zorin_Beauty.sh | sudo bash -s -- --reset
```
