#!/usr/bin/env bash
# ==============================================================================
# GIN-Zorin-Beauty v002 - Lightweight Optimizer, Brave & Windows-Style Theme
# Target: Zorin OS 16 / 17 / 18+ (Lite XFCE & Core GNOME, X11 & Wayland)
# Owner: Vladimir Bulantsev (@GinCz)
# Source: https://github.com/GinCz/Linux_Server_Public
# ==============================================================================

set -euo pipefail

VERSION="v002"
ACTION="install"
for arg in "$@"; do
    case "$arg" in
        --reset|reset) ACTION="reset" ;;
    esac
done

if [ "$(id -u)" -ne 0 ]; then
    exec sudo -E bash "$0" "$@"
fi

# Detect desktop user (works under sudo, SSH, or local terminal)
TARGET_USER="${SUDO_USER:-$(who | awk '$1!="root"{print $1; exit}')}"
if [ -z "${TARGET_USER}" ]; then
    TARGET_USER=$(ls -1 /home 2>/dev/null | head -n 1 || echo "root")
fi
TARGET_UID=$(id -u "${TARGET_USER}")
TARGET_HOME=$(eval echo "~${TARGET_USER}")

# Detect live DBUS & DISPLAY
DBUS_ADDR="unix:path=/run/user/${TARGET_UID}/bus"
DISP="${DISPLAY:-:0}"
SESSION_PID=$(pgrep -u "${TARGET_USER}" -f "xfce4-session|gnome-session" | head -n 1 || true)
if [ -n "${SESSION_PID}" ] && [ -r "/proc/${SESSION_PID}/environ" ]; then
    PROC_DBUS=$(tr '\0' '\n' < "/proc/${SESSION_PID}/environ" | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2- || true)
    PROC_DISP=$(tr '\0' '\n' < "/proc/${SESSION_PID}/environ" | grep '^DISPLAY=' | cut -d= -f2- || true)
    [ -n "${PROC_DBUS}" ] && DBUS_ADDR="${PROC_DBUS}"
    [ -n "${PROC_DISP}" ] && DISP="${PROC_DISP}"
fi

# Detect Desktop Environment (xfce vs gnome)
detect_de() {
    if pgrep -u "${TARGET_USER}" -x "xfwm4" >/dev/null 2>&1 || pgrep -u "${TARGET_USER}" -f "xfce4-session" >/dev/null 2>&1; then
        echo "xfce"
    elif pgrep -u "${TARGET_USER}" -x "gnome-shell" >/dev/null 2>&1 || pgrep -u "${TARGET_USER}" -f "gnome-session" >/dev/null 2>&1; then
        echo "gnome"
    elif command -v xfce4-panel >/dev/null 2>&1; then
        echo "xfce"
    else
        echo "gnome"
    fi
}

DE=$(detect_de)

run_gsettings() {
    sudo -u "${TARGET_USER}" DISPLAY="${DISP}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" gsettings "$@" 2>/dev/null || true
}

run_xfconf() {
    sudo -u "${TARGET_USER}" DISPLAY="${DISP}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" xfconf-query "$@" 2>/dev/null || true
}

set_x11_default_cursor() {
    local cursor_name="$1"
    mkdir -p /usr/share/icons/default
    cat > /usr/share/icons/default/index.theme <<EOF
[Icon Theme]
Inherits=${cursor_name}
EOF
}

if [ "${ACTION}" = "reset" ]; then
    echo "[*] Resetting Zorin OS (${DE}) appearance to defaults for ${TARGET_USER}..."
    if [ "${DE}" = "xfce" ]; then
        run_xfconf -c xsettings -p /Net/ThemeName -n -t string -s "ZorinBlue-Dark"
        run_xfconf -c xfwm4 -p /general/theme -n -t string -s "ZorinBlue-Dark"
        run_xfconf -c xfwm4 -p /general/button_layout -n -t string -s "O|HMC"
        run_xfconf -c xsettings -p /Net/IconThemeName -n -t string -s "ZorinBlue-Dark"
        run_xfconf -c xsettings -p /Gtk/CursorThemeName -n -t string -s "Adwaita"
        run_xfconf -c xsettings -p /Net/SoundThemeName -n -t string -s "freedesktop"
    else
        run_gsettings set org.gnome.desktop.interface gtk-theme "ZorinBlue-Dark"
        run_gsettings set org.gnome.shell.extensions.user-theme name "ZorinBlue-Dark"
        run_gsettings set org.gnome.desktop.interface icon-theme "ZorinBlue-Dark"
        run_gsettings set org.gnome.desktop.interface cursor-theme "Adwaita"
        run_gsettings set org.gnome.desktop.sound theme-name "freedesktop"
    fi
    set_x11_default_cursor "Adwaita"
    echo "[+] Zorin appearance reset complete."
    exit 0
