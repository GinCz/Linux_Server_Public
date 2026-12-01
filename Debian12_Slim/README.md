# 🚀 Debian 12 (Bookworm) Slim & Fast Optimizer

Turn a clean **Debian 12 (Bookworm)** installation into an ultra-lightweight, hardened, high-performance server OS (**~35–45 MB RAM at idle**) in just **10 seconds**.

A complete replacement for slow, unstable DietPi setups without repackaging the standard Debian environment.

---

## ⚡ Advantages Over DietPi and Ubuntu 24

| Metric | Ubuntu 24.04 Server | Debian 12 (Base) | **Debian 12 + Slim Optimizer** | DietPi |
|:---|:---:|:---:|:---:|:---:|
| **Idle RAM** | ~200–280 MB | ~70–85 MB | **~35–45 MB** | ~35–50 MB |
| **Disk Usage** | ~4.5–6 GB | ~1.3–1.6 GB | **~0.9–1.1 GB** | ~1.0–1.2 GB |
| **Setup Time** | ~2 min | Instant | **+ 10 seconds (1 command)** | 20–35 minutes |
| **Compatibility** | High | 100% Reference | **100% Standard Debian** | Medium (custom menus) |
| **TCP Stack** | Cubic | Cubic | **TCP BBR (Accelerated)** | Menu-dependent |

---

## 🚀 Quick 1-Command Launch (SSH Root)

Run this command on a freshly installed Debian 12 server:

```bash
clear; apt-get update -qq && apt-get install -y -qq curl ca-certificates && bash <(curl -fsSL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Debian12_Slim/debian12_slim.sh)
```

---

## 🛠️ What the Optimizer Does:

1. **Virtual Console Optimization:** Disables unused `getty@tty2..tty6` (frees ~8–12 MB RAM).
2. **journald Log Limits:** Caps systemd journal to 30 MB on disk and 15 MB in memory with log compression (instead of unbounded growth).
3. **Disables Unnecessary Background Services:** Disables `multipathd`, update-check timers, and `motd-news`.
4. **Kernel & Network Tuning (Sysctl + TCP BBR):**
   * Enables the **TCP BBR** congestion control algorithm and `fq` scheduler (maximum network speed and low latency);
   * Optimizes `vm.swappiness = 10` and filesystem cache pressure `vm.vfs_cache_pressure = 50`;
   * Increases system file descriptor limits (`fs.file-max = 2097152`).
5. **Deep Disk Cleanup:** Cleans APT caches (`autoremove --purge`, `clean`), vacuums old system logs, and removes clutter from `/tmp/`.
6. **Diagnostic Report:** Displays current kernel status, TCP BBR, memory (`free -h`), disk (`df -h /`), and load (`uptime`).

---

## 📄 License & Author
* Author: **GinCz** ([Vladimir Bulantsev](https://github.com/GinCz))
* Repository: [GitHub: Linux_Server_Public](https://github.com/GinCz/Linux_Server_Public)
