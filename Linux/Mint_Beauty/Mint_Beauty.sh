#!/usr/bin/env bash
# ==============================================================================
# GIN-Mint-Beauty v001 - 3D/Glass Theme, Gradient Icons, Cursors & Sound Theme
# Target: Linux Mint 19 (Tara/Tessa/Tina/Tricia) and Mint 20/21/22
# Desktops: Cinnamon, MATE, XFCE (X11)
# Owner: Vladimir Bulantsev (@GinCz)
# ==============================================================================

set -euo pipefail

VERSION="v001"
ACTION="install"
for arg in "$@"; do
    case "$arg" in
        --reset|reset) ACTION="reset" ;;
    esac
done

if [ "$(id -u)" -ne 0 ]; then
    exec sudo -E bash "$0" "$@"
fi

# Detect desktop user (works even under sudo or SSH)
TARGET_USER="${SUDO_USER:-$(who | awk '$1!="root"{print $1; exit}')}"
if [ -z "${TARGET_USER}" ]; then
    TARGET_USER=$(ls -1 /home 2>/dev/null | head -n 1 || echo "root")
fi
TARGET_UID=$(id -u "${TARGET_USER}")
TARGET_HOME=$(eval echo "~${TARGET_USER}")

# Detect DBUS_SESSION_BUS_ADDRESS (fallback to running session process for Mint 19/SSH)
DBUS_ADDR="unix:path=/run/user/${TARGET_UID}/bus"
if [ ! -S "/run/user/${TARGET_UID}/bus" ]; then
    SESSION_PID=$(pgrep -u "${TARGET_USER}" -f "cinnamon-session|mate-session|xfce4-session" | head -n 1 || true)
    if [ -n "${SESSION_PID}" ] && [ -r "/proc/${SESSION_PID}/environ" ]; then
        PROC_DBUS=$(tr '\0' '\n' < "/proc/${SESSION_PID}/environ" | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2- || true)
        [ -n "${PROC_DBUS}" ] && DBUS_ADDR="${PROC_DBUS}"
    fi
fi

# Detect Desktop Environment (Cinnamon / MATE / XFCE)
detect_de() {
    if pgrep -u "${TARGET_USER}" -x "cinnamon" >/dev/null 2>&1 || pgrep -u "${TARGET_USER}" -f "cinnamon-session" >/dev/null 2>&1; then
        echo "cinnamon"
    elif pgrep -u "${TARGET_USER}" -x "mate-panel" >/dev/null 2>&1 || pgrep -u "${TARGET_USER}" -f "mate-session" >/dev/null 2>&1; then
        echo "mate"
    elif pgrep -u "${TARGET_USER}" -x "xfwm4" >/dev/null 2>&1 || pgrep -u "${TARGET_USER}" -f "xfce4-session" >/dev/null 2>&1; then
        echo "xfce"
    else
        case "${XDG_CURRENT_DESKTOP:-}" in
            *Cinnamon*|*CINNAMON*) echo "cinnamon" ;;
            *MATE*) echo "mate" ;;
            *XFCE*) echo "xfce" ;;
            *) echo "cinnamon" ;;
        esac
    fi
}

DE=$(detect_de)

run_gsettings() {
    sudo -u "${TARGET_USER}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" gsettings "$@" 2>/dev/null || true
}

