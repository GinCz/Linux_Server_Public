#!/usr/bin/env bash
# ==============================================================================
# GIN-Agent Linux v004 - Universal Installer for Linux Mint & Zorin OS
# (Also supports Ubuntu, Debian, RHEL/Fedora, Arch)
# Owner: Vladimir Bulantsev (@GinCz)
# Source: https://github.com/GinCz/Linux_Server_Public
# Security: Zero hardcoded passwords, tokens, or raw IP addresses.
# ==============================================================================

set -euo pipefail

VERSION="v004"
INSTALL_DIR="/opt/gin-agent"
CONFIG_FILE="${INSTALL_DIR}/config.json"
SERVICE_NAME="gin-agent.service"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}"
RD_VERSION="1.3.8"
RD_PORTAL_URL="https://rd.gincz.com"
EU_GATEWAY_URL="https://remote.gincz.com/agent-api"
GH_RAW_BASE="https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main"

ACTION="install"
SILENT="0"
INSTALL_KEY="${GIN_KEY:-}"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --uninstall|uninstall|/uninstall) ACTION="uninstall"; shift ;;
        --silent|-s|/silent) SILENT="1"; shift ;;
        --key|-k) INSTALL_KEY="${2:-}"; shift 2 ;;
        *) shift ;;
    esac
done

# Auto-elevate to root
if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
        exec sudo -E bash "$0" "$@"
    else
        echo "[-] Error: Run as root (sudo bash $0)"
        exit 1
    fi
fi

# Uninstall mode
if [ "$ACTION" = "uninstall" ]; then
    echo "[*] Uninstalling GIN-Agent Linux..."
    PIN=""
    if [ -f "${INSTALL_DIR}/pin.txt" ]; then
        PIN=$(tr -d '[:space:]' < "${INSTALL_DIR}/pin.txt" || true)
    fi
    HOST_NAME=$(hostname)
    AGENT_TOKEN=""
    if [ -f "${CONFIG_FILE}" ]; then
        AGENT_TOKEN=$(python3 -c "import json; print(json.load(open('${CONFIG_FILE}')).get('agent_token',''))" 2>/dev/null || true)
    fi
    if [ -n "${AGENT_TOKEN}" ]; then
        curl -sk --max-time 4 -X POST "${EU_GATEWAY_URL}/unregister" \
            -H "Token: ${AGENT_TOKEN}" \
            -H "Content-Type: application/json" \
            -d "{\"pin\":\"${PIN}\",\"host\":\"${HOST_NAME}\"}" >/dev/null 2>&1 || true
    fi
    curl -sk --max-time 4 "${RD_PORTAL_URL}/api/unregister?pin=${PIN}&host=${HOST_NAME}" >/dev/null 2>&1 || true

    systemctl stop "${SERVICE_NAME}" >/dev/null 2>&1 || true
    systemctl disable "${SERVICE_NAME}" >/dev/null 2>&1 || true
    rm -f "${SERVICE_FILE}" /usr/local/bin/gin-agent
    systemctl daemon-reload >/dev/null 2>&1 || true
    rm -rf "${INSTALL_DIR}"
    echo "[+] GIN-Agent Linux uninstalled cleanly."
    exit 0
fi

# Detect OS (Linux Mint / Zorin OS / Ubuntu / Debian / etc.)
OS_PRETTY="Linux"
if [ -f /etc/os-release ]; then
    OS_PRETTY=$(. /etc/os-release && echo "${PRETTY_NAME:-Linux}")
fi

echo "============================================================"
echo "  GIN-Agent Linux ${VERSION} - Universal Setup (EU)"
echo "  Detected OS: ${OS_PRETTY}"
echo "============================================================"

# Prompt for RustDesk password manually (unless silent upgrade with existing config)
RD_PASS=""
if [ "${SILENT}" = "0" ] || [ ! -s "${CONFIG_FILE}" ]; then
    if [ -r /dev/tty ]; then
        while [ -z "${RD_PASS}" ]; do
            read -rsp "[?] Enter RustDesk permanent password: " RD_PASS </dev/tty
            echo ""
        done
    elif [ -n "${INSTALL_KEY}" ]; then
        RD_PASS="${INSTALL_KEY}"
    else
        echo "[-] Error: Interactive TTY required to enter password."
        exit 1
    fi
