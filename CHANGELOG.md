# 📜 Linux Server Automation: Changelog

> **Project:** Linux Server Automation & WinSambaBackup  
> **Repository:** [Linux_Server_Public](https://github.com/GinCz/Linux_Server_Public)  
> **Author:** Vladimir Bulantsev ([GinCz](https://github.com/GinCz)) + Anti-Gravity AI  
> **Purpose:** Complete interactive chronological log of versions and architectural improvements for the server stack.

---

## 🔬 Detailed Version Breakdown (Interactive Log)

*(Click any release header below to expand or collapse details)*

<details open>
<summary><b>🔥 Release v.2026.07.31j — WinSambaBackup & Configurable SMB Path</b></summary>
<br>

* **Key Changes:**
  - **WinSambaBackup Rebranding:** Unified official name across headers, banners, statuses, and notifications.
  - **Editable Samba/SMB path in Step 2** with prefilled default value (`read -e -i "${SMB_HOST_DEFAULT}"`).
  - Separation of the `SMB_HOST_DEFAULT` constant and `SMB_HOST` runtime variable.
  - Universal compatibility with any Samba/SMB/CIFS share.

</details>

<details>
<summary><b>📐 Release v.2026.07.31i — KVM/VNC Console Optimization (90 chars)</b></summary>
<br>

* **Key Changes:**
  - Separator width strictly limited to 90 characters (`=` and `-`) to prevent line wrapping in narrow KVM/VNC consoles.
  - Replaced `[B]` option with numeric choice `[0]` for full input unification.

</details>

<details>
<summary><b>🖥️ Release v.2026.07.31h — Aggressive 1024×768 Resolution</b></summary>
<br>

* **Key Changes:**
  - Forced 1024×768 resolution via 7 independent system methods (`fbset`, kernel sysfs, `setterm`, `xrandr`, `stty`, ANSI escape, `mode2`).
  - Single-line status messages to conserve vertical screen space.

</details>

<details>
<summary><b>🔄 Release v.2026.07.31g — New User Flow</b></summary>
<br>

* **Key Changes:**
  - Moved SMB credentials prompt to Step 2 at the start of execution.
  - Instant listing of WinSambaBackup backups immediately after mounting storage.
  - Backup actions: select number ➔ `[1] RESTORE` or `[2] DELETE`.

</details>

<details>
<summary><b>🛡️ Release v.2026.07.31b — Windows Partition Auto-Detection & Deep Cleanup</b></summary>
<br>

* **Key Changes:**
  - Smart detection of Windows NTFS partitions with `\Windows` directory verification.
  - Deep pre-cleanup of 10 temporary file categories (`pagefile.sys`, `hiberfil.sys`, `swapfile.sys`, `Temp`, `Prefetch`, `Logs`, `Minidump`, `SoftwareDistribution\Download`, `Recycle.Bin`).
  - Freed space counter and free-space margin calculation on the target SMB server.

</details>

<details>
<summary><b>🚀 Release v.2026.07.31 — Initial WinSambaBackup Release</b></summary>
<br>

* **Core Features:**
  - Interactive BACKUP / RESTORE mode switcher.
  - Automatic dependency installation (`clonezilla`, `cifs-utils`, `pigz`, `ntfs-3g`).
  - Parallel `ocs-sr savedisk` compression with 4 GB chunks.
  - Trap cleanup: guaranteed unmounting of temporary NTFS and SMB mounts on any exit or failure.

</details>