run_xfconf() {
    sudo -u "${TARGET_USER}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" xfconf-query "$@" 2>/dev/null || true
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
    echo "[*] Resetting Linux Mint (${DE}) appearance to defaults for ${TARGET_USER}..."

    DEFAULT_GTK="Mint-Y"
    [ -d "/usr/share/themes/Mint-Y-Dark" ] && DEFAULT_GTK="Mint-Y-Dark"
    [ ! -d "/usr/share/themes/${DEFAULT_GTK}" ] && [ -d "/usr/share/themes/Mint-X" ] && DEFAULT_GTK="Mint-X"

    DEFAULT_CURSOR="DMZ-White"
    [ ! -d "/usr/share/icons/DMZ-White" ] && DEFAULT_CURSOR="Adwaita"

    case "${DE}" in
        cinnamon)
            run_gsettings set org.cinnamon.desktop.interface gtk-theme "${DEFAULT_GTK}"
            run_gsettings set org.cinnamon.desktop.wm.preferences theme "${DEFAULT_GTK}"
            run_gsettings set org.cinnamon.theme name "Mint-Y"
            run_gsettings set org.cinnamon.desktop.interface icon-theme "Mint-Y"
            run_gsettings set org.cinnamon.desktop.interface cursor-theme "${DEFAULT_CURSOR}"
            run_gsettings set org.cinnamon.desktop.sound theme-name "freedesktop"
            run_gsettings set org.gnome.desktop.sound theme-name "freedesktop"
            ;;
        mate)
            run_gsettings set org.mate.interface gtk-theme "${DEFAULT_GTK}"
            run_gsettings set org.mate.Marco.general theme "${DEFAULT_GTK}"
            run_gsettings set org.mate.interface icon-theme "Mint-Y"
            run_gsettings set org.mate.peripherals-mouse cursor-theme "${DEFAULT_CURSOR}"
            run_gsettings set org.mate.sound theme-name "freedesktop"
            ;;
        xfce)
            run_xfconf -c xsettings -p /Net/ThemeName -n -t string -s "${DEFAULT_GTK}"
            run_xfconf -c xfwm4 -p /general/theme -n -t string -s "${DEFAULT_GTK}"
            run_xfconf -c xsettings -p /Net/IconThemeName -n -t string -s "Mint-Y"
            run_xfconf -c xsettings -p /Gtk/CursorThemeName -n -t string -s "${DEFAULT_CURSOR}"
            run_xfconf -c xsettings -p /Net/SoundThemeName -n -t string -s "freedesktop"
            ;;
    esac

    set_x11_default_cursor "${DEFAULT_CURSOR}"
    echo "[+] Linux Mint appearance reset complete."
    exit 0
fi

echo "============================================================"
echo "  GIN-Mint-Beauty ${VERSION} - 3D Theme, Icons & Sounds"
echo "  Target User: ${TARGET_USER} | Desktop: ${DE}"
echo "============================================================"

# 1. Install dependencies & Oxygen sound theme (Mint 19 / Ubuntu 18.04+ safe)
echo "[1/5] Installing packages, Murrine engine & Oxygen Sound Theme..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1 || true
apt-get install -y -qq git curl ca-certificates sassc libglib2.0-dev-bin \
    gtk2-engines-murrine oxygen-sounds libcanberra-gtk-module libcanberra-gtk3-module >/dev/null 2>&1 || true

TMP_DIR=$(mktemp -d /tmp/mint_beauty_XXXXXX)
trap 'rm -rf "${TMP_DIR}"' EXIT

# 2. Install Orchis 3D/Modern GTK, Metacity/Marco/XFWM & Cinnamon Theme
echo "[2/5] Installing Orchis 3D GTK & Desktop theme..."
git clone --depth 1 https://github.com/vinceliuice/Orchis-theme.git "${TMP_DIR}/Orchis-theme" >/dev/null 2>&1
bash "${TMP_DIR}/Orchis-theme/install.sh" -d /usr/share/themes -t default -c dark -s standard --tweaks macos >/dev/null 2>&1 || true

# Fallback for older sassc (e.g., 3.4.8 on Linux Mint 19) if tweaks SCSS compilation failed
if [ ! -d "/usr/share/themes/Orchis-Dark/gtk-3.0" ]; then
    echo "[*] Older sassc detected (Mint 19 compatibility) — installing standard pre-built Orchis-Dark..."
    bash "${TMP_DIR}/Orchis-theme/install.sh" -d /usr/share/themes -t default -c dark -s standard >/dev/null 2>&1 || true
fi

# Install libadwaita/GTK4 support only if GTK4 exists (Mint 21+/22+)
if dpkg -s libgtk-4-1 >/dev/null 2>&1; then
    sudo -u "${TARGET_USER}" bash "${TMP_DIR}/Orchis-theme/install.sh" -l -t default -c dark >/dev/null 2>&1 || true
fi

# 3. Install WhiteSur 3D Gradient Icon Theme
echo "[3/5] Installing WhiteSur 3D Gradient icon theme..."
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "${TMP_DIR}/WhiteSur-icon-theme" >/dev/null 2>&1
bash "${TMP_DIR}/WhiteSur-icon-theme/install.sh" -d /usr/share/icons -t default >/dev/null 2>&1 || true
if command -v gtk-update-icon-cache >/dev/null 2>&1 && [ -d "/usr/share/icons/WhiteSur-dark" ]; then
    gtk-update-icon-cache -f -q /usr/share/icons/WhiteSur-dark 2>/dev/null || true
fi