fi

KEY_FOR_API="${INSTALL_KEY:-$RD_PASS}"

# 1. Install dependencies (Mint / Zorin / Ubuntu / Debian)
echo "[1/6] Installing required packages & diagnostics..."
if command -v apt-get >/dev/null 2>&1; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq >/dev/null 2>&1 || true
    apt-get install -y -qq curl wget python3 smartmontools pciutils dmidecode \
        libxdo3 libayatana-appindicator3-1 x11-xserver-utils net-tools >/dev/null 2>&1 || true
elif command -v dnf >/dev/null 2>&1; then
    dnf install -y -q curl wget python3 smartmontools pciutils dmidecode >/dev/null 2>&1 || true
elif command -v pacman >/dev/null 2>&1; then
    pacman -Sy --noconfirm curl wget python smartmontools pciutils dmidecode >/dev/null 2>&1 || true
fi

# 2. Zorin OS / GNOME Wayland compatibility fix for unattended RustDesk
echo "[2/6] Checking Display Server (X11/Wayland) for unattended RustDesk..."
for gdm_cfg in /etc/gdm3/custom.conf /etc/gdm/custom.conf; do
    if [ -f "${gdm_cfg}" ]; then
        if grep -qE '^[#[:space:]]*WaylandEnable=' "${gdm_cfg}"; then
            if ! grep -qE '^WaylandEnable=false' "${gdm_cfg}"; then
                cp "${gdm_cfg}" "${gdm_cfg}.bak_gin" 2>/dev/null || true
                sed -i 's/^[#[:space:]]*WaylandEnable=.*/WaylandEnable=false/' "${gdm_cfg}"
                echo "    -> Configured Xorg (WaylandEnable=false) in ${gdm_cfg} (takes full effect on next reboot/logout)"
            fi
        fi
    fi
done

# 3. Install/Verify RustDesk & apply manually entered password
echo "[3/6] Installing/verifying RustDesk (${RD_VERSION})..."
ARCH=$(uname -m)
case "${ARCH}" in
    x86_64) DEB_ARCH="amd64"; RPM_ARCH="x86_64" ;;
    aarch64|arm64) DEB_ARCH="arm64v8"; RPM_ARCH="aarch64" ;;
    *) DEB_ARCH="amd64"; RPM_ARCH="x86_64" ;;
esac

if ! command -v rustdesk >/dev/null 2>&1; then
    echo "    -> Downloading RustDesk ${RD_VERSION} (${DEB_ARCH})..."
    TMP_RD=$(mktemp -d /tmp/gin_rd_XXXXXX)
    if command -v apt-get >/dev/null 2>&1; then
        RD_URL="https://github.com/rustdesk/rustdesk/releases/download/${RD_VERSION}/rustdesk-${RD_VERSION}-${DEB_ARCH}.deb"
        curl -sL --connect-timeout 15 --max-time 120 "${RD_URL}" -o "${TMP_RD}/rustdesk.deb" || true
        if [ -s "${TMP_RD}/rustdesk.deb" ]; then
            dpkg -i "${TMP_RD}/rustdesk.deb" >/dev/null 2>&1 || apt-get install -f -y -qq >/dev/null 2>&1 || true
        fi
    elif command -v dnf >/dev/null 2>&1; then
        RD_URL="https://github.com/rustdesk/rustdesk/releases/download/${RD_VERSION}/rustdesk-${RD_VERSION}-${RPM_ARCH}.rpm"
        curl -sL --connect-timeout 15 --max-time 120 "${RD_URL}" -o "${TMP_RD}/rustdesk.rpm" || true
        if [ -s "${TMP_RD}/rustdesk.rpm" ]; then
            dnf install -y -q "${TMP_RD}/rustdesk.rpm" >/dev/null 2>&1 || true
        fi
    fi
    rm -rf "${TMP_RD}"
fi

