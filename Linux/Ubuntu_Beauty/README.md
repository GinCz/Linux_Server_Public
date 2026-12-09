# 🟠 Ubuntu_Beauty (`v001`) — Universal GNOME Edition

Universal 1-command beauty installer for **Ubuntu Desktop (20.04 / 22.04 / 24.04+)**, **Debian GNOME**, **Pop!_OS**, and **Zorin OS** (X11 & Wayland).

## 🎨 What It Does
1. Installs `gnome-tweaks`, `gnome-shell-extensions`, `gnome-shell-extension-manager`, `sassc`, `oxygen-sounds`, and `libcanberra-gtk3-module`.
2. Installs **Orchis-Dark** (GTK3, `libadwaita` GTK4 override via `-l`, and GNOME Shell theme with `--tweaks macos` + automatic fallback).
3. Installs **WhiteSur-dark** 3D gradient icon theme and rebuilds icon cache.
4. Installs **WhiteSur-cursors** and sets `/usr/share/icons/default/index.theme`.
5. Enables `user-theme`, sets `prefer-dark`, `rgba`/`slight` font smoothing, and activates the **oxygen** crystalline sound theme.

## 🚀 1-Click Usage

Install:
```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Ubuntu_Beauty/Ubuntu_Beauty.sh | sudo bash
```

Reset to original defaults (`Yaru-dark` / `ZorinBlue-Dark` / `Adwaita`):
```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Ubuntu_Beauty/Ubuntu_Beauty.sh | sudo bash -s -- --reset
```
