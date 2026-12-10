#!/usr/bin/env bash
# ==============================================================================
# NoPass_Admin.sh — Universal Password-Prompt Removal for Linux Desktops
# Target OS: Linux Mint (19–22+), Zorin OS (16–18+), Ubuntu (20.04–24.04+), Debian
# Keeps the user's login password intact while disabling password prompts for:
#   1. sudo (terminal / scripts)
#   2. PolicyKit / polkit (GUI: Language, Services, Updates, Drivers, Network, etc.)
#   3. Chromium-based browsers (Brave, Chrome, Chromium, CentBrowser, Vivaldi, Edge, Opera)
#      including newly installed/updated browsers via APT DPkg::Post-Invoke hook.
# Usage:
#   curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/NoPass_Admin/NoPass_Admin.sh | sudo bash
#   curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/NoPass_Admin/NoPass_Admin.sh | sudo bash -s -- --reset
# ==============================================================================

set -euo pipefail

VERSION="v1.0.0"
SUDOERS_FILE="/etc/sudoers.d/99-nopass-admin"
PKLA_FILE="/etc/polkit-1/localauthority/50-local.d/99-nopass-admin.pkla"
RULES_FILE="/etc/polkit-1/rules.d/99-nopass-admin.rules"
PATCHER_BIN="/usr/local/sbin/nopass-browsers-patch.sh"
APT_HOOK_FILE="/etc/apt/apt.conf.d/99-nopass-browsers"

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Please run as root (use sudo)." >&2
    exit 1
fi

detect_target_user() {
    local u=""
    if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
        u="${SUDO_USER}"
    fi
    if [[ -z "$u" ]]; then
        u="$(logname 2>/dev/null || true)"
        [[ "$u" == "root" ]] && u=""
    fi
    if [[ -z "$u" ]]; then
        u="$(who | awk '$1 != "root" {print $1; exit}')"
    fi
    if [[ -z "$u" ]]; then
        u="$(awk -F: '$3 >= 1000 && $3 < 65534 && $1 != "nobody" {print $1; exit}' /etc/passwd)"
    fi
    echo "$u"
}

TARGET_USER="$(detect_target_user)"
if [[ -z "$TARGET_USER" ]]; then
    echo "ERROR: Could not detect non-root target user." >&2
    exit 1
fi