configure_rustdesk_profile() {
    local cfg_dir="$1"
    local owner="$2"
    mkdir -p "${cfg_dir}"
    local toml2="${cfg_dir}/RustDesk2.toml"
    if [ ! -f "${toml2}" ]; then
        cat > "${toml2}" << 'EOF_TOML'
[options]
verification-method = 'use-permanent-password'
approve-mode = 'password'
EOF_TOML
    else
        grep -q "verification-method" "${toml2}" || echo "verification-method = 'use-permanent-password'" >> "${toml2}"
        grep -q "approve-mode" "${toml2}" || echo "approve-mode = 'password'" >> "${toml2}"
    fi
    if [ -n "${owner}" ] && id "${owner}" >/dev/null 2>&1; then
        chown -R "${owner}:${owner}" "${cfg_dir}" 2>/dev/null || true
    fi
}

configure_rustdesk_profile "/root/.config/rustdesk" "root"
for user_home in /home/*; do
    if [ -d "${user_home}" ]; then
        u_name=$(basename "${user_home}")
        configure_rustdesk_profile "${user_home}/.config/rustdesk" "${u_name}"
    fi
done

if command -v rustdesk >/dev/null 2>&1; then
    systemctl daemon-reload >/dev/null 2>&1 || true
    systemctl enable rustdesk >/dev/null 2>&1 || true
    systemctl restart rustdesk >/dev/null 2>&1 || true
    sleep 2
    if [ -n "${RD_PASS}" ]; then
        rustdesk --password "${RD_PASS}" >/dev/null 2>&1 || true
    fi
fi

# 4. Deterministic 9-digit Hardware GIN-PIN & Secure Runtime Config
echo "[4/6] Generating Hardware GIN-PIN & fetching EU agent config..."
mkdir -p "${INSTALL_DIR}/state" "${INSTALL_DIR}/logs" "${INSTALL_DIR}/backup"
chmod 700 "${INSTALL_DIR}"

python3 - << 'PY_PIN' > "${INSTALL_DIR}/pin.txt"
import hashlib, os, socket, struct, subprocess

def read_dmi(sysfs_path: str, dmi_key: str) -> str:
    if os.path.isfile(sysfs_path):
        try:
            with open(sysfs_path, "r", encoding="utf-8", errors="ignore") as f:
                v = f.read().strip()
                if v:
                    return v
        except Exception:
            pass
    try:
        v = subprocess.check_output(["dmidecode", "-s", dmi_key], text=True, stderr=subprocess.DEVNULL, timeout=3).strip()
        if v:
            return v
    except Exception:
        pass
    return ""

uuid = read_dmi("/sys/class/dmi/id/product_uuid", "system-uuid").upper()
board = read_dmi("/sys/class/dmi/id/board_serial", "baseboard-serial-number")
if not uuid or uuid.lower() in ("none", "to be filled by o.e.m.", "default string"):
    uuid = socket.gethostname()
if not board or board.lower() in ("none", "to be filled by o.e.m.", "default string"):
    board = "DefaultBoard"

raw_pin = f"hw_win_{uuid}_{board}"
digest = hashlib.sha256(raw_pin.encode("utf-8")).digest()
num = abs(struct.unpack(">q", digest[:8])[0]) % 900000000 + 100000000
s = f"{num:09d}"
print(f"{s[0:3]}-{s[3:6]}-{s[6:9]}")
PY_PIN
GIN_PIN=$(tr -d '[:space:]' < "${INSTALL_DIR}/pin.txt")
echo "    -> GIN-PIN: ${GIN_PIN}"

if [ ! -s "${CONFIG_FILE}" ] || [ -n "${KEY_FOR_API}" ]; then
    BOOT_RESP=$(curl -sS --max-time 8 -H "X-Install-Key: ${KEY_FOR_API}" "${RD_PORTAL_URL}/api/linux_bootstrap" 2>/dev/null || true)
    if echo "${BOOT_RESP}" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('agent_token')" >/dev/null 2>&1; then
        printf '%s' "${BOOT_RESP}" > "${CONFIG_FILE}"
        chmod 600 "${CONFIG_FILE}"
        echo "    -> Authenticated EU gateway config saved."
    elif [ ! -s "${CONFIG_FILE}" ]; then
        echo "[-] Warning: Bootstrap key rejected or unreachable. Agent token missing; re-run with valid key."
    fi
fi

# 5. Deploy Python Agent Daemon & CLI tool
echo "[5/6] Deploying GIN-Agent daemon (${VERSION})..."
cat > "${INSTALL_DIR}/gin_agent.py" << 'EOF_PY'
#!/usr/bin/env python3
"""GIN-Agent Linux Daemon: Universal Mint/Zorin/Ubuntu EU remote control, rd.gincz.com heartbeat, and GitHub auto-update."""

import glob
import hashlib
import json
import os
import re
import shutil
import socket
import ssl
import struct
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request

VERSION = "v004"
INSTALL_DIR = "/opt/gin-agent"
CONFIG_FILE = os.path.join(INSTALL_DIR, "config.json")
STATE_FILE = os.path.join(INSTALL_DIR, "state", "heartbeat.json")
LOG_FILE = os.path.join(INSTALL_DIR, "logs", "agent.log")
PIN_FILE = os.path.join(INSTALL_DIR, "pin.txt")
RD_PORTAL = "https://rd.gincz.com"
GH_RAW_BASE = "https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main"
DEFAULT_GATEWAYS = [
    ("Europe (remote.gincz.com)", "https://remote.gincz.com/agent-api"),
]

SSL_CTX = ssl.create_default_context()


def log(msg: str) -> None:
    ts = time.strftime("%Y-%m-%d %H:%M:%S")
    line = f"[{ts}] {msg}\n"
    try:
        if os.path.isfile(LOG_FILE) and os.path.getsize(LOG_FILE) > 2 * 1024 * 1024:
            shutil.move(LOG_FILE, LOG_FILE + ".1")
        with open(LOG_FILE, "a", encoding="utf-8") as f:
            f.write(line)
    except Exception:
        pass


def load_runtime_config() -> tuple:
    try:
        with open(CONFIG_FILE, "r", encoding="utf-8") as f:
            cfg = json.load(f)
        token = str(cfg.get("agent_token", "")).strip()
        gws = cfg.get("gateways") or DEFAULT_GATEWAYS
        return token, [tuple(g) for g in gws]
    except Exception:
        return "", DEFAULT_GATEWAYS


def _read_dmi(sysfs_path: str, dmi_key: str) -> str:
    if os.path.isfile(sysfs_path):
        try:
            with open(sysfs_path, "r", encoding="utf-8", errors="ignore") as f:
                v = f.read().strip()
                if v:
                    return v
        except Exception:
            pass
    try:
        v = subprocess.check_output(["dmidecode", "-s", dmi_key], text=True, stderr=subprocess.DEVNULL, timeout=3).strip()
        if v:
            return v
    except Exception:
        pass
    return ""


def get_pin() -> str:
    try:
        uuid = _read_dmi("/sys/class/dmi/id/product_uuid", "system-uuid").upper()
        board = _read_dmi("/sys/class/dmi/id/board_serial", "baseboard-serial-number")
        if not uuid or uuid.lower() in ("none", "to be filled by o.e.m.", "default string"):
            uuid = socket.gethostname()
        if not board or board.lower() in ("none", "to be filled by o.e.m.", "default string"):
            board = "DefaultBoard"
        raw_pin = f"hw_win_{uuid}_{board}"
        digest = hashlib.sha256(raw_pin.encode("utf-8")).digest()
        num = abs(struct.unpack(">q", digest[:8])[0]) % 900000000 + 100000000
        s = f"{num:09d}"
        pin = f"{s[0:3]}-{s[3:6]}-{s[6:9]}"
        try:
            with open(PIN_FILE, "w", encoding="utf-8") as f:
                f.write(pin + "\n")
        except Exception:
            pass
        return pin
    except Exception:
        try:
            with open(PIN_FILE, "r", encoding="utf-8") as f:
                return f.read().strip()
        except Exception:
            return "000-000-000"


def get_active_user() -> str:
    try:
        out = subprocess.check_output(["who"], text=True, timeout=3)
        for line in out.splitlines():
            parts = line.split()
            if parts and parts[0] != "root":
                return parts[0]
    except Exception:
        pass
    homes = [os.path.basename(p) for p in glob.glob("/home/*") if os.path.isdir(p)]
    return homes[0] if homes else "root"


def get_rustdesk_id() -> str:
    try:
        out = subprocess.check_output(["rustdesk", "--get-id"], text=True, stderr=subprocess.DEVNULL, timeout=5)
        digits = re.sub(r"\D", "", out)
        if 6 <= len(digits) <= 12:
            return digits
    except Exception:
        pass
    candidates = ["/root/.config/rustdesk/RustDesk.toml", "/root/.config/rustdesk/RustDesk2.toml"]
    candidates += glob.glob("/home/*/.config/rustdesk/RustDesk.toml")
    candidates += glob.glob("/home/*/.config/rustdesk/RustDesk2.toml")
    for path in candidates:
        if os.path.isfile(path):
            try:
                with open(path, "r", encoding="utf-8", errors="ignore") as f:
                    m = re.search(r"id\s*=\s*['\"]?(\d{6,12})['\"]?", f.read())
                    if m:
                        return m.group(1)
            except Exception:
                pass
    return ""


