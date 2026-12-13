# WORKLOG — Linux Server Automation

> Repository: [GinCz/Linux_Server_Public](https://github.com/GinCz/Linux_Server_Public)  
> Author: VladiMIR + AI  
> Format: reverse-chronological (newest session first)

---

## Session: 2026-12-11 — Fix `wp-plugins-release.yml` Idempotency (Existing Release Tag Collision)

**Environment:** GitHub Actions `.github/workflows/wp-plugins-release.yml` (`GinCz/Linux_Server_Public`)  
**Status:** ✅ Completed & Pushed

### Summary
- Diagnosed failed workflow run `#48590477013` (`cb7758c`): `gh release create wp-404-410-301-2026-11__1.34` exited with code 1 because the tag already existed on GitHub while `WordPress/Plugins/updates.json` was still behind (`2026-10__1.33`).
- Updated `.github/workflows/wp-plugins-release.yml`:
  - Checked `gh release view <tag>` before `gh release create`; if the release already exists, updates the ZIP asset via `gh release upload <tag> <archive> --clobber` instead of failing.
  - Guarded `git commit` with `git diff --cached --quiet` and added `git pull --rebase origin main` before `git push` to prevent race-condition push failures.
- Verified that [run #48673365191](https://github.com/GinCz/Linux_Server_Public/actions/runs/48673365191) succeeded through ZIP publication and the manifest push (`dec1bfd`). GitHub Releases confirms the `wp-seo-micro-2026-12__1.42.zip` asset, and `WordPress/Plugins/updates.json` lists that version and its download URL.

## Session: 2026-12-09 — Added Theme & Icon Preview Screenshots to `Linux/screenshots/`

**Environment:** GitHub repository `GinCz/Linux_Server_Public/Linux/screenshots/`  
**Status:** ✅ Completed & Pushed

### Summary
- Downloaded official preview screenshots for `Orchis-Dark`, `Orchis-Dark libadwaita`, `WhiteSur-dark` icons, and `WhiteSur-cursors` into `Linux/screenshots/`.
- Embedded all 4 screenshots directly in `Linux/README.md` for instant visual preview on GitHub.

## Session: 2026-12-09 — Desktop Beauty Suite Reorganized into `Linux/` + Universal `Ubuntu_Beauty.sh` (`v001`)

**Environment:** GitHub repository `GinCz/Linux_Server_Public/Linux/`  
**Status:** ✅ Completed & Pushed

### Summary
- Reorganized desktop beauty scripts into dedicated subdirectories under `Linux/`:
  - `Linux/Ubuntu_Beauty/Ubuntu_Beauty.sh` (`v001`): Universal modern GNOME edition for Ubuntu Desktop 20.04/22.04/24.04+, Debian GNOME, Pop!_OS, and Zorin OS (`Orchis-Dark` with `libadwaita`/GTK4 `-l`, `WhiteSur-dark`, `WhiteSur-cursors`, `oxygen-sounds`, and smart `--reset` for `Yaru`/`ZorinBlue-Dark`/`Adwaita`).
  - `Linux/Mint_Beauty/Mint_Beauty.sh` (`v001`): Legacy & Linux Mint 19–22 edition (Cinnamon/MATE/XFCE, `sassc 3.4.8` fallback, `/proc/<pid>/environ` DBUS fallback).
  - `Linux/Zorin_Beauty/Zorin_Beauty.sh` (`v001`): Zorin OS 16/17 edition.
- Created `README.md` documentation in `Linux/`, `Linux/Ubuntu_Beauty/`, `Linux/Mint_Beauty/`, `Linux/Zorin_Beauty/`, and linked `Linux/` in root `README.md`.

## Session: 2026-12-09 — GIN-Mint-Beauty v001 (Linux Mint 19+ 3D Theme, Icons, Cursors & Oxygen Sounds)

**Environment:** GitHub repository `GinCz/Linux_Server_Public/Mint_Beauty.sh`  
**Status:** ✅ Completed & Pushed

### Summary
- Created `Mint_Beauty.sh` (`v001`) modeled after `Zorin_Beauty.sh`, tailored for **Linux Mint 19 (Ubuntu 18.04 Bionic)** and newer Mint releases (20/21/22) across **Cinnamon**, **MATE**, and **XFCE**.
- Added automatic DE detection (`cinnamon`, `mate`, `xfce`) and `/proc/<pid>/environ` `DBUS_SESSION_BUS_ADDRESS` fallback for Mint 19 / SSH sessions.
- Added fallback for older `sassc` (3.4.8 on Mint 19) so `Orchis-Dark` installs cleanly with pre-built CSS if `--tweaks macos` SCSS compilation fails, plus `gtk2-engines-murrine` and `libcanberra-gtk-module`/`libcanberra-gtk3-module`.
- Configured `WhiteSur-dark` icons, `WhiteSur-cursors` (including `/usr/share/icons/default/index.theme`), `rgba`/`slight` font smoothing, `oxygen-sounds` theme, and `--reset` restore support.

## Session: 2026-09-21  Cluster Monitor (stat_all.sh v14.0) OS Column, Windows Node Support & Unicode Layout Optimization

**Environment:** Server DE-222 (`[DE-MASTER-NODE]`), GitHub repository `GinCz/Linux_Server_Public/monitoring/stat_all.sh`, `/etc/stat_all/servers.conf`  
**Status:** ? Completed & Deployed

### Goal

1. Add a 3rd column `OS` (between `IP ADDRESS` and `SMB`) displaying the operating system version (`Ubuntu_24`, `Ubuntu_22`, `Debian_12`, `Windows_10`).
2. Add support for monitoring Windows servers (`Amazon_Win_67` at `[AWS-WIN-NODE]` and `retired-AWS-node` at `[AWS-PROD-NODE]`) without SSH dependency.
3. Optimize background polling execution time for offline or non-SSH servers.
4. Eliminate terminal unicode encoding corruption (`[?????]`) and line wrapping issues across PuTTY, Windows SSH, and RDP terminals.
5. Apply custom compact column layout with exact user-requested spacing and 5-star graphical indicator bars (`?`/`?`).

### Key Issues & Solutions (What Was Learned & Solved)

1. **Terminal Unicode Encoding Corruption (`[?????]`):**
   - **Problem:** In SSH client sessions without default UTF-8 locale (e.g., standard PuTTY / Windows SSH), multi-byte UTF-8 star glyphs (`?` U+2605 / `?` U+2606) broke into `[?????]` or `?`.
   - **Solution:** Added explicit UTF-8 exports (`export LC_ALL=C.UTF-8`, `export LANG=C.UTF-8`) in both script header and worker subshells. Defined stars using raw UTF-8 byte sequences (`STAR_FILLED=$(printf '\xe2\x98\x85')`, `STAR_EMPTY=$(printf '\xe2\x98\x86')`), allowing bash to output raw UTF-8 streams directly to stdout without locale conversion errors.

2. **First-Load Timeout Delay on Windows Nodes:**
   - **Problem:** Initial script execution hung for 710 seconds because offline or non-SSH Windows hosts (`Amazon_Win_67` / `retired-AWS-node`) hit default SSH and netcat connection timeouts, stalling the main subshell `wait`.
   - **Solution:** Tightened SSH and probing timeouts to 1 second (`-o ConnectTimeout=1 -o ServerAliveInterval=1`, `nc -z -w 1`). If port 22 is closed/filtered, fallback to probing SMB (port 445) and RDP (port 3389) via `nc -z -w 1` and ICMP ping. If SMB port 445 is open, SMB status is set to `ON` (green) and OS is reported as `Windows_10`. Total refresh time dropped to under 1.5s.

3. **Double Percentage Text Artifacts:**
   - **Problem:** When helper function `draw_stars_10` included percentage text inside its return string, calling it inside `printf "%b %3d%%"` duplicated the percentage output (`41% ... 41%`).
   - **Solution:** Refactored `draw_stars_5` to output ONLY the star bracket string `[?????]`, leaving text value formatting to the parent `printf`.

4. **113-Character Compact Grid Layout (v14.0):**
   - **Column Structure & Exact Spacing:**
     - `SERVER NAME` (15) ? 2 spaces ? `IP ADDRESS` (15) ? 3 spaces ? `OS` (10) ? 3 spaces ? `SMB` (3) ? 3 spaces ? `Xray` (5) ? 2 spaces ? `CPU` (7) ? 3 spaces ? `RAM` (17) ? 3 spaces ? `DISK (GB)` (20).
   - **CPU:** 5-star bar ONLY (`[?????]`), no percentage text.
   - **RAM:** 5-star bar + RAM used/total (`[?????] 4.0G/7.7G`), no percentage text.
   - **DISK (GB):** 5-star bar + GB used/total + percentage (`[?????] 231/246 93%`), without `G` unit suffixes and without parentheses.
   - **Result:** Total line width reduced from 147 chars down to **113 characters**, eliminating line wrapping on standard terminal screens.

### Delivered

1. Updated `/root/Linux_Server_Public/monitoring/stat_all.sh` and `/usr/local/bin/stat_all.sh` on DE-222.
2. Updated `/etc/stat_all/servers.conf` and `~/.config/stat_all/servers.conf` on DE-222 with 3-part entries (`NAME:IP:CONFIG_OS`).
3. Committed and pushed changes to GitHub repository `GinCz/Linux_Server_Public`.

---
## Session: 2026-09-21  Cluster Monitor (stat_all.sh v14.0) OS Column, Windows Node Support & Unicode Layout Optimization

**Environment:** Server DE-222 ([DE-MASTER-NODE]), GitHub repository GinCz/Linux_Server_Public/monitoring/stat_all.sh, /etc/stat_all/servers.conf  
**Status:** ? Completed & Deployed

### Goal

1. Add a 3rd column OS (between IP ADDRESS and SMB) displaying the operating system version (Ubuntu_24, Ubuntu_22, Debian_12, Windows_10).
2. Add support for monitoring Windows servers (Amazon_Win_67 at [AWS-WIN-NODE] and retired-AWS-node at [AWS-PROD-NODE]) without SSH dependency.
3. Optimize background polling execution time for offline or non-SSH servers.
4. Eliminate terminal unicode encoding corruption ([?????]) and line wrapping issues across PuTTY, Windows SSH, and RDP terminals.
5. Apply custom compact column layout with exact user-requested spacing and 5-star graphical indicator bars (?/?).

### Key Issues & Solutions (What Was Learned & Solved)

1. **Terminal Unicode Encoding Corruption ([?????]):**
   - **Problem:** In SSH client sessions without default UTF-8 locale (e.g., standard PuTTY / Windows SSH), multi-byte UTF-8 star glyphs (? U+2605 / ? U+2606) broke into [?????] or ?.
   - **Solution:** Added explicit UTF-8 exports (export LC_ALL=C.UTF-8, export LANG=C.UTF-8) in both script header and worker subshells. Defined stars using raw UTF-8 byte sequences (STAR_FILLED=, STAR_EMPTY=), allowing bash to output raw UTF-8 streams directly to stdout without locale conversion errors.

2. **First-Load Timeout Delay on Windows Nodes:**
   - **Problem:** Initial script execution hung for 710 seconds because offline or non-SSH Windows hosts (Amazon_Win_67 / retired-AWS-node) hit default SSH and netcat connection timeouts, stalling the main subshell wait.
   - **Solution:** Tightened SSH and probing timeouts to 1 second (-o ConnectTimeout=1 -o ServerAliveInterval=1, 
c -z -w 1). If port 22 is closed/filtered, fallback to probing SMB (port 445) and RDP (port 3389) via 
c -z -w 1 and ICMP ping. If SMB port 445 is open, SMB status is set to ON (green) and OS is reported as Windows_10. Total refresh time dropped to under 1.5s.

3. **Double Percentage Text Artifacts:**
   - **Problem:** When helper function draw_stars_10 included percentage text inside its return string, calling it inside printf "%b %3d%%" duplicated the percentage output (41% ... 41%).
   - **Solution:** Refactored draw_stars_5 to output ONLY the star bracket string [?????], leaving text value formatting to the parent printf.

4. **113-Character Compact Grid Layout (v14.0):**
   - **Column Structure & Exact Spacing:**
     - SERVER NAME (15) ? 2 spaces ? IP ADDRESS (15) ? 3 spaces ? OS (10) ? 3 spaces ? SMB (3) ? 3 spaces ? Xray (5) ? 2 spaces ? CPU (7) ? 3 spaces ? RAM (17) ? 3 spaces ? DISK (GB) (20).
   - **CPU:** 5-star bar ONLY ([?????]), no percentage text.
   - **RAM:** 5-star bar + RAM used/total ([?????] 4.0G/7.7G), no percentage text.
   - **DISK (GB):** 5-star bar + GB used/total + percentage ([?????] 231/246 93%), without G unit suffixes and without parentheses.
   - **Result:** Total line width reduced from 147 chars down to **113 characters**, eliminating line wrapping on standard terminal screens.

### Delivered

1. Updated /root/Linux_Server_Public/monitoring/stat_all.sh and /usr/local/bin/stat_all.sh on DE-222.
2. Updated /etc/stat_all/servers.conf and ~/.config/stat_all/servers.conf on DE-222 with 3-part entries (NAME:IP:CONFIG_OS).
3. Committed and pushed changes to GitHub repository GinCz/Linux_Server_Public.

---
## Session: 2026-09-20 — WP Bulk Delete Clean Plugin (Ad-Free, Batch AJAX Deletion)

**Environment:** GitHub repository `GinCz/Linux_Server_Public/WordPress/Plugins/wp-bulk-delete-clean`  
**Status:** ✅ Completed

### Goal

Develop a high-speed, 100% ad-free replacement for commercial bulk deletion plugins ("WP Bulk Delete") to bulk delete Posts, Pages, WooCommerce Products, and Custom Post Types by date, status, or taxonomies without server timeouts or memory limits.

### Delivered

1. Created `wp-bulk-delete-clean` plugin (`wp-bulk-delete-clean.php`, `README.md`, `CHANGELOG.md`, `index.php`).
2. Implemented chunked AJAX batch processing with selectable batch sizes (50 to 500) and throttle delay to eliminate server timeouts and memory exhaustion on heavy sites.
3. Implemented full date filters: older/newer than X days, created before/after specific dates, exact date ranges, and publication vs modification dates.
4. Added taxonomy/category support with dynamic frontend AJAX loading for any post type.
5. Added safe Trash vs permanent wipe modes, optional cleanup of attached media/images, preview/calculate count button, pause/resume/stop controls, and real-time live console log.
6. Integrated with shared `vladimir-ai-updater.php` and `vladimir-ai-i18n.php` (8 languages: EN, RU, CS, DE, IT, ES, FR, PL).
7. Registered plugin in `WordPress/Plugins/updates.json` and catalog in `WordPress/README.md`.

---

## Session: 2026-09-05 — RU Block TCP Reachability Monitor

**Scope:** New public `ru-block/` module. No production server deployment or configuration changes.

### Delivered

- Added a standalone Python 3.8+ monitor with interactive input and local multi-target JSON configuration.
- Added an HTTPS Bash launcher that verifies the downloaded monitor SHA-256 and removes its temporary directory on exit.
- Discover current Check-Host nodes; select distinct Russian and foreign ASNs; compare target TCP connections with an independent control endpoint.
- Treat missing nodes, API errors and pending results as missing evidence. Report suspected restrictions, individual-network failures and inconclusive results without claiming national or VPN-level blocking.
- Added foreground repeat mode, three-cycle status hysteresis, private local JSON reports, bounded rotating history and Linux process locking.
- Added an optional bounded local probe command interface; protocol-specific VPN adapters are not bundled.
- Documented SSH launch, public IP disclosure, UDP limitations, architecture, status meanings, future extensions and operating boundaries. Added the module to the repository catalog.

### Validation

- 17 offline regression tests passed: malformed/private addresses and ports, missing results, independent ASN coverage, failed controls, API rejection/outage, polling, status transitions/recovery and local probe failures.
- Bash syntax and `git diff --check` passed.
- Live Check-Host catalog discovery succeeded. A TCP measurement to the resolved public `example.com` control address succeeded from one Russian ASN and three foreign ASNs; the other selected Russian node returned no data and was correctly not counted as a failure or success.
- Linux end-to-end launch and OS locking were not exercised: the development host is Windows without an installed WSL distribution. No private VPN address, profile or credential was used in the live test.

---

## Session: 2026-09-05 — WordPress 404 Handler Consolidation

**Environment:** GitHub repository `GinCz/Linux_Server_Public`; 62 WordPress sites on servers 222-DE-NetCup (40) and 109-RU-FirstVDS (22)
**Status:** ✅ Completed

### Goal

Remove the obsolete hidden Must-Use 301 redirect implementation and retain one visible, standard WordPress plugin: `404-410-301`.

### What was changed

1. Removed the obsolete `WordPress/mu-redirect-404/` directory, including its PHP source, README, and ZIP archive.
2. Updated `WordPress/README.md` from seven to six current modules.
3. Replaced the stale `404-301` catalog entry with `404-410-301` and its current behavior: a real HTTP 404 for indexing plus a five-second visitor redirect.
4. Removed the obsolete Must-Use installation option so the documentation now matches the supported visible-plugin deployment.

### Deployment and verification record

- Replaced a damaged deployed copy of `404-410-301.php` on all 62 sites. The damaged copy lacked quotes around the `template_redirect` hook and could not be activated.
- Activated the corrected GitHub version on all 62 sites. The deployed source hashes matched the repository source for all six current micro-plugins.
- Confirmed no legacy 404 redirect directories, MU-plugin files, or theme `functions.php` implementations matching the former 301 handler remained on either server.
- External 404 checks passed on 61 sites: each returned HTTP 404, contained the `HTTP 404 NOT FOUND` marker, and returned no immediate redirect location.
- `prodvig-saita.ru` returned HTTP 503 for both its homepage and test 404 URL. The new plugin is active there; the 503 is a separate site/backend availability issue.

---

## Session: 2026-08-25 — Hardcore Disk Cleanup & Swap Optimization (`server_cleanup.sh`)

**Environment:** All Linux & Ubuntu 24.04 VPN / Master Nodes (4Ton-237, DE-222, RU-109, etc.)  
**Status:** ✅ Completed

### Goal
Upgrade the global `cleanup` utility (`scripts/server_cleanup.sh`, `cleanup/server_cleanup.sh`, and `Ubuntu24_Slim/ubuntu24_slim.sh`) for aggressive disk recovery while providing 100% strict preservation for critical background services: **AdGuard Home, Xray VPN (x-ui/xray), Samba (smbd/nmbd), Uptime Kuma monitoring, and SSH/CrowdSec**.

### What was done
1. **Intelligent Swapfile Optimization:**
   - Implemented automated detection and downsizing of oversized `/swapfile` (reducing from 3 GB to 1 GB), recovering **2+ GB** of pure root disk space on small VPS nodes while keeping `zram0` active.
2. **Aggressive System Pruning:**
   - Automated removal of Canonical bloatware & telemetry (`apport`, `whoopsie`, `ubuntu-report`, `popularity-contest`, `landscape-common`).
   - Journal vacuuming with rotation down to 30 MB / 2 days.
   - Purged unused Linux kernels, APT cache, rotated archive logs (`*.gz`, `*.1`, `*.old`), and temporary files (`/tmp`, `/var/tmp`, `/var/crash`).
   - Cleaned up unused snapd dependencies where no custom snaps are present.
3. **Protected Service Health Guard:**
   - Added automated status validation ensuring Xray VPN, Samba, AdGuard Home, Uptime Kuma, and SSH remain active and intact after cleanup.
4. **Synchronized Global Repositories:**
   - Updated `scripts/server_cleanup.sh`, `cleanup/server_cleanup.sh`, and `Ubuntu24_Slim/ubuntu24_slim.sh` for 1-click execution via terminal alias `cleanup`.

---

## Session: 2026-08-23 — Oracle Cloud Always Free Infrastructure & DietPi Live Installer

**Environment:** Oracle Cloud Infrastructure & Public Linux VPS  
**Status:** ✅ Completed

### Goal
Document the complete Oracle Cloud Always Free infrastructure (4 ARM OCPU / 24 GB RAM + 2 AMD Micro), publish a step-by-step 0.00 € / month hardening checklist, and deploy a universal in-RAM 1-click live installer for 350 MB pure DietPi OS.

### What was done
1. **Created `Oracle_Cloud/` Module:**
   - Authored `Oracle_Cloud/README.md` with complete service catalogs, storage quotas (200 GB NVMe), networking (2 public IPv4s, /64 IPv6, 10 TB egress), and 7-step zero-cost hardening checklist.
   - Documented Pay-As-You-Go upgrade strategy for lifetime immunity against Idle Instance Reclamation.
2. **Built Universal In-RAM DietPi Live Installer (`Oracle_Cloud/dietpi_installer.sh`):**
   - Implemented auto-detection for ARM64 (Ampere A1) and x86_64 architectures.
   - Configured official download CDN mirror (`dietpi.com`) without private network share dependencies.
   - Added in-RAM buffering in `/dev/shm`, preservation of `/root/.ssh/authorized_keys`, direct disk block writing, and kernel hardware instant reboot via SysRq.
3. **Authored Step-by-Step Manual (`Oracle_Cloud/DIETPI_INSTALLATION_GUIDE.md`):**
   - Detailed base Debian 12 deployment, 1-line execution, and post-installation tuning.
4. **Updated Master Repository Index (`README.md`):**
   - Linked new module in Quick Start and repository structure.

---

## Session: 2026-08-17 — Global MOTD Standardization & ClamAV Deployment

**Environment:** Server 222 (Master), Server 109, and 10 VPN Nodes  
**Status:** ✅ Completed

### Goal
Standardize MOTD banners, clean up deprecated scripts across all servers, fix missing aliases, and deploy ClamAV to all VPN nodes from a single control point.

### What was done
1. **Global Repo Cleanup:** Purged dozens of redundant/legacy scripts. Centralized aliases into `apply_aliases.sh`.
2. **MOTD Standardization:** 
   - Enforced a strict 90-character width for all server MOTDs.
   - Suppressed SSH spam with `clear` and added `_MOTD_LOADED` guard.
   - Removed `Samba` block from VPN MOTDs (ubiquitous service, unneeded in header).
3. **Alias Restoration:** Restored `banlist` alias (`cscli decisions list`) that was dropped during cleanup.
4. **ClamAV Global Deployment:**
   - Ran `install_clamav_standalone.sh` from Server 222 across all VPN servers.
   - **Fix:** Modified `install_clamav_standalone.sh` to copy and wrap `scan_clamav.sh` instead of writing an inline script. This restores the interactive menu (1: Install, 2: Run, 3: View Log) when the user runs `antivir`.


## Session: 2026-07-31 — backup_to_smb.sh full-day development

**Environment:** CloudStack KVM hypervisor, VNC console (~800×600 or 1024×768),
Ubuntu-based Live system, Windows Server 2016 on `/dev/sda`  
**SMB share:** `//s.gincz.com/soft/ISO`  
**Final version:** `v.2026.07.31i`

---

### Goal

Build a fully interactive, single-script bare-metal backup & restore tool that:
- Runs entirely from a **curl one-liner** on a booted Live/recovery system
- Creates **Clonezilla-compatible disk images** compressed with pigz and stored on SMB
- Supports **restore** and **delete** of existing images from the same menu
- Requires **no local storage** — all I/O goes directly to the network share
- Displays clearly in a **VNC console** (small resolution, no GUI)

---

### Timeline & Problems Solved

#### 1. Initial version — v.2026.07.31

**What was built:**
- Complete pipeline: auto-install deps → set timezone → mount SMB → clean Windows temps
  → Clonezilla `savedisk` → post-backup summary
- RESTORE mode: scan SMB for backup folders, numbered list, `YES` confirmation, `ocs-sr restoredisk`
- Trap-based cleanup on exit, Ctrl+C, error — unmounts all NTFS temp mounts and SMB
- Optional SSH root password change at startup

**Tools used:** `clonezilla`, `partclone`, `pigz`, `ntfs-3g`, `cifs-utils`, `ocs-sr`

---

#### 2. v.2026.07.31b — Windows Temp Cleanup Improvements

**Problem:** Original version removed only `pagefile.sys`. Actual Windows C: partition
was 9.3 GB used — after cleanup it dropped significantly, improving compression ratio.

**Solution:** Added 10-category Windows cleanup:
- `pagefile.sys`, `hiberfil.sys`, `swapfile.sys`
- `Windows\Temp`, `Windows\Prefetch`, `Windows\Logs`, `Windows\Minidump`
- `Windows\SoftwareDistribution\Download`, `PostRebootEventCache.V2`
- `Users\*\AppData\Local\Temp`
- `$Recycle.Bin` on every NTFS partition

Added per-item freed-size counter, total freed summary, SMB space before/after.

---

#### 3. v.2026.07.31c — Two Critical Bug Fixes

**Bug 1 — arithmetic crash in `clean_item()`:**
```
arithmetic syntax error: operand expected
```
Root cause: `FREED=$(clean_item ...)` was capturing both the byte count *and* the
`ok()`/`warn()` human-readable messages printed inside the function.
Fix: redirect all `ok`/`warn` calls inside `clean_item()` to stderr with `>&2`,
so the subshell output contains only the raw number.

**Bug 2 — `$Recycle.Bin` bash variable expansion:**
```bash
# broken — bash expands $R as empty variable:
RECYCLE_PATH="${TMP_MOUNT}/$Recycle.Bin"
# fixed — single-quoted literal:
RECYCLE_PATH="${TMP_MOUNT}"/'$Recycle.Bin'
```

**Also removed:** SSH root password change step — redundant when already connected via SSH.

---

#### 4. v.2026.07.31d — Banner Fix (VNC Display)

**Problem:** Multi-line ASCII-art banner was misaligned in KVM VNC console due to
console font proportions. Characters that form box-drawing art displayed as solid
blocks or uneven widths.

**Solution:** Replaced with plain-text single-line header:
```
BACKUP/SMB  |  Clonezilla+Partclone  |  v.2026.07.31h  |  github.com/GinCz
```

---

#### 5. v.2026.07.31e & v.2026.07.31f — Restore/Delete Flow Redesign

**User request:** Add ability to **delete** backups from SMB share directly from
the script, without needing to manually connect to the share.

**v.2026.07.31e:** Added a pre-selection submenu (`[1] RESTORE / [2] DELETE / [0] Back`).

**v.2026.07.31f:** Moved the submenu to *after* backup selection:
1. Numbered backup list with size and date
2. Select backup number
3. `[1] RESTORE` — full Clonezilla restore to `/dev/sda` with `YES` confirmation
4. `[2] DELETE` — `rm -rf` with size confirmation, freed space reported

**First successful DELETE test:**
- Deleted: `WinServer2016_Backup_20260731_1329` (6.4 GB)
- SMB free after: **138 GB**
- Status: ✅ Clean, no errors

---

#### 6. v.2026.07.31g — New Top-Level Flow

**User request:** Remove the initial `[1] BACKUP / [2] RESTORE` mode selector.
Instead, credentials should be asked *first*, then the backup list appears
immediately after mount, and the user picks an image and gets `[1] Restore / [2] Delete`.
New backup is accessible from the same screen.

**New 4-step flow:**
```
STEP 1/4  Timezone & Console
STEP 2/4  SMB Credentials  ← moved to top
STEP 3/4  Install deps + Mount SMB
STEP 4/4  Backup list → select → [1] Restore / [2] Delete / [0] New Backup
```

---

#### 7. v.2026.07.31h — Compact Output + Aggressive Resolution Fix

**Problem 1 — Console still showing at 800×600:**  
Previous attempts (`fbset`, `printf '\033[8;48;128t'`) were not enough on the
CloudStack KVM VNC console. The terminal window remained visually small.

**Solution:** Applied 7 resolution methods in sequence:
| # | Method | Effect |
|---|--------|--------|
| 1 | `fbset -g 1024 768 1024 768 32` | Framebuffer geometry |
| 2 | `/sys/class/graphics/fb*/virtual_size` | Kernel sysfs fb size |
| 3 | `setterm --resize` | VT kernel resize |
| 4 | `xrandr -s 1024x768` | X11 (if running) |
| 5 | `stty cols 128 rows 48` | TTY columns/rows |
| 6 | `printf '\033[8;48;128t'` | ANSI xterm escape |
| 7 | `mode2` | SVGAlib fallback |

**Problem 2 — Too many blank lines, content doesn't fit on screen:**  
With 800×600 resolution (~25–30 visible rows), the existing blank `echo` lines
between sections caused important information to scroll off screen.

**Solution:** Removed all blank `echo ""` lines. Collapsed multi-line status outputs
to single lines:
```bash
# Before (3 lines):
echo "SMB Share Disk Space"
echo "Total: ..."
echo "Used: ..."

# After (1 line):
ok "SMB mounted.  Total:247G  Used:117G  Free:131G"
```

---

#### 8. v.2026.07.31i — Separator Width & Menu Cleanup

**Problem:** The 90-character `=` separator lines were wrapping in some terminal
widths, causing double-line visual artifacts.

**Fix:** Counted separator to exactly **90 chars** — fits safely in any 90+ column terminal.

**User request:** Replace `[B]` (letter) with `[0]` (number) for new backup;
remove the `Exit` option entirely — Ctrl+C handles abort.

```
# Before:
[B] New backup  ||  [0] Exit

# After:
[0] Create new BACKUP
```

---

### Final Script State (v.2026.07.31i)

**File:** [`scripts/backup_to_smb.sh`](https://github.com/GinCz/Linux_Server_Public/blob/main/scripts/backup_to_smb.sh)

**Run command:**
```bash
export LANG=C LC_ALL=C TERM=xterm-256color
curl -fsSL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/scripts/backup_to_smb.sh \
  -o /tmp/backup_to_smb.sh && bash /tmp/backup_to_smb.sh
```

**Complete flow:**
```
[Banner: 2-line header with version]
STEP 1/4  Timezone set to Europe/Prague; 7-method resolution enforcement
STEP 2/4  SMB Username + Password prompt
STEP 3/4  apt-get install clonezilla cifs-utils pigz ntfs-3g
          mount //s.gincz.com/soft/ISO → /home/partimag
          Show: SMB Total/Used/Free in one line
STEP 4/4  Scan SMB for Clonezilla backup folders (blkid.list detection)
          If backups exist → numbered list with size and date
          Prompt: [1-N] select backup  ||  [0] new backup
          If backup selected → [1] RESTORE  /  [2] DELETE
            [1] RESTORE: WARNING banner → YES confirm → ocs-sr restoredisk
            [2] DELETE:  name+size confirmation → YES confirm → rm -rf → freed size
          If [0] → NTFS scan → Windows temp cleanup → Clonezilla savedisk
[EXIT TRAP] sync → umount all NTFS mounts → umount SMB → clean exit message
```

**Key technical choices:**
- `ocs-sr savedisk` with `-z1p` (pigz parallel gzip), `-i 4000` (4 GB chunks), `-j2`
- `find -maxdepth 2 -name blkid.list` for reliable Clonezilla folder detection
- `set -euo pipefail` — strict error handling
- `trap cleanup EXIT` — guaranteed unmount on any exit path
- All separator lines exactly 90 chars wide
- Colors: `GREEN`=OK, `YELLOW`=warn/sep, `RED`=error/danger, `CYAN`=step headers

---

### Backup Results — 2026-07-31

| # | Name | Size | Time | Status |
|---|------|------|------|--------|
| 1 | `WinServer2016_Backup_20260731_1329` | 6.4 GB | 15:31:57 | 🗑️ Deleted (test) |
| 2 | `WinServer2016_Backup_20260731_1605` | 6.1 GB | 16:07:36 | ✅ Kept |

- Disk: `/dev/sda` 100G — sda1 (500M), sda2 (39.7G WinServ2016), sda3 (59.8G DATA)
- Windows used: ~9.3 GB → after cleanup significantly less → compressed to **6.1 GB**
- SMB free after session: **138 GB** of 247 GB total
# 2026-09-10 — WP Test Email Micro prepared for detailing-alex.eu (DE-222)

## Scope

- Alert source: `detailing-alex.eu` on DE-222 (`xxx.xxx.xxx.222`).
- Replaced-plugin candidate: inactive third-party `wp-test-email` v1.1.9.
- Canonical source location: `WordPress/wp-test-email-micro/` in this public repository only.
- Private `Secret_Privat/WordPress/` was inspected and contains no plugin source copy, so no public/private duplicate was created.

## Evidence and rationale

- WP-CLI reports `wp-test-email` as `inactive`, version `1.1.9`, update state `version higher than expected`; no update or downgrade should be forced.
- The third-party source creates a `test_email_logs` database table and hooks every outgoing `phpmailer` instance to store recipient, subject, and body. This is unnecessary storage and request overhead for a manual mail test.
- `wp-test-email-micro` provides only the required administrator action: a nonce-protected Tools page that calls `wp_mail()` for a user-selected recipient. It has no activation hook, database table, mail logging, public hook, or external dependency.

## Deployment and verification

- Deployed on `2026-09-10`: uploaded the release archive, checked it with `unzip -t`, and ran `php -l` on the server before activation.
- Activated `wp-test-email-micro` v`2026.09.10` as the site owner `alex_detailing` through WP-CLI.
- Backed up the old `wp-test-email` directory and the pre-change `wp-config.php` to a private server backup directory before removing the old plugin from the live plugins directory.
- The old `test_email_logs` database table was deliberately left untouched; no database cleanup was performed.
- Removed four duplicate `DISALLOW_FILE_EDIT` declarations from `wp-config.php`, preserved its ownership and mode, and validated the rewritten file with `php -l`.
- Post-deployment WP-CLI confirms `wp-test-email-micro` is active at `2026.09.10`, `wp-test-email` is absent, and there is exactly one `DISALLOW_FILE_EDIT` declaration.
- External HTTPS probe of `https://detailing-alex.eu/` returned `200 OK`.
- No test message was sent during deployment because no recipient address was supplied. The administrator can send one intentionally through **Tools → Test Email**.
# 2026-09-11 — Canonical WordPress micro-plugins: safe taxonomy HTML, 5-digit SKU, and editor controls

## Scope

- Added `WordPress/wp-allow-html-cats/`: safe formatting HTML for taxonomy descriptions.
- Added `WordPress/wp-auto-sku/`: automatic unused five-digit numeric WooCommerce SKUs and an intentional full-store regeneration action.
- Enhanced `WordPress/classic-editor/`: native TinyMCE controls for format selection, clear formatting, paste as text, tables, horizontal line, quote, special characters, undo, and redo.
- Updated the WordPress catalog to make source directory plus README the canonical distribution format. No new ZIP release archive was created.

## Security and behavior decisions

- Rejected the prior two-line HTML prototype because it removed KSES entirely. The canonical module uses the WordPress post HTML allow-list and retains XSS filtering.
- Rejected the prior TinyMCE prototype because `extended_valid_elements = *[*]` permits arbitrary HTML attributes. The canonical editor enhancement uses only native toolbar controls.
- SKU regeneration is deliberately administrator-only, nonce-protected, browser-confirmed, and documented as destructive to existing product SKU values. It does not modify variation SKUs.
- No site deployment, database change, plugin activation, or server configuration change occurred in this repository task.

## Verification

- PHP syntax was checked with the production Linux PHP interpreter via standard input; no file was written to the server.
- `git diff --check` was run before commit.
# 2026-09-11 — detailing-alex.eu: deploy safe taxonomy HTML, five-digit SKU, and editor upgrade

## Deployment

- Site: `detailing-alex.eu` on DE-222 (`xxx.xxx.xxx.222`), site owner `alex_detailing`.
- Replaced the active `wp-classic-editor-light/classic-editor.php` with canonical `classic-editor` v`2026.09.11` after creating a private server backup of the complete former plugin directory.
- Installed and activated `wp-allow-html-cats` v`2026.09.11`.
- Installed `wp-auto-sku` v`2026.09.11` but intentionally left it inactive: WooCommerce is absent, so an SKU generator has no product post type or safe activation target.
- `tinymce-advanced` was intentionally left active for visual comparison. It must not be removed until the site owner confirms that the updated native editor controls cover the required workflow.

## Verification

- Each incoming PHP file passed `php -l` before copying into the live plugin directory.
- SHA-256 values of all three deployed PHP files match the canonical GitHub source.
- WP-CLI confirms `wp-classic-editor-light` active at `2026.09.11`, `wp-allow-html-cats` active at `2026.09.11`, and `wp-auto-sku` installed/inactive at `2026.09.11`.
- Public `https://detailing-alex.eu/` returned `HTTP 200 OK` after deployment.
- No SKU, product, taxonomy description, database schema, WordPress configuration, or service setting was changed by the deployment.
# 2026-09-11 — Rename WooCommerce SKU plugin and retain Advanced Editor Tools

- Renamed the displayed plugin title from **WP Auto SKU 5 Digits (VladiMIR+AI)** to **WP WooCommerce Auto SKU-5 Digits (VladiMIR+AI)** in canonical source, README, catalog, local MEGA mirror, and the installed inactive plugin on `detailing-alex.eu`.
- Retained **Advanced Editor Tools** on `detailing-alex.eu`: its complete multi-row Word-like TinyMCE toolbar is intentionally broader than the custom classic editor's lightweight native controls.


### 2026-09-19: Multi-Cloud Universal Backups (AWS / Oracle) & Cinnamon GUI on Oracle-157
- **retired-AWS-node ([AWS-WIN-NODE]):** Offline injection of 240+ VirtIO 0.1.302-1 drivers into Windows 10 Micro image, Golden AMI mi-029ac201239a2084f, full Clonezilla & raw backups transferred to Master Node DE-222 (/BACKUP/universal/windows_10_micro_multicloud/).
- **Oracle Cloud Cleanup:** Terminated temporary instance [ORACLE-TEMP-NODE].
- **ORACLE_49 ([ORACLE-ARM-NODE], formerly ORACLE_157 [ORACLE-PROD-NODE], Debian 12 ARM64):**
  - Installed Cinnamon Desktop Environment (Linux Mint GUI), xRDP, Brave Browser, Telegram Desktop, RustDesk.
  - Configured user 
lad with sudo permissions; set passwords 
oot:[Secret #001], 
lad:[Secret #001].
  - Polkit and session wrappers configured for seamless RDP login on port 3389.
  - Zero downtime maintained for CryptoBot Pro Node 157 (MEXC+Bitget) and 3X-UI VPN.
- **Microphone Hotkey Rules:** Documented permanent Fn-Lock / Alt+M PTT rules across Antigravity configs.
### [2026-09-25] WordPress Auto-Updater Infrastructure Audit & Telegram Bridge Fix
- **Script Updated:** `/usr/local/bin/wp_update_all.sh` (v2026-09-25).
- **Features:** 100% Telegram summary reports on every run (success + error), SSH-bridge fallback for RU-109 -> DE-222, metric counters for updated plugins/core/themes.
- **Permissions:** Fixed root-owned directory permissions on `news-port.ru` and verified all 62 WordPress sites.
- **Verification:** DE-222 (40 sites, 128 plugins updated) & RU-109 (22 sites, 44 plugins updated) — 100% success rate with verified Telegram delivery.

### [2026-09-27] Restore eco-seo.cz IP and Speed Test microservice

- **Incident:** `https://eco-seo.cz/ip/` returned the site's WordPress `HTTP 404` page because `/var/www/gincz/data/www/eco-seo.cz/ip/` was absent on DE-222.
- **Canonical source:** Synchronized `main` and deployed `Windows/IP_Speedtest/index.php` from this repository; no file was copied from another production server.
- **Integrity:** Local and deployed `index.php` SHA-256 values both equal `cf494b31f49ee1d7bc6bc5003856fce30cdf8391cdb4fcbaf1d4488b4529b7bb`.
- **Deployment:** Created the dedicated `ip/cache` directory, installed `index.php` as `gincz:gincz` with mode `0644`, and kept directories at mode `0755`. WordPress configuration and running services were not changed or restarted.
- **Static verification:** Both the uploaded staging file and installed production file passed `php -l`.
- **Public verification:** `https://eco-seo.cz/ip/` returned `HTTP 200` with title `Gin IT [EU] — IP & Speed Test` and the expected EU, Speed Test, and `eco-seo.cz` markers.
- **Functional verification:** `ping` returned `status=ok`; geo lookup resolved a country code; download returned `HTTP 200` and exactly `4,194,304` bytes; upload accepted an 18-byte validation payload; completion enabled the expected 20-second cooldown.

### [2026-09-27] IP Speed Test root-cause analysis and permanent dual-node protection

- **Root cause:** The 2026-09-19 bulk restore deleted the complete live `eco-seo.cz` web root and extracted a 2026-05-20 backup. The `/ip/` application was created on 2026-09-03 and therefore was absent from the selected historical archive.
- **Evidence:** `PRE_RESTORE_20260919_eco-seo.cz.tar.gz` contains `/ip/index.php` and `/ip/cache/`; the first post-restore FastPanel archive from 2026-09-20 contains no `/ip/` path. The restoration script explicitly ran `rm -rf WEB_ROOT/*` and verified only the homepage.
- **Canonical architecture:** `Windows/IP_Speedtest/` is now explicitly documented as the single source of truth for both `eco-seo.cz/ip/` on DE-222 and `prodvig-saita.ru/ip/` on RU-109.
- **Permanent protection:** Added a protected canonical copy outside each WordPress web root plus a systemd integrity guard and five-minute timer on both servers.
- **Self-healing behavior:** A missing or altered live `index.php` is atomically restored with the expected owner, permissions, PHP syntax, and SHA-256 value; public HTTP and ping API checks run afterward.
- **Production validation:** Controlled missing-file simulations succeeded on both nodes with `action=restored`, `Result=success`, `ExecMainStatus=0`, HTTP 200, ping API OK, and matching hash `cf494b31f49ee1d7bc6bc5003856fce30cdf8391cdb4fcbaf1d4488b4529b7bb`.
- **Deployment reliability:** The shared PowerShell deployer includes bounded SSH/SCP and HTTP retries. RU-109 uses DE-222 as an SSH ProxyJump because direct key exchange is intermittently timing out.
- **Documentation:** Added `Windows/IP_Speedtest/INCIDENT_2026-09-27.md` with the evidence timeline, root cause, contributing factors, prevention controls, mandatory restore checklist, endpoint manifest, and recovery commands.
- **Service impact:** No WordPress, Nginx, or PHP service restart was required. The controlled guard tests briefly moved only `/ip/index.php` and included automatic rollback protection.

### [2026-10-03] WordPress Auto-Updater Telegram Report Refinement (v2026-10-03)
- **Script Updated:** `/usr/local/bin/wp_update_all.sh` and `scripts/wp_update_all.sh` (v2026-10-03).
- **Format Streamlining:**
  - On successful execution (`FAIL == 0`), Telegram notification is reduced strictly to the essential 4-line summary (Server/IP, Timestamp, Site stats, Updated packages counts). Verbose listing of all updated sites (`📦 Updated sites:`) is removed.
  - On failures (`FAIL > 0`), the 4-line summary is augmented with a precise domain-by-domain list of errors (`❌ Update errors:`), highlighting exact plugin/core/theme error diagnostics.
- **Deployment & Synchronization:**
  - Deployed to **DE-222** (`[DE-MASTER-NODE]`) at `/usr/local/bin/wp_update_all.sh` and `/root/Linux_Server_Public/scripts/wp_update_all.sh`.
  - Deployed to **RU-109** (`[RU-PROD-NODE]`) at `/usr/local/bin/wp_update_all.sh` and `/root/Linux_Server_Public/scripts/wp_update_all.sh`.
  - Synchronized across repository roots and documented in `WordPress/WP-UPDATE-SYSTEM-AUDIT.md`.

### [2026-11-18] WordPress Auto-Updater Notification Transition to Email (v2026-11-18)
- **Channel Transition:** Decommissioned Telegram reporting (`@My_WWW_bot`) for WordPress updates per user preference. Reports are now routed exclusively to email (`gin.vladimir@gmail.com`).
- **Script Updated:** `/usr/local/bin/wp_update_all.sh`, `wpupd/wp_update_all.sh`, and `scripts/wp_update_all.sh` (v2026-11-18).
- **Multi-Tier Email Dispatch:** Implemented `send_email_report()` with direct `/usr/local/bin/gmail send` (authenticated SMTP), DE-222 SSH fallback bridge, and local `mail` command fallback.
- **CLI Installation:** Installed and verified `/usr/local/bin/gmail` on RU-109 (`[RU-PROD-NODE]`), verified SMTP authentication on DE-222 (`[DE-MASTER-NODE]`).
- **Deployment:** Deployed to **DE-222** and **RU-109** at `/usr/local/bin/wp_update_all.sh` and mirror directories.



## [2026-12-09 03:10 CET] `[Antigravity]` — Update retired-AWS-node inventory (`[retired AWS IP]`)
- Updated `scripts/vpn_infrastructure_backup.sh` to reflect `retired-AWS-node` (`[retired AWS IP]`, Zorin OS 18.1 Lite).
- Upgraded `Linux/Zorin_Beauty/Zorin_Beauty.sh` (`v001` -> `v002`): added full Zorin OS 18+ Lite (XFCE) & Core (GNOME) support, `zram` + `sysctl` lightweight optimization, Brave Browser check/install, Windows-style `Orchis-Dark` (without `--tweaks macos`), `Papirus-Dark` + `DMZ-White`, bottom-left Whisker Start Menu taskbar (`p=10`), and `Log Out.desktop` shortcut.

## [2026-12-10] GIN-Agent Linux v004: Unified Cross-Platform Hardware GIN-PIN
- **Fixed:** Replaced OS-dependent `/etc/machine-id` hashing in `GIN-Agent_Linux.sh` (`v003` -> `v004`) with the unified cross-platform DMI formula (`hw_win_{UUID_UPPER}_{BOARD_SERIAL}`, SHA-256 Big-Endian Int64), guaranteeing identical GIN-PINs across Windows, Linux, and OS reinstalls on the same motherboard/hardware.
- **Updated:** `GIN-Agent_Linux.sh`, `GIN-Agent/GIN-Agent_Linux_v004.sh`, `GIN-Agent/linux_version.txt`.

## [2026-12-10] Linux/NoPass_Admin v1.0.0: Universal Password-Prompt Removal
- **Added:** `Linux/NoPass_Admin/NoPass_Admin.sh`, `Linux/NoPass_Admin/README.md`, and updated `Linux/README.md`.
- **Capabilities:** Configures passwordless `sudo` (`/etc/sudoers.d/99-nopass-admin`), PolicyKit (`0.105` `.pkla` + `0.120+` `.rules`), and Chromium-based browser keyring bypass (`--password-store=basic` across Brave, Chrome, Chromium, CentBrowser, Vivaldi, Edge, Opera, Yandex + APT `DPkg::Post-Invoke` hook for newly installed/updated browsers), while keeping the OS login password intact. Supports `--reset`.

## [2026-12-11] AWS-32 inventory

- Updated the current inventory for AWS-32 (18.159.50.32, Windows 10 LTSC, RDP 3389). Removed or redacted superseded targets so older addresses are not used by current tooling.
