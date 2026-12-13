# 🚀 Ubuntu 24.04 LTS Hardcore Slim & Performance Optimizer

Deep optimization and safe cleanup for servers running **Ubuntu 24.04 LTS**.

Reduces RAM usage from **~250–350 MB down to ~60–80 MB**, removes Canonical background bloat, frees gigabytes of disk space, and accelerates the network stack (TCP BBR).

> 🛡️ **100% SAFE FOR PRODUCTION SERVICES:**  
> Designed specifically for active servers and VPN nodes. It **never touches** and preserves full operation of:
> * **Xray / 3x-ui** (VPN core and control panel);
> * **Samba 4** (`smbd`, `nmbd`, permissions, and `/storage` shares);
> * **AdGuard Home** (DNS server and web UI);
> * **Uptime Kuma** (availability monitoring);
> * **Docker**, **SSH**, and **UFW** rules.

---

## 🚀 Quick 1-Command Launch (SSH Root)

Run this command on an Ubuntu 24.04 server:

```bash
clear; apt-get update -qq && apt-get install -y -qq curl ca-certificates && bash <(curl -fsSL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Ubuntu24_Slim/ubuntu24_slim.sh)
```

---

## 🛠️ What the Script Does:

1. **Protective Audit:** Automatically detects running production services (Xray, Samba, AdGuard, Uptime Kuma, Docker) and guarantees their integrity.
2. **Canonical Telemetry Removal:** Purges `apport`, `whoopsie`, `ubuntu-report`, `popularity-contest`, `landscape-common`.
3. **Snapd Cleanup:** If no user snap packages are installed, safely removes `snapd` and blocks its reinstallation (frees **150–200 MB RAM** and ~1–2 GB disk).
4. **Bloat Deactivation:** Disables `multipathd`, `udisks2`, `cloud-init` (after first boot), `apt-daily.timer`, `motd-news.timer`, and `getty@tty2..tty6`.
5. **Journal Cap:** Enforces a strict 30 MB on-disk limit for `systemd-journald` with compression (instead of gigabytes).
6. **Network & Kernel Tuning (TCP BBR):**
   * Enables high-speed **TCP BBR** congestion control and `fq` scheduler (improves VPN and Samba throughput, reduces latency);
   * Sets `swappiness = 10` and `vfs_cache_pressure = 50`;
   * Increases file descriptor limit (`fs.file-max = 2097152`) and socket backlog (`somaxconn = 65535`).
7. **Deep Cleanup:** Removes residual config packages, cleans APT caches, `/var/crash/`, `/tmp/`.
8. **Health Verification:** Tests and prints live status of all key services (Xray, Samba, AdGuard, Uptime Kuma, SSH, UFW).

---

## 📄 License & Author
* Author: **GinCz** ([Vladimir Bulantsev](https://github.com/GinCz))
* Repository: [GitHub: Linux_Server_Public](https://github.com/GinCz/Linux_Server_Public)