fi

echo "============================================================"
echo "  GIN-Zorin-Beauty ${VERSION} - Lightweight + Windows-Style"
echo "  Target User: ${TARGET_USER} | Desktop: ${DE}"
echo "============================================================"

# 1. Optimize & Lighten Zorin OS (zram, sysctl, disable bloat services)
echo "[1/6] Optimizing & lightening system memory/services..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1 || true
apt-get install -y -qq git curl ca-certificates gnupg sassc libglib2.0-dev-bin \
    gtk2-engines-murrine oxygen-sounds libcanberra-gtk-module libcanberra-gtk3-module \
    papirus-icon-theme zram-tools >/dev/null 2>&1 || true

if [ -f /etc/default/zramswap ]; then
    cat > /etc/default/zramswap <<'EOF'
ALGO=zstd
PERCENT=50
PRIORITY=100
EOF
    systemctl enable zramswap >/dev/null 2>&1 || true
    systemctl restart zramswap >/dev/null 2>&1 || true
fi

cat > /etc/sysctl.d/99-zorin-light.conf <<'EOF'
vm.swappiness=10
vm.vfs_cache_pressure=50
EOF
sysctl --system >/dev/null 2>&1 || true

for svc in apport whoopsie cups-browsed; do
    if systemctl list-unit-files "${svc}.service" >/dev/null 2>&1; then
        systemctl disable --now "${svc}.service" >/dev/null 2>&1 || true
    fi
done

# 2. Ensure Brave Browser is installed
echo "[2/6] Checking / installing Brave Browser..."
if ! command -v brave-browser >/dev/null 2>&1; then
    curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg \
        https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg 2>/dev/null || true
    echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" \
        > /etc/apt/sources.list.d/brave-browser-release.list
    apt-get update -qq >/dev/null 2>&1 || true
    apt-get install -y -qq brave-browser >/dev/null 2>&1 || true
fi

# 3. Install Orchis-Dark GTK/WM Theme (Windows-style, NO --tweaks macos)
echo "[3/6] Installing Orchis-Dark 3D theme (Windows-style controls)..."
TMP_DIR=$(mktemp -d /tmp/zorin_beauty_XXXXXX)
trap 'rm -rf "${TMP_DIR}"' EXIT

git clone --depth 1 https://github.com/vinceliuice/Orchis-theme.git "${TMP_DIR}/Orchis-theme" >/dev/null 2>&1
rm -rf /usr/share/themes/Orchis*
bash "${TMP_DIR}/Orchis-theme/install.sh" -d /usr/share/themes -t default -c dark -s standard >/dev/null 2>&1 || true
if dpkg -s libgtk-4-1 >/dev/null 2>&1; then
    sudo -u "${TARGET_USER}" bash "${TMP_DIR}/Orchis-theme/install.sh" -l -t default -c dark >/dev/null 2>&1 || true
fi

# 4. Configure Icons & Cursors (Papirus-Dark + DMZ-White)
echo "[4/6] Configuring Papirus-Dark icons & DMZ-White cursors..."
if command -v gtk-update-icon-cache >/dev/null 2>&1 && [ -d "/usr/share/icons/Papirus-Dark" ]; then
    gtk-update-icon-cache -f -q /usr/share/icons/Papirus-Dark 2>/dev/null || true
fi
set_x11_default_cursor "DMZ-White"

