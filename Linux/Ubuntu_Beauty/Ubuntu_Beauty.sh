#!/usr/bin/env bash
# ==============================================================================
# GIN-Ubuntu-Beauty v001 - Universal 3D Theme, Icons, Cursors & Sound Theme
# Target: Ubuntu Desktop 20.04/22.04/24.04+, Debian GNOME, Pop!_OS, Zorin OS
# Display: GNOME Shell (X11 & Wayland) + libadwaita (GTK4)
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

# Detect DBUS_SESSION_BUS_ADDRESS (with /proc fallback)
DBUS_ADDR="unix:path=/run/user/${TARGET_UID}/bus"
if [ ! -S "/run/user/${TARGET_UID}/bus" ]; then
    SESSION_PID=$(pgrep -u "${TARGET_USER}" -f "gnome-session|gnome-shell" | head -n 1 || true)
    if [ -n "${SESSION_PID}" ] && [ -r "/proc/${SESSION_PID}/environ" ]; then
        PROC_DBUS=$(tr '\0' '\n' < "/proc/${SESSION_PID}/environ" | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2- || true)
        [ -n "${PROC_DBUS}" ] && DBUS_ADDR="${PROC_DBUS}"
    fi
fi

run_gsettings() {
    sudo -u "${TARGET_USER}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" gsettings "$@" 2>/dev/null || true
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
    echo "[*] Resetting Ubuntu / GNOME appearance to defaults for ${TARGET_USER}..."

    if [ -d "/usr/share/themes/ZorinBlue-Dark" ]; then
        DEFAULT_GTK="ZorinBlue-Dark"
        DEFAULT_SHELL="ZorinBlue-Dark"
        DEFAULT_ICON="ZorinBlue-Dark"
        DEFAULT_CURSOR="Adwaita"
    elif [ -d "/usr/share/themes/Yaru-dark" ] || [ -d "/usr/share/themes/Yaru" ]; then
        DEFAULT_GTK="Yaru"
        [ -d "/usr/share/themes/Yaru-dark" ] && DEFAULT_GTK="Yaru-dark"
        DEFAULT_SHELL="${DEFAULT_GTK}"
        DEFAULT_ICON="Yaru"
        DEFAULT_CURSOR="Yaru"
    else
        DEFAULT_GTK="Adwaita"
        DEFAULT_SHELL=""
        DEFAULT_ICON="Adwaita"
        DEFAULT_CURSOR="Adwaita"
    fi

    run_gsettings set org.gnome.desktop.interface gtk-theme "${DEFAULT_GTK}"
    run_gsettings set org.gnome.shell.extensions.user-theme name "${DEFAULT_SHELL}"
    run_gsettings set org.gnome.desktop.interface icon-theme "${DEFAULT_ICON}"
    run_gsettings set org.gnome.desktop.interface cursor-theme "${DEFAULT_CURSOR}"
    run_gsettings set org.gnome.desktop.sound theme-name "freedesktop"

    # Remove user-level libadwaita GTK4 override if created by Orchis -l
    rm -rf "${TARGET_HOME}/.config/gtk-4.0/gtk.css" "${TARGET_HOME}/.config/gtk-4.0/gtk-dark.css" "${TARGET_HOME}/.config/gtk-4.0/assets" 2>/dev/null || true
    set_x11_default_cursor "${DEFAULT_CURSOR}"

    echo "[+] GNOME appearance reset complete (${DEFAULT_GTK})."
    exit 0
fi

OS_PRETTY="Ubuntu / GNOME"
if [ -f /etc/os-release ]; then
    OS_PRETTY=$(. /etc/os-release && echo "${PRETTY_NAME:-Ubuntu / GNOME}")
fi

echo "============================================================"
echo "  GIN-Ubuntu-Beauty ${VERSION} - Universal 3D Theme & Sounds"
echo "  OS: ${OS_PRETTY} | User: ${TARGET_USER}"
echo "============================================================"

# 1. Install dependencies & Oxygen sound theme
echo "[1/5] Installing packages, GNOME Tweaks & Oxygen Sound Theme..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1 || true
apt-get install -y -qq git curl ca-certificates sassc libglib2.0-dev-bin \
    gnome-tweaks gnome-shell-extensions oxygen-sounds \
    libcanberra-gtk-module libcanberra-gtk3-module >/dev/null 2>&1 || true
apt-get install -y -qq gnome-shell-extension-manager >/dev/null 2>&1 || true

TMP_DIR=$(mktemp -d /tmp/ubuntu_beauty_XXXXXX)
trap 'rm -rf "${TMP_DIR}"' EXIT

# 2. Install Orchis 3D/Modern GTK, libadwaita & GNOME Shell Theme
echo "[2/5] Installing Orchis 3D GTK, libadwaita & GNOME Shell theme..."
git clone --depth 1 https://github.com/vinceliuice/Orchis-theme.git "${TMP_DIR}/Orchis-theme" >/dev/null 2>&1
bash "${TMP_DIR}/Orchis-theme/install.sh" -d /usr/share/themes -t default -c dark -s standard --tweaks macos >/dev/null 2>&1 || true

# Fallback if older sassc fails on --tweaks
if [ ! -d "/usr/share/themes/Orchis-Dark/gtk-3.0" ]; then
    bash "${TMP_DIR}/Orchis-theme/install.sh" -d /usr/share/themes -t default -c dark -s standard >/dev/null 2>&1 || true
fi

# Install libadwaita / GTK4 support for modern Ubuntu (22.04/24.04+) & GNOME 42+
sudo -u "${TARGET_USER}" bash "${TMP_DIR}/Orchis-theme/install.sh" -l -t default -c dark >/dev/null 2>&1 || true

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
echo "[5/5] Applying visual & sound themes for ${TARGET_USER}..."
sudo -u "${TARGET_USER}" DBUS_SESSION_BUS_ADDRESS="${DBUS_ADDR}" \
    gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com >/dev/null 2>&1 || true

run_gsettings set org.gnome.desktop.interface gtk-theme "Orchis-Dark"
run_gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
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
echo "  GIN-Ubuntu-Beauty ${VERSION} Applied!"
echo "  GTK / Shell Theme: Orchis-Dark (3D cards, shadows & libadwaita)"
echo "  Icons:             WhiteSur-dark (3D gradient)"
echo "  Cursors:           WhiteSur-cursors"
echo "  Sound Theme:       oxygen (crystalline system sounds)"
echo "  Reset anytime:     curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/Ubuntu_Beauty/Ubuntu_Beauty.sh | sudo bash -s -- --reset"
echo "============================================================"
