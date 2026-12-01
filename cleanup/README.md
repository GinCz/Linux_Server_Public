# 🧹 Server Cleanup & Disk Optimizer

Deep disk cleanup and safe storage optimization for Linux servers (**Ubuntu 24.04 / 22.04**, **Debian 12**, **DietPi**).

---

## ⚡ Quick 1-Command Launch

```bash
clear; apt-get update -qq && apt-get install -y -qq curl ca-certificates && bash <(curl -fsSL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/scripts/server_cleanup.sh)
```

*(On servers with configured aliases, simply run: `cleanup`)*

---

## 🛡️ Safety & Protected Services

The script is **100% safe** for production servers, web nodes, and VPN hosts:
- 🔐 **VPN:** `x-ui`, `xray`, `amnezia`, `wireguard` — tunnels and traffic are never interrupted;
- 🗂️ **Samba:** `smbd`, `nmbd` — network drives and shares remain active;
- 🌐 **Web & DB:** `nginx`, `fastpanel2`, `mariadb`, `mysql`, `php*-fpm` — sessions and websites run with zero downtime;
- 🛡️ **DNS & Monitoring:** `AdGuardHome`, `uptime-kuma`, `cryptobot` (Docker);
- 🛡️ **Security:** `ssh`, `dropbear`, `crowdsec`, `fail2ban`, `ufw`.

---

## 🛠️ What Gets Cleaned:

1. **systemd-journald Logs:** compression and vacuum down to 30 MB / 2 days;
2. **APT Packages & Kernels:** `autoremove --purge`, `clean`, `autoclean`, removal of old kernel modules;
3. **Smart Swapfile:** shrinks oversized swapfile (from 3 GB to 1 GB) on compact VPS (<= 35 GB) while preserving `zram`;
4. **Canonical Telemetry:** removes `apport`, `whoopsie`, `ubuntu-report`, `popularity-contest`;
5. **Temporary Files & Logs:** `/tmp`, `/var/tmp`, `/var/crash`, rotated archives `*.gz`, `*.1`, `*.old` without touching active `.sock` sockets;
6. **Docker Cache:** `docker system prune -f --volumes` (if Docker is installed).