def get_hardware_summary() -> dict:
    host = socket.gethostname()
    user = get_active_user()
    os_name = "Linux"
    try:
        with open("/etc/os-release", "r", encoding="utf-8") as f:
            for line in f:
                if line.startswith("PRETTY_NAME="):
                    os_name = line.split("=", 1)[1].strip().strip('"')
                    break
    except Exception:
        pass

    cpu = "Unknown CPU"
    try:
        with open("/proc/cpuinfo", "r", encoding="utf-8") as f:
            for line in f:
                if line.startswith("model name"):
                    cpu = line.split(":", 1)[1].strip()
                    break
    except Exception:
        pass

    ram_gb = 0.0
    try:
        with open("/proc/meminfo", "r", encoding="utf-8") as f:
            for line in f:
                if line.startswith("MemTotal:"):
                    kb = int(line.split()[1])
                    ram_gb = round(kb / 1024 / 1024, 1)
                    break
    except Exception:
        pass

    disk_free_gb = 0.0
    disk_total_gb = 0.0
    try:
        st = os.statvfs("/")
        disk_total_gb = round((st.f_blocks * st.f_frsize) / (1024 ** 3), 1)
        disk_free_gb = round((st.f_bavail * st.f_frsize) / (1024 ** 3), 1)
    except Exception:
        pass

    return {
        "host": host,
        "user": user,
        "os": os_name,
        "platform": "linux",
        "cpu": cpu,
        "ram_gb": ram_gb,
        "disk_c": f"{disk_free_gb}/{disk_total_gb} GB",
        "admin": True,
        "version": VERSION,
    }


