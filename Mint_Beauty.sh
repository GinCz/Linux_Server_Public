#!/usr/bin/env bash
# ==============================================================================
# GIN-Mint-Beauty v001 - 3D Theme, Gradient Icons, Cursors & Oxygen Sound Theme
# Target: Linux Mint 19 / 20 / 21 / 22 (Cinnamon, MATE, XFCE)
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

# Detect desktop user (works under sudo)
TARGET_USER="${SUDO_USER:-$(who | awk '$1!="root"{print $1; exit}')}"
if [ -z "${TARGET_USER}" ]; then
    TARGET_USER=$(ls -1 /home 2>/dev/null | head -n 1 || echo "root")
fi
TARGET_UID=$(id -u "${TARGET_USER}")
DBUS_ADDR="unix:path=/run/user/${TARGET_UID}/bus"

run_user_cmd() {
    sudo -u "${TARGET_USER}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" "$@" 2>/dev/null || true
}

if [ "$(id -u)" -ne 0 ]; then
    exec sudo -E bash "$0" "$@"
fi

if [ "${ACTION}" = "reset" ]; then
    echo "[*] Resetting Linux Mint appearance to defaults for ${TARGET_USER}..."
    # Cinnamon
    run_user_cmd gsettings set org.cinnamon.desktop.interface gtk-theme "Mint-Y-Dark"
    run_user_cmd gsettings set org.cinnamon.desktop.interface icon-theme "Mint-Y"
    run_user_cmd gsettings set org.cinnamon.desktop.interface cursor-theme "DMZ-White"
    run_user_cmd gsettings set org.cinnamon.theme name "Mint-Y-Dark"
    run_user_cmd gsettings set org.cinnamon.desktop.wm.preferences theme "Mint-Y-Dark"
    run_user_cmd gsettings set org.cinnamon.desktop.sound theme-name "freedesktop"
    # MATE
    run_user_cmd gsettings set org.mate.interface gtk-theme "Mint-Y-Dark"
    run_user_cmd gsettings set org.mate.interface icon-theme "Mint-Y"
    run_user_cmd gsettings set org.mate.interface cursor-theme "DMZ-White"
    run_user_cmd gsettings set org.mate.Marco.general theme "Mint-Y-Dark"
    run_user_cmd gsettings set org.mate.sound theme-name "freedesktop"
    # XFCE
    run_user_cmd xfconf-query -c xsettings -p /Net/ThemeName -s "Mint-Y-Dark"
    run_user_cmd xfconf-query -c xsettings -p /Net/IconThemeName -s "Mint-Y"
    run_user_cmd xfconf-query -c xsettings -p /Gtk/CursorThemeName -s "DMZ-White"
    run_user_cmd xfconf-query -c xsettings -p /Net/SoundThemeName -s "freedesktop"
    echo "[+] Linux Mint appearance reset complete."
    exit 0
fi

OS_PRETTY="Linux Mint"
if [ -f /etc/os-release ]; then
    OS_PRETTY=$(. /etc/os-release && echo "${PRETTY_NAME:-Linux Mint}")
fi

echo "============================================================"
echo "  GIN-Mint-Beauty ${VERSION} - 3D Theme, Icons & Sounds"
echo "  OS: ${OS_PRETTY} | User: ${TARGET_USER}"
echo "============================================================"

# 1. Install dependencies & Oxygen sound theme (compatible with Mint 19 / Ubuntu 18.04+)
echo "[1/5] Installing packages & Oxygen Sound Theme..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1 || true
apt-get install -y -qq git curl oxygen-sounds libglib2.0-bin >/dev/null 2>&1 || true

TMP_DIR=$(mktemp -d /tmp/mint_beauty_XXXXXX)
trap 'rm -rf "${TMP_DIR}"' EXIT

# 2. Install Orchis 3D/Modern GTK & Cinnamon Theme (prebuilt CSS, no sassc issues on Mint 19)
echo "[2/5] Installing Orchis 3D GTK & Cinnamon theme..."
git clone --depth 1 https://github.com/vinceliuice/Orchis-theme.git "${TMP_DIR}/Orchis-theme" >/dev/null 2>&1
bash "${TMP_DIR}/Orchis-theme/install.sh" -d /usr/share/themes -t default -c dark -s standard >/dev/null 2>&1 || true