# 5. Apply Windows-Style Layout, Theme, Sounds & Log Out Shortcut
echo "[5/6] Applying Windows-style UI, bottom-left Start menu & sound theme..."
if [ "${DE}" = "xfce" ]; then
    apt-get install -y -qq xfce4-whiskermenu-plugin >/dev/null 2>&1 || true

    XFCONF_DIR="${TARGET_HOME}/.config/xfce4/xfconf/xfce-perchannel-xml"
    LAUNCHER_DIR="${TARGET_HOME}/.config/xfce4/panel"
    mkdir -p "${XFCONF_DIR}" "${LAUNCHER_DIR}/launcher-2" "${LAUNCHER_DIR}/launcher-3" "${LAUNCHER_DIR}/launcher-4"
    [ -f "${XFCONF_DIR}/xfce4-panel.xml" ] && cp "${XFCONF_DIR}/xfce4-panel.xml" "${XFCONF_DIR}/xfce4-panel.xml.bak_zorin_beauty" || true

    [ -f /usr/share/applications/brave-browser.desktop ] && cp /usr/share/applications/brave-browser.desktop "${LAUNCHER_DIR}/launcher-2/"
    [ -f /usr/share/applications/xfce4-file-manager.desktop ] && cp /usr/share/applications/xfce4-file-manager.desktop "${LAUNCHER_DIR}/launcher-3/"
    [ -f /usr/share/applications/xfce4-terminal.desktop ] && cp /usr/share/applications/xfce4-terminal.desktop "${LAUNCHER_DIR}/launcher-4/"

    cat > "${XFCONF_DIR}/xsettings.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Orchis-Dark"/>
    <property name="IconThemeName" type="string" value="Papirus-Dark"/>
    <property name="SoundThemeName" type="string" value="oxygen"/>
    <property name="EnableEventSounds" type="bool" value="true"/>
    <property name="EnableInputFeedbackSounds" type="bool" value="true"/>
  </property>
  <property name="Xft" type="empty">
    <property name="DPI" type="int" value="-1"/>
    <property name="Antialias" type="int" value="1"/>
    <property name="Hinting" type="int" value="-1"/>
    <property name="HintStyle" type="string" value="hintslight"/>
    <property name="RGBA" type="string" value="rgb"/>
  </property>
  <property name="Gtk" type="empty">
    <property name="CursorThemeName" type="string" value="DMZ-White"/>
    <property name="CursorThemeSize" type="int" value="24"/>
  </property>
</channel>
EOF

    cat > "${XFCONF_DIR}/xfce4-panel.xml" <<'EOF'
<?xml version="1.1" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="configver" type="int" value="2"/>
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="dark-mode" type="bool" value="true"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=10;x=0;y=0"/>
      <property name="length" type="uint" value="100"/>
      <property name="position-locked" type="bool" value="true"/>
      <property name="autohide-behavior" type="uint" value="0"/>
      <property name="icon-size" type="uint" value="20"/>
      <property name="size" type="uint" value="38"/>
      <property name="plugin-ids" type="array">
        <value type="int" value="1"/>
        <value type="int" value="2"/>
        <value type="int" value="3"/>
        <value type="int" value="4"/>
        <value type="int" value="6"/>
        <value type="int" value="7"/>
        <value type="int" value="8"/>
        <value type="int" value="9"/>
        <value type="int" value="10"/>
        <value type="int" value="11"/>
      </property>
    </property>
  </property>
  <property name="plugins" type="empty">
    <property name="plugin-1" type="string" value="whiskermenu"/>
    <property name="plugin-2" type="string" value="launcher">
      <property name="items" type="array">
        <value type="string" value="brave-browser.desktop"/>
      </property>
    </property>
    <property name="plugin-3" type="string" value="launcher">
      <property name="items" type="array">
        <value type="string" value="xfce4-file-manager.desktop"/>
      </property>
    </property>
    <property name="plugin-4" type="string" value="launcher">
      <property name="items" type="array">
        <value type="string" value="xfce4-terminal.desktop"/>
      </property>
    </property>
    <property name="plugin-6" type="string" value="tasklist">
      <property name="grouping" type="uint" value="1"/>
      <property name="show-handle" type="bool" value="false"/>
      <property name="flat-buttons" type="bool" value="true"/>
    </property>
    <property name="plugin-7" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-8" type="string" value="systray">
      <property name="square-icons" type="bool" value="true"/>
    </property>
    <property name="plugin-9" type="string" value="separator">
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-10" type="string" value="clock">
      <property name="digital-layout" type="uint" value="3"/>
      <property name="digital-time-format" type="string" value="%H:%M"/>
    </property>
    <property name="plugin-11" type="string" value="showdesktop"/>
  </property>