# 4. Install WhiteSur Cursors
echo "[4/5] Installing WhiteSur cursors..."
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-cursors.git "${TMP_DIR}/WhiteSur-cursors" >/dev/null 2>&1
mkdir -p /usr/share/icons/WhiteSur-cursors
cp -r "${TMP_DIR}/WhiteSur-cursors/dist/." /usr/share/icons/WhiteSur-cursors/ 2>/dev/null || true
set_x11_default_cursor "WhiteSur-cursors"

# 5. Apply Themes, Icons, Cursors, Fonts & Sound Theme
echo "[5/5] Applying visual & sound themes for ${TARGET_USER} (${DE})..."
case "${DE}" in
    cinnamon)
        run_gsettings set org.cinnamon.desktop.interface gtk-theme "Orchis-Dark"
        run_gsettings set org.cinnamon.desktop.wm.preferences theme "Orchis-Dark"
        run_gsettings set org.cinnamon.theme name "Orchis-Dark"
        run_gsettings set org.cinnamon.desktop.interface icon-theme "WhiteSur-dark"
        run_gsettings set org.cinnamon.desktop.interface cursor-theme "WhiteSur-cursors"

        # Font smoothing (Mint 19/20 xsettings + Mint 21+ interface)
        run_gsettings set org.cinnamon.settings-daemon.plugins.xsettings antialiasing "rgba"
        run_gsettings set org.cinnamon.settings-daemon.plugins.xsettings hinting "slight"
        run_gsettings set org.cinnamon.desktop.interface font-antialiasing "rgba"
        run_gsettings set org.cinnamon.desktop.interface font-hinting "slight"

        # Oxygen crystalline sound theme
        run_gsettings set org.cinnamon.desktop.sound theme-name "oxygen"
        run_gsettings set org.cinnamon.desktop.sound event-sounds true
        run_gsettings set org.cinnamon.desktop.sound input-feedback-sounds true
        run_gsettings set org.gnome.desktop.sound theme-name "oxygen"
        run_gsettings set org.gnome.desktop.sound event-sounds true
        run_gsettings set org.gnome.desktop.sound input-feedback-sounds true
        for snd_key in notification-enabled switch-enabled close-enabled map-enabled minimize-enabled maximize-enabled unmaximize-enabled tile-enabled; do
            run_gsettings set org.cinnamon.sounds "${snd_key}" true
        done
        ;;
    mate)
        run_gsettings set org.mate.interface gtk-theme "Orchis-Dark"
        run_gsettings set org.mate.Marco.general theme "Orchis-Dark"
        run_gsettings set org.mate.interface icon-theme "WhiteSur-dark"
        run_gsettings set org.mate.peripherals-mouse cursor-theme "WhiteSur-cursors"
        run_gsettings set org.mate.font-rendering antialiasing "rgba"
        run_gsettings set org.mate.font-rendering hinting "slight"
        run_gsettings set org.mate.sound theme-name "oxygen"
        run_gsettings set org.mate.sound event-sounds true
        run_gsettings set org.mate.sound input-feedback-sounds true
        ;;
    xfce)
        run_xfconf -c xsettings -p /Net/ThemeName -n -t string -s "Orchis-Dark"
        run_xfconf -c xfwm4 -p /general/theme -n -t string -s "Orchis-Dark"
        run_xfconf -c xsettings -p /Net/IconThemeName -n -t string -s "WhiteSur-dark"
        run_xfconf -c xsettings -p /Gtk/CursorThemeName -n -t string -s "WhiteSur-cursors"
        run_xfconf -c xsettings -p /Xft/Antialias -n -t int -s 1
        run_xfconf -c xsettings -p /Xft/RGBA -n -t string -s "rgb"
        run_xfconf -c xsettings -p /Xft/HintStyle -n -t string -s "hintslight"
        run_xfconf -c xsettings -p /Net/SoundThemeName -n -t string -s "oxygen"
        run_xfconf -c xsettings -p /Net/EnableEventSounds -n -t bool -s true
        run_xfconf -c xsettings -p /Net/EnableInputFeedbackSounds -n -t bool -s true
        ;;
esac

echo ""
echo "============================================================"
echo "  GIN-Mint-Beauty ${VERSION} Applied! (${DE})"
echo "  GTK / WM / Shell:  Orchis-Dark (3D cards & shadows)"
echo "  Icons:             WhiteSur-dark (3D gradient)"
echo "  Cursors:           WhiteSur-cursors"
echo "  Sound Theme:       oxygen (crystalline system sounds)"
echo "  Reset anytime:     curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Mint_Beauty/Mint_Beauty.sh | sudo bash -s -- --reset"
echo "============================================================"
