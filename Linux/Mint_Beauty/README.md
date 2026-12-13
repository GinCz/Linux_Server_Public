# 🟢 Mint_Beauty (`v001`) — Linux Mint 19+ & Legacy Edition

1-command beauty installer engineered specifically for **Linux Mint 19 (Tara/Tessa/Tina/Tricia, Ubuntu 18.04 base)** as well as **Linux Mint 20 / 21 / 22** across **Cinnamon**, **MATE**, and **XFCE**.

## 🎨 What It Does
1. Automatically detects the active Desktop Environment (**Cinnamon**, **MATE**, or **XFCE**) and resolves `DBUS_SESSION_BUS_ADDRESS` even over `sudo` or SSH (`/proc/<pid>/environ` fallback).
2. Installs `gtk2-engines-murrine`, `oxygen-sounds`, `libcanberra-gtk-module`, `libcanberra-gtk3-module`, and `sassc` (without pulling GNOME Shell packages).
3. Installs **Orchis-Dark** with automatic fallback to pre-built CSS when Mint 19's older `sassc 3.4.8` cannot compile `--tweaks macos`.
4. Installs **WhiteSur-dark** 3D gradient icons and **WhiteSur-cursors** (including `/usr/share/icons/default/index.theme` for X11).
5. Configures `rgba`/`slight` font smoothing (supporting both Mint 19/20 `xsettings` and Mint 21+ schemas) and enables **oxygen** system & Cinnamon event sounds.

## 🚀 1-Click Usage

Install:
```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Mint_Beauty/Mint_Beauty.sh | sudo bash
```

Reset to original Linux Mint defaults (`Mint-Y` / `Mint-Y-Dark` & `DMZ-White`):
```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Mint_Beauty/Mint_Beauty.sh | sudo bash -s -- --reset
```