</channel>
EOF

    mkdir -p "${TARGET_HOME}/Desktop"
    cat > "${TARGET_HOME}/Desktop/Log Out.desktop" <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Log Out
Comment=Instant session logout to save RAM
Exec=xfce4-session-logout --logout --fast
Icon=system-log-out
Terminal=false
Categories=System;
StartupNotify=false
EOF
    chmod +x "${TARGET_HOME}/Desktop/Log Out.desktop"
    chown -R "${TARGET_USER}:${TARGET_USER}" "${TARGET_HOME}/.config/xfce4" "${TARGET_HOME}/Desktop/Log Out.desktop"

    if [ -n "${SESSION_PID}" ]; then
        sudo -u "${TARGET_USER}" DISPLAY="${DISP}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" gio set "${TARGET_HOME}/Desktop/Log Out.desktop" metadata::trusted true 2>/dev/null || true
        sudo -u "${TARGET_USER}" DISPLAY="${DISP}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" xfce4-panel --quit 2>/dev/null || pkill -u "${TARGET_USER}" xfce4-panel || true
        pkill -u "${TARGET_USER}" xfconfd || true
        sleep 1
        run_xfconf -c xsettings -p /Net/ThemeName -n -t string -s "Orchis-Dark"
        run_xfconf -c xsettings -p /Net/IconThemeName -n -t string -s "Papirus-Dark"
        run_xfconf -c xsettings -p /Gtk/CursorThemeName -n -t string -s "DMZ-White"
        run_xfconf -c xsettings -p /Net/SoundThemeName -n -t string -s "oxygen"
        run_xfconf -c xfwm4 -p /general/theme -n -t string -s "Orchis-Dark"
        run_xfconf -c xfwm4 -p /general/button_layout -n -t string -s "O|HMC"
        sudo -u "${TARGET_USER}" DISPLAY="${DISP}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" nohup xfce4-panel >/dev/null 2>&1 &
    fi
else
    apt-get install -y -qq gnome-tweaks gnome-shell-extensions >/dev/null 2>&1 || true
    sudo -u "${TARGET_USER}" DISPLAY="${DISP}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" \
        gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com >/dev/null 2>&1 || true
    run_gsettings set org.gnome.desktop.interface gtk-theme "Orchis-Dark"
    run_gsettings set org.gnome.shell.extensions.user-theme name "Orchis-Dark"
    run_gsettings set org.gnome.desktop.interface icon-theme "Papirus-Dark"
    run_gsettings set org.gnome.desktop.interface cursor-theme "DMZ-White"
    run_gsettings set org.gnome.desktop.interface font-antialiasing "rgba"
    run_gsettings set org.gnome.desktop.interface font-hinting "slight"
    run_gsettings set org.gnome.desktop.wm.preferences button-layout "appmenu:minimize,maximize,close"
    run_gsettings set org.gnome.desktop.sound theme-name "oxygen"
    run_gsettings set org.gnome.desktop.sound event-sounds true
    run_gsettings set org.gnome.desktop.sound input-feedback-sounds true
fi

# 6. Clean APT cache
echo "[6/6] Cleaning APT cache..."
apt-get autoremove -y -qq >/dev/null 2>&1 || true
apt-get clean >/dev/null 2>&1 || true

echo ""
echo "============================================================"
echo "  GIN-Zorin-Beauty ${VERSION} Applied! (${DE})"
echo "  Optimization:      zram (zstd 50%) + swappiness=10"
echo "  Browser:           $(brave-browser --version 2>/dev/null || echo 'Brave checked')"
echo "  GTK / WM Theme:    Orchis-Dark (Windows-style controls)"
echo "  Icons & Cursors:   Papirus-Dark + DMZ-White"
echo "  Sound Theme:       oxygen (crystalline system sounds)"
echo "  Reset anytime:     curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Zorin_Beauty/Zorin_Beauty.sh | sudo bash -s -- --reset"
echo "============================================================"