# 3. Install WhiteSur 3D Gradient Icon Theme
echo "[3/5] Installing WhiteSur 3D Gradient icon theme..."
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "${TMP_DIR}/WhiteSur-icon-theme" >/dev/null 2>&1
bash "${TMP_DIR}/WhiteSur-icon-theme/install.sh" -d /usr/share/icons -t default >/dev/null 2>&1 || true
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/WhiteSur-dark >/dev/null 2>&1 || true
fi

# 4. Install WhiteSur Cursors
echo "[4/5] Installing WhiteSur cursors..."
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-cursors.git "${TMP_DIR}/WhiteSur-cursors" >/dev/null 2>&1
mkdir -p /usr/share/icons/WhiteSur-cursors
cp -r "${TMP_DIR}/WhiteSur-cursors/dist/." /usr/share/icons/WhiteSur-cursors/ 2>/dev/null || true

# 5. Apply Themes, Icons, Cursors & Oxygen Sound Theme across Cinnamon / MATE / XFCE
echo "[5/5] Applying visual & sound themes for ${TARGET_USER}..."

# Cinnamon (Primary Mint DE)
run_user_cmd gsettings set org.cinnamon.desktop.interface gtk-theme "Orchis-Dark"
run_user_cmd gsettings set org.cinnamon.desktop.interface icon-theme "WhiteSur-dark"
run_user_cmd gsettings set org.cinnamon.desktop.interface cursor-theme "WhiteSur-cursors"
run_user_cmd gsettings set org.cinnamon.theme name "Orchis-Dark"
run_user_cmd gsettings set org.cinnamon.desktop.wm.preferences theme "Orchis-Dark"
run_user_cmd gsettings set org.cinnamon.desktop.sound theme-name "oxygen"
run_user_cmd gsettings set org.cinnamon.desktop.sound event-sounds true
run_user_cmd gsettings set org.cinnamon.desktop.sound input-feedback-sounds true
run_user_cmd gsettings set org.cinnamon.sounds login-enabled true
run_user_cmd gsettings set org.cinnamon.sounds notification-enabled true
run_user_cmd gsettings set org.cinnamon.sounds switch-enabled true
run_user_cmd gsettings set org.cinnamon.sounds close-enabled true
run_user_cmd gsettings set org.cinnamon.sounds minimize-enabled true
run_user_cmd gsettings set org.cinnamon.sounds maximize-enabled true

# MATE
run_user_cmd gsettings set org.mate.interface gtk-theme "Orchis-Dark"
run_user_cmd gsettings set org.mate.interface icon-theme "WhiteSur-dark"
run_user_cmd gsettings set org.mate.interface cursor-theme "WhiteSur-cursors"
run_user_cmd gsettings set org.mate.Marco.general theme "Orchis-Dark"
run_user_cmd gsettings set org.mate.sound theme-name "oxygen"
run_user_cmd gsettings set org.mate.sound event-sounds true

# XFCE
run_user_cmd xfconf-query -c xsettings -p /Net/ThemeName -s "Orchis-Dark"
run_user_cmd xfconf-query -c xsettings -p /Net/IconThemeName -s "WhiteSur-dark"
run_user_cmd xfconf-query -c xsettings -p /Gtk/CursorThemeName -s "WhiteSur-cursors"
run_user_cmd xfconf-query -c xfwm4 -p /general/theme -s "Orchis-Dark"
run_user_cmd xfconf-query -c xsettings -p /Net/SoundThemeName -s "oxygen"
run_user_cmd xfconf-query -c xsettings -p /Net/EnableEventSounds -s true

echo ""
echo "============================================================"
echo "  GIN-Mint-Beauty ${VERSION} Applied!"
echo "  GTK / Cinnamon:    Orchis-Dark (3D cards & shadows)"
echo "  Icons:             WhiteSur-dark (3D gradient)"
echo "  Cursors:           WhiteSur-cursors"
echo "  Sound Theme:       oxygen (crystalline system sounds)"
echo "  Reset anytime:     curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Mint_Beauty.sh | sudo bash -s -- --reset"
echo "============================================================"