def http_req(url: str, method: str = "GET", data: bytes = None, headers: dict = None, timeout: int = 8) -> tuple:
    req = urllib.request.Request(url, data=data, method=method)
    if headers:
        for k, v in headers.items():
            req.add_header(k, v)
    with urllib.request.urlopen(req, timeout=timeout, context=SSL_CTX) as resp:
        return resp.status, resp.read().decode("utf-8", errors="replace")


def probe_best_gateway(gateways: list) -> tuple:
    best = gateways[0]
    best_ms = 999999.0
    for name, url in gateways:
        t0 = time.monotonic()
        try:
            code, _ = http_req(f"{url}/status", timeout=4)
            if code == 200:
                dt = (time.monotonic() - t0) * 1000.0
                if dt < best_ms:
                    best_ms = dt
                    best = (name, url)
        except Exception:
            pass
    return best


def send_rd_heartbeat(pin: str, host: str, user: str, rd_id: str, gw_name: str) -> bool:
    try:
        qs = urllib.parse.urlencode({
            "host": host,
            "user": user,
            "pin": pin,
            "v": VERSION,
            "rd_id": rd_id,
            "rd_server": "public",
            "platform": "linux",
            "gw": gw_name,
        })
        code, _ = http_req(f"{RD_PORTAL}/api/agent_heartbeat?{qs}", timeout=5)
        return code == 200
    except Exception:
        return False


