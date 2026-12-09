#!/usr/bin/env bash
# ==============================================================================
# GIN-Zorin-Beauty v001 - 3D/Glass Theme, Gradient Icons, Cursors & Sound Theme
# Target: Zorin OS 16/17 (GNOME / X11 & Wayland) and Ubuntu GNOME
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

# Detect desktop user (works even under sudo)
TARGET_USER="${SUDO_USER:-$(who | awk '$1!="root"{print $1; exit}')}"
if [ -z "${TARGET_USER}" ]; then
    TARGET_USER=$(ls -1 /home 2>/dev/null | head -n 1 || echo "root")
fi
TARGET_UID=$(id -u "${TARGET_USER}")
TARGET_HOME=$(eval echo "~${TARGET_USER}")
DBUS_ADDR="unix:path=/run/user/${TARGET_UID}/bus"

run_gsettings() {
    sudo -u "${TARGET_USER}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" gsettings "$@" 2>/dev/null || true
}

if [ "$(id -u)" -ne 0 ]; then
    exec sudo -E bash "$0" "$@"
fi

if [ "${ACTION}" = "reset" ]; then
    echo "[*] Resetting Zorin OS appearance to defaults for ${TARGET_USER}..."
    run_gsettings set org.gnome.desktop.interface gtk-theme "ZorinBlue-Dark"
    run_gsettings set org.gnome.shell.extensions.user-theme name "ZorinBlue-Dark"
    run_gsettings set org.gnome.desktop.interface icon-theme "ZorinBlue-Dark"
    run_gsettings set org.gnome.desktop.interface cursor-theme "Adwaita"
    run_gsettings set org.gnome.desktop.sound theme-name "freedesktop"
    echo "[+] Zorin appearance reset complete."
    exit 0
fi

echo "============================================================"
echo "  GIN-Zorin-Beauty ${VERSION} - 3D Theme, Icons & Sounds"
echo "  Target User: ${TARGET_USER}"
echo "============================================================"

# 1. Install dependencies & Oxygen sound theme
echo "[1/5] Installing packages, GNOME Tweaks & Oxygen Sound Theme..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1 || true
apt-get install -y -qq git curl sassc libglib2.0-dev-bin gnome-tweaks \
    gnome-shell-extensions oxygen-sounds >/dev/null 2>&1 || true

TMP_DIR=$(mktemp -d /tmp/zorin_beauty_XXXXXX)
trap 'rm -rf "${TMP_DIR}"' EXIT

# 2. Install Orchis 3D/Modern GTK & Shell Theme
echo "[2/5] Installing Orchis 3D GTK & GNOME Shell theme..."
git clone --depth 1 https://github.com/vinceliuice/Orchis-theme.git "${TMP_DIR}/Orchis-theme" >/dev/null 2>&1
bash "${TMP_DIR}/Orchis-theme/install.sh" -d /usr/share/themes -t default -c dark -s standard --tweaks macos >/dev/null 2>&1 || true
sudo -u "${TARGET_USER}" bash "${TMP_DIR}/Orchis-theme/install.sh" -l -t default -c dark >/dev/null 2>&1 || true

# 3. Install WhiteSur 3D Gradient Icon Theme
echo "[3/5] Installing WhiteSur 3D Gradient icon theme..."
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "${TMP_DIR}/WhiteSur-icon-theme" >/dev/null 2>&1
bash "${TMP_DIR}/WhiteSur-icon-theme/install.sh" -d /usr/share/icons -t default >/dev/null 2>&1 || true

# 4. Install WhiteSur Cursors
echo "[4/5] Installing WhiteSur cursors..."
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-cursors.git "${TMP_DIR}/WhiteSur-cursors" >/dev/null 2>&1
mkdir -p /usr/share/icons/WhiteSur-cursors
cp -r "${TMP_DIR}/WhiteSur-cursors/dist/." /usr/share/icons/WhiteSur-cursors/ 2>/dev/null || true

# 5. Apply Themes, Icons, Cursors, Fonts & Sound Theme
echo "[5/5] Applying visual & sound themes for ${TARGET_USER}..."
sudo -u "${TARGET_USER}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" \
    gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com >/dev/null 2>&1 || true

run_gsettings set org.gnome.desktop.interface gtk-theme "Orchis-Dark"
run_gsettings set org.gnome.shell.extensions.user-theme name "Orchis-Dark"
run_gsettings set org.gnome.desktop.interface icon-theme "WhiteSur-dark"
run_gsettings set org.gnome.desktop.interface cursor-theme "WhiteSur-cursors"
run_gsettings set org.gnome.desktop.interface font-antialiasing "rgba"
run_gsettings set org.gnome.desktop.interface font-hinting "slight"

# Apply Oxygen crystalline sound theme
run_gsettings set org.gnome.desktop.sound theme-name "oxygen"
run_gsettings set org.gnome.desktop.sound event-sounds true
run_gsettings set org.gnome.desktop.sound input-feedback-sounds true

echo ""
echo "============================================================"
echo "  GIN-Zorin-Beauty ${VERSION} Applied!"
echo "  GTK / Shell Theme: Orchis-Dark (3D cards & shadows)"
echo "  Icons:             WhiteSur-dark (3D gradient)"
echo "  Cursors:           WhiteSur-cursors"
echo "  Sound Theme:       oxygen (crystalline system sounds)"
echo "  Reset anytime:     curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Zorin_Beauty/Zorin_Beauty.sh | sudo bash -s -- --reset"
echo "============================================================"