install_browser_patcher() {
    cat << 'EOF_PATCHER' > "${PATCHER_BIN}"
#!/usr/bin/env bash
# Automatically add --password-store=basic to Chromium-based browser .desktop launchers
# so they never prompt to unlock GNOME Keyring / Seahorse.
set -euo pipefail

PATTERNS=(
    "brave-browser*.desktop"
    "com.brave.Browser*.desktop"
    "google-chrome*.desktop"
    "com.google.Chrome*.desktop"
    "chromium*.desktop"
    "org.chromium.Chromium*.desktop"
    "centbrowser*.desktop"
    "vivaldi*.desktop"
    "microsoft-edge*.desktop"
    "opera*.desktop"
    "yandex-browser*.desktop"
)

SEARCH_DIRS=(
    "/usr/share/applications"
    "/usr/local/share/applications"
    "/var/lib/flatpak/exports/share/applications"
    "/var/lib/snapd/desktop/applications"
)

for home_dir in /home/*; do
    if [[ -d "${home_dir}/.local/share/applications" ]]; then
        SEARCH_DIRS+=("${home_dir}/.local/share/applications")
    fi
done

patched_count=0
for dir in "${SEARCH_DIRS[@]}"; do
    [[ -d "$dir" ]] || continue
    for pat in "${PATTERNS[@]}"; do
        for desktop_file in "$dir"/$pat; do
            [[ -f "$desktop_file" ]] || continue
            if grep -q '^Exec=' "$desktop_file" && ! grep -q -- '--password-store=basic' "$desktop_file"; then
                sed -i -E 's|^(Exec=[^ ]+)(.*)$|\1 --password-store=basic\2|' "$desktop_file"
                patched_count=$((patched_count + 1))
            fi
        done
    done
done

echo "[NoPass_Admin] Browser .desktop files patched: ${patched_count}"
EOF_PATCHER
    chmod 0755 "${PATCHER_BIN}"

    cat << EOF_HOOK > "${APT_HOOK_FILE}"
DPkg::Post-Invoke { "${PATCHER_BIN} >/dev/null 2>&1 || true"; };
EOF_HOOK
    chmod 0644 "${APT_HOOK_FILE}"
}

reset_all() {
    echo "=== [NoPass_Admin ${VERSION}] Reverting changes ==="
    rm -f "${SUDOERS_FILE}" "${PKLA_FILE}" "${RULES_FILE}" "${APT_HOOK_FILE}" "${PATCHER_BIN}"

    local dirs=(
        "/usr/share/applications"
        "/usr/local/share/applications"
        "/var/lib/flatpak/exports/share/applications"
        "/var/lib/snapd/desktop/applications"
    )
    for home_dir in /home/*; do
        [[ -d "${home_dir}/.local/share/applications" ]] && dirs+=("${home_dir}/.local/share/applications")
    done
    for dir in "${dirs[@]}"; do
        [[ -d "$dir" ]] || continue
        find "$dir" -maxdepth 1 -type f -name '*.desktop' -exec sed -i 's/ --password-store=basic//g' {} + 2>/dev/null || true
    done

    systemctl restart polkit 2>/dev/null || true
    echo "[OK] Password prompts restored to OS defaults."
}

if [[ "${1:-}" == "--reset" ]]; then
    reset_all
    exit 0
fi

echo "=== [NoPass_Admin ${VERSION}] Configuring passwordless admin & browsers for user: ${TARGET_USER} ==="

# 1. Passwordless sudo
echo "${TARGET_USER} ALL=(ALL:ALL) NOPASSWD: ALL" > "${SUDOERS_FILE}"
chmod 0440 "${SUDOERS_FILE}"
visudo -cf "${SUDOERS_FILE}"
echo "[OK] sudoers configured: ${SUDOERS_FILE}"

# 2. Passwordless PolicyKit (Polkit 0.105 .pkla + Polkit 0.120+ .rules)
if [[ -d /etc/polkit-1/localauthority ]]; then
    mkdir -p /etc/polkit-1/localauthority/50-local.d
    cat << EOF_PKLA > "${PKLA_FILE}"
[Allow ${TARGET_USER} and admin groups all actions without password]
Identity=unix-user:${TARGET_USER};unix-group:sudo;unix-group:adm;unix-group:wheel
Action=*
ResultAny=yes
ResultInactive=yes
ResultActive=yes
EOF_PKLA
    chmod 0644 "${PKLA_FILE}"
    echo "[OK] Polkit (.pkla) configured: ${PKLA_FILE}"
fi

if [[ -d /etc/polkit-1/rules.d ]]; then
    cat << EOF_RULES > "${RULES_FILE}"
polkit.addRule(function(action, subject) {
    if (subject.user == "${TARGET_USER}" || subject.isInGroup("sudo") || subject.isInGroup("adm") || subject.isInGroup("wheel")) {
        return polkit.Result.YES;
    }
});
EOF_RULES
    chmod 0644 "${RULES_FILE}"
    echo "[OK] Polkit (.rules) configured: ${RULES_FILE}"
fi

systemctl restart polkit 2>/dev/null || true

# 3. Chromium-based browsers (Brave, Chrome, CentBrowser, Chromium, Vivaldi, Edge, Opera)
install_browser_patcher
"${PATCHER_BIN}"
echo "[OK] APT hook installed: ${APT_HOOK_FILE} (auto-patches newly installed/updated browsers)"

# 4. Verify sudo
if su - "${TARGET_USER}" -c "sudo -n id" >/dev/null 2>&1; then
    echo "[VERIFIED] Passwordless sudo is active for ${TARGET_USER}."
else
    echo "[WARN] sudo -n test did not return 0; please check /etc/sudoers."
fi

echo "=== Done! Login password remains unchanged; admin & browser keyring prompts are disabled. ==="