def send_gateway_register(gw_url: str, gw_name: str, token: str, pin: str, rd_id: str) -> bool:
    if not token:
        return False
    try:
        payload = get_hardware_summary()
        payload["pin"] = pin
        payload["rustdesk_id"] = rd_id
        payload["gateway"] = gw_name
        body = json.dumps(payload).encode("utf-8")
        headers = {"Token": token, "Content-Type": "application/json; charset=utf-8"}
        code, _ = http_req(f"{gw_url}/register", method="POST", data=body, headers=headers, timeout=6)
        return code == 200
    except Exception:
        return False


def write_heartbeat_state(gw_name: str, rd_id: str, ok: bool) -> None:
    try:
        data = {
            "version": VERSION,
            "pid": os.getpid(),
            "gateway": gw_name,
            "rustdesk_id": rd_id,
            "ok": ok,
            "utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        }
        with open(STATE_FILE, "w", encoding="utf-8") as f:
            json.dump(data, f)
    except Exception:
        pass


def check_self_update() -> None:
    ver_urls = [
        f"{GH_RAW_BASE}/GIN-Agent/linux_version.txt",
        f"{RD_PORTAL}/downloads/linux/version.txt",
    ]
    remote_ver = ""
    for vu in ver_urls:
        try:
            code, body = http_req(vu, timeout=5)
            if code == 200 and re.match(r"^v\d{3}$", body.strip()):
                remote_ver = body.strip()
                break
        except Exception:
            pass
    if not remote_ver or remote_ver <= VERSION:
        return

    log(f"New Linux agent version detected: {remote_ver} (current {VERSION})")
    dl_urls = [
        f"{GH_RAW_BASE}/GIN-Agent/GIN-Agent_Linux_{remote_ver}.sh",
        f"{RD_PORTAL}/downloads/linux/GIN-Agent_Linux_{remote_ver}.sh",
    ]
    for du in dl_urls:
        try:
            tmp_sh = f"/tmp/GIN-Agent_Linux_{remote_ver}.sh"
            req = urllib.request.Request(du)
            with urllib.request.urlopen(req, timeout=20, context=SSL_CTX) as r:
                script_bytes = r.read()
            if len(script_bytes) > 2000 and b"GIN-Agent Linux" in script_bytes:
                with open(tmp_sh, "wb") as f:
                    f.write(script_bytes)
                os.chmod(tmp_sh, 0o755)
                subprocess.Popen(["/bin/bash", tmp_sh, "--silent"], start_new_session=True)
                return
        except Exception as e:
            log(f"Update download error ({du}): {e}")


def main() -> None:
    token, gateways = load_runtime_config()
    pin = get_pin()
    host = socket.gethostname()
    user = get_active_user()
    gw_name, gw_url = probe_best_gateway(gateways)
    rd_id = get_rustdesk_id()

    log(f"Starting GIN-Agent Linux {VERSION} | Host={host} | PIN={pin} | RD={rd_id} | GW={gw_name}")
    send_rd_heartbeat(pin, host, user, rd_id, gw_name)
    send_gateway_register(gw_url, gw_name, token, pin, rd_id)

    last_rd_hb = time.monotonic()
    last_gw_reg = time.monotonic()
    last_upd = time.monotonic()
    err_streak = 0

    while True:
        now = time.monotonic()
        if now - last_rd_hb >= 30:
            if not rd_id:
                rd_id = get_rustdesk_id()
            ok = send_rd_heartbeat(pin, host, user, rd_id, gw_name)
            write_heartbeat_state(gw_name, rd_id, ok)
            last_rd_hb = now

        if now - last_gw_reg >= 300:
            token, gateways = load_runtime_config()
            send_gateway_register(gw_url, gw_name, token, pin, rd_id)
            last_gw_reg = now

        if now - last_upd >= 3600:
            check_self_update()
            last_upd = now

        if not token:
            time.sleep(5)
            token, gateways = load_runtime_config()
            continue

        try:
            qs = urllib.parse.urlencode({"h": host, "pin": pin})
            headers = {
                "Token": token,
                "X-Host": host,
                "X-Pin": pin,
                "X-Version": VERSION,
            }
            code, raw = http_req(f"{gw_url}/poll?{qs}", headers=headers, timeout=15)
            err_streak = 0
            if code == 200 and raw.strip():
                cmd_obj = json.loads(raw)
                cmd_id = cmd_obj.get("id")
                cmd_str = cmd_obj.get("command", "")
                if cmd_id and cmd_str:
                    log(f"Executing cmd id={cmd_id}: {cmd_str[:120]}")
                    try:
                        proc = subprocess.run(
                            ["/bin/bash", "-c", cmd_str],
                            capture_output=True,
                            text=True,
                            timeout=150,
                        )
                        output = (proc.stdout or "") + (proc.stderr or "")
                        if not output.strip():
                            output = f"[exit_code={proc.returncode}]"
                    except subprocess.TimeoutExpired:
                        output = "ERROR: Command timed out after 150s"
                    except Exception as ex:
                        output = f"ERROR: {ex}"

                    res_body = json.dumps({"id": cmd_id, "output": output}).encode("utf-8")
                    res_headers = {"Token": token, "Content-Type": "application/json; charset=utf-8"}
                    http_req(f"{gw_url}/result", method="POST", data=res_body, headers=res_headers, timeout=15)
        except urllib.error.HTTPError as he:
            if he.code == 204:
                err_streak = 0
            else:
                err_streak += 1
        except Exception:
            err_streak += 1

        if err_streak >= 3:
            gw_name, gw_url = probe_best_gateway(gateways)
            log(f"Gateway failover -> {gw_name} ({gw_url})")
            err_streak = 0

        time.sleep(3)


if __name__ == "__main__":
    main()
EOF_PY
chmod 755 "${INSTALL_DIR}/gin_agent.py"

# Helper CLI command: gin-agent
cat > /usr/local/bin/gin-agent << 'EOF_CLI'
#!/usr/bin/env bash
case "${1:-status}" in
    status)
        systemctl status gin-agent --no-pager -l | head -n 18
        echo "---"
        cat /opt/gin-agent/state/heartbeat.json 2>/dev/null || true
        echo ""
        ;;
    pin) cat /opt/gin-agent/pin.txt 2>/dev/null ;;
    id) rustdesk --get-id 2>/dev/null ;;
    logs) tail -n 50 /opt/gin-agent/logs/agent.log 2>/dev/null ;;
    uninstall) curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/GIN-Agent_Linux.sh | sudo bash -s -- --uninstall ;;
    *) echo "Usage: gin-agent {status|pin|id|logs|uninstall}" ;;
esac
EOF_CLI
chmod 755 /usr/local/bin/gin-agent

# 6. Create and start systemd service
echo "[6/6] Registering systemd service (${SERVICE_NAME})..."
cat > "${SERVICE_FILE}" << EOF_SVC
[Unit]
Description=GIN-Agent Linux Remote Management Daemon (${VERSION})
After=network-online.target rustdesk.service
Wants=network-online.target

[Service]
Type=simple
User=root
WorkingDirectory=${INSTALL_DIR}
ExecStart=/usr/bin/python3 ${INSTALL_DIR}/gin_agent.py
Restart=always
RestartSec=5
StartLimitIntervalSec=0
StandardOutput=append:${INSTALL_DIR}/logs/service.log
StandardError=append:${INSTALL_DIR}/logs/service.log

[Install]
WantedBy=multi-user.target
EOF_SVC

systemctl daemon-reload
systemctl enable "${SERVICE_NAME}" >/dev/null 2>&1
systemctl restart "${SERVICE_NAME}"
sleep 2

RD_ID=""
if command -v rustdesk >/dev/null 2>&1; then
    RD_ID=$(rustdesk --get-id 2>/dev/null | tr -dc '0-9' || true)
fi
SVC_STATE=$(systemctl is-active "${SERVICE_NAME}" 2>/dev/null || echo "unknown")

echo ""
echo "============================================================"
echo "  GIN-Agent Linux ${VERSION} Installed & Running!"
echo "  OS:          ${OS_PRETTY}"
echo "  Host:        $(hostname)"
echo "  Service:     ${SVC_STATE}"
echo "  GIN-PIN:     ${GIN_PIN}"
echo "  RustDesk ID: ${RD_ID:-Pending}"
echo "  Portal:      ${RD_PORTAL_URL}"
echo "============================================================"
