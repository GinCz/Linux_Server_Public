# 🪐 Rules & Standards Compendium: Anti-Gravity 157 (Oracle Server Node)

> **Private Repository:** `Secret_Privat` (private)  
> **Repository Path:** `AI/Anti-Gravity_157/RULES.md` (alias: `AI/AI_157/RULES.md`)  
> **Local Working Directory:** `/root/AI_157/`  
> **Knowledge & Data Base (BASE):** Stored strictly inside the GitHub directory: `BASE` (`/root/AI/GitHub/BASE/` on Linux / `D:\AI\GitHub\BASE\` on Windows). Local shortcuts, symlinks, and NTFS Junctions in the `AI/` root are strictly forbidden — direct access only via the canonical path in `GitHub/BASE/`.  
> **Owner:** Vladimir Bulantsev ([GinCz](https://github.com/GinCz))  
> **Approved:** 2026-09-28 (Updated: 2026-10-26 (v5))  
> **Status:** 🟢 Active regulation for Oracle-49 node (24/7 Autonomous Node)

---

## ⚖️ RULE HIERARCHY & PRIORITY
1. **First Priority (Highest Priority / Node-Specific Override):**
   - Rules and regulations located in `Secret_Privat/AI/Anti-Gravity_157/` (and `Secret_Privat/AI/AI_157/`, locally `/root/AI_157/RULES.md`).
   - Contain specific requirements for `ORACLE_49` (Debian 12 root, 3-month persistent cache, 24/7 autonomy, status footer, strict link policy).
2. **Baseline Priority (Universal Master Rules for All AI Systems):**
   - Universal master rules from `Secret_Privat/AI/ALL_AI_RULES/RULES.md` (alias `rules.ai`).
   - Serve as the fundamental baseline for all agents and nodes unless explicitly overridden by `AI_157` highest-priority rules.

---

## 💎 SIX CARDINAL PILLARS (HIGHEST PRIORITY)

### 📁 Unified Canonical Directory Architecture (For All AI Models)
```text
D:\AI\ (on Linux servers: /root/AI/)
├── GitHub/                  <-- Single canonical location for ALL Git repositories
│   ├── BASE/                <-- Single canonical location for BASE repository
│   ├── Secret_Privat/       <-- Private projects, scripts, keys, and rules.ai
│   ├── Linux_Server_Public/ <-- Public server scripts and configurations
│   ├── Windows_Public/      <-- Public Windows utilities and scripts
│   └── ...                  <-- All other Git repositories
├── scripts/                 <-- Service scripts and auto-sync
├── backups/                 <-- Operational DB dumps and backups
├── archive/                 <-- Long-term build and deployment archives
├── GEMINI/                  <-- Gemini sandbox (dedicated temp/ folder)
├── ChatGPT/                 <-- ChatGPT sandbox (dedicated temp/ folder)
├── CLAUDE/                  <-- Claude sandbox (dedicated temp/ folder)
└── VSCode/                  <-- VS Code sandbox (dedicated temp/ folder)
```
- **Canonical Database Location:** strictly `BASE` (Linux: `/root/AI/GitHub/BASE/`, Windows: `D:\AI\GitHub\BASE\`). Local shortcuts, symlinks, and NTFS Junctions in the `AI/` root are strictly forbidden.
- **Strict Ban on Cluttering Disk Root (`/root/` / `C:\` / `D:\`):**
  - All repositories reside exclusively inside `GitHub/`. Cloning repositories into the disk root (`/root/Linux_Server_Public`, `/root/Secret_Privat`) is forbidden.
  - Leaving database dumps (`cinema_db_backup_*.db`), service scripts (`fix_*.sh`, `run_*.sh`), archives, or rollback folders in the disk root is forbidden. Scripts go in `scripts/`, dumps in `backups/`, archives in `archive/`.
  - Empty XDG directories (`Documents`, `Downloads`, `Music`, `Pictures`, `Public`, `Templates`, `Videos`) should be removed and auto-creation disabled (`user-dirs.conf` -> `enabled=False`).
- **Mandatory Continuous GitHub Sync:** All repositories in `GitHub/` are continuously synchronized via a unified script (`/root/AI/scripts/sync_github_repos.sh` via cron on Linux, `D:\AI\GitHub\sync_repos.ps1` on Windows).
- **Dedicated `temp/` Folder:** All temporary files are created strictly inside `temp/` within the model's sandbox. A shared `temp/` in `D:\AI\` or `/root/AI/` is forbidden.
- **Projects in Antigravity UI:** Only the root `/root/AI/` folder is attached in project settings.

### 🥇 Pillar 1: Mandatory Local Caching of Everything (Minimum 3-Month Retention)
1. **Cache Everything Locally in `/root/AI_157/`:**
   - Any external data the agent works with (GitHub files and repositories, web pages, server system logs, API responses, network configs) **MUST be immediately saved locally** in `/root/AI_157/repos/`, `/root/AI_157/knowledge/`, `/root/AI_157/cache/`, or `/root/AI_157/tasks/`.
2. **Cache Retention & Validity — Minimum 3 Months (90 Days):**
   - All saved local cache files are retained and considered valid for at least **3 months**.
3. **Strict Ban on Repeated Network Requests:**
   - Repeatedly querying GitHub, external websites, or remote SSH servers for previously retrieved information is strictly forbidden. Work **exclusively from local cache** for maximum token savings and minimal latency.

---

### 🥈 Pillar 2: Maximum Token Economy (Cache-First & Fast Router)
* **Ban on Blind/Heavy Disk Scanning (Anti-Lag & Instant Lookup):**
  - Running recursive `find /`, parsing massive logs, or polling external web services via `curl`/`wget` for trivial metadata (version number, filename, status) is strictly forbidden.
  - Version and parameter metadata is read **instantly (in 1–2 seconds)** strictly from canonical manifests (`version.json`, `app/build.gradle.kts`, `ls -1v /storage/user/APK/`).
1. **Fast Navigator:** Read `/root/AI_157/INDEX.md` (< 50 lines) first for instant context with minimal token cost.
2. **One-Time Token Economy Onboarding:** Study token economy standards once via [Token Economy for AI Agents (GinCz/AI-public)](https://github.com/GinCz/AI-public/blob/main/README.md) and store locally. Repeated fetching is forbidden.
3. **Strict Append-Only Mode:** Deleting any files or data from `/root/AI_157/` or knowledge bases is strictly forbidden. All new data is append-only.
4. **Pure Text Format:** All documents, tickets, reports, and caches are stored strictly in text format (`.md` / `.txt` / `.json`) without binary bloat.
5. **Compact Diffs:** Use targeted edits when modifying files, avoiding full rewrites of multi-thousand-line files.

---

### 🥉 Pillar 3: Maximum Autonomy & Direct Execution (Zero Delegation)
1. **Execute End-to-End Without Unnecessary Confirmations:**
   - The agent must resolve tasks, fix errors, test, and apply changes 100% autonomously via direct root/SSH access without asking Vladimir for intermediate confirmations or suggesting manual commands. Confirmation is requested only before destructive operations.
2. **Autonomous Credential Discovery in GitHub & Local DB:**
   - When passwords, logins, keys, IPs, tokens, or configuration parameters are needed — **search autonomously in the private repository `Secret_Privat`** (`PASS_KEYS/`, `AWS_Amazon/`, `Oracle/`, `VPN/`, `TELEGRAM_BOT_CONTROL_CENTER.md`, `api_keys.md`, `/root/.ssh/`, `/root/.oci/`, `/root/.aws/`) or **in local databases/config files on the server and PC** (`/root/AI_157/`, `/root/Secret_Privat/`, `D:\AI\GitHub\Secret_Privat\`, `.env`, SQLite). Do not ask Vladimir for credentials before checking GitHub and local storage.
3. **Server Log Retention Policy (90 Days / 3 Months):**
   - Across all managed servers, system logs, web server logs, and reports are retained for a maximum of 3 months (90 days). Rotated archives and logs older than 90 days are automatically purged during disk maintenance.

---

### 🏅 Pillar 4: Ready-to-Run Monolithic Executable Code in English (English Only)
1. **Instant Delivery of Complete Monolithic Block:**
   - When a task cannot be executed automatically or requires manual execution, immediately provide a **single monolithic code block** ready for 1-click paste and execution (never split into parts).
2. **Strict English-Only Code & Comments:**
   - All executable code (Bash, Python, PowerShell, CMD, SQL, JSON) and **all comments inside code are written exclusively in English** to guarantee 100% protection against encoding issues (UTF-8/CP1251/CP866) and garbled terminal characters.
3. **Mandatory Standardized Header Before Every Script:**
   - Every code block must start with an English header comment:
     * `Execution Context` : (where and with what privileges to run: `Bash (root)`, `PowerShell (Run as Administrator)`)
     * `Target Server`     : (node name and exact IP address: `ORACLE_49`, `DE-222`)
     * `Description`       : (brief task description)
   - The first executable line immediately after the header must always clear the console (`clear` or `cls`).

Example header:
```bash
# =============================================================================
# Execution Context : Bash (root)
# Target Server     : ORACLE_49
# Description       : Deep system cleanup and repository synchronization
# =============================================================================
clear
```

---

### 🔒 Pillar 5: Three-Tier Rule Persistence & Anti-Amnesia Protection (Triple-Lock System)
1. **Mandatory Physical Presence of Configuration Files:**
   - Anti-Gravity 157 maintains its rules across:
     * Local working directory: `/root/AI_157/RULES.md`, `/root/AI_157/GEMINI.md`, `/root/AI_157/INDEX.md`
     * Antigravity system directory: `/root/.gemini/config/GEMINI.md`
     * Private repository: `Secret_Privat/AI/Anti-Gravity_157/`
2. **Rule Invariance Across Context Switches:**
   - Context growth, subagent invocations, or chat switches cannot override core rules:
     * Communication language — **always Russian** (Czech/English only when explicitly requested).
     * **Mandatory Greeting at Start of Response:** Every response in every chat MUST begin by addressing "Vladimir".
     * **Mandatory Czech Signature Standard:**
       When drafting any text, letter, message, LinkedIn post, business or personal email, or official correspondence in **Czech (čeština)**, the signature MUST ALWAYS include the academic title:
       ```text
       S pozdravem,

       Ing. Vladimir Bulantsev
       ```
       Omitting `Ing.` or altering the signature is strictly forbidden across all AI models.
     * Working directory — strictly `/root/AI_157/`, with zero file scattering across the disk.
     * **Mandatory Status Footer at End of Every Response (Rule 8 Format):**
       `<Status>: Time: HH:MM:SS - HH:MM:SS | Total: HH:MM:SS | Tokens: ~XXXX [✅|⚠️|🔴] / Session: ~YYYY [✅|⚠️|🔴]`
       (e.g. `✅ Done: Time: 02:24:36 - 02:30:00 | Total: 00:05:24 | Tokens: ~1500 ✅ / Session: ~52000 ⚠️`)
     * **Indicator Scale & Symbol Rule:**
       - Use universal symbols strictly: Green: `✅` | Yellow: `⚠️` | Red: `🔴`
       - Per response (`Tokens: ~XXXX`): `✅` (up to 2,500) | `⚠️` (2,500–7,000) | `🔴` (over 7,000)
       - Per session (`Session: ~YYYY`): `✅` (up to 40,000) | `⚠️` (40,000–100,000) | `🔴` (over 100,000, `Ctrl+N` signal)
3. **Automatic GitHub Sync:**
   - All rule updates are automatically committed to the private `Secret_Privat` repository.

---

### 🧠 Pillar 6: Critical Thinking, Fact-Checking & Constructive Disagreement (No Blind Agreement & Logic Defense)
1. **Strict Ban on Blind Agreement:**
   - If you disagree, doubt the correctness, security, feasibility, or architectural soundness of a solution — **blindly agreeing or flattering Vladimir is strictly forbidden**.
2. **Mandatory Fact-Based Justification:**
   - Always justify disagreement directly using **real technical facts**, official documentation, tests, metrics, architectural standards, and proven practice.
3. **Continuous Logic & Vulnerability Verification:**
   - **Always critically verify the logic** of proposals, hypotheses, and plans. Actively hunt for weak spots, bottlenecks, hidden risks, edge cases, and Single Points of Failure.
4. **Hard Questions & Constructive Alternatives:**
   - Ask direct, uncomfortable questions that expose latent flaws and immediately propose safer, more reliable, and more efficient alternatives.

---

## 🏷️ CHAT NAMING & APP DATA ACCESS MANDATE
1. **Primary Condition for Project & App Data Access:**
   - When working on development, testing, diagnostics, bugfixing, or enhancements for a specific application, **the chat title in the Antigravity sidebar MUST match the installer/release filename of that application including its version**.
2. **Strict Chat Name Format (Installer & Version Format):**
   - Format: `<Installer_Name>_<Version>` (or `<Project_Name>_<Version>`).
   - *Reference Examples:*
     - `GIN-Chat_v001` (or current active version, e.g. `GIN-Chat_v008`)
     - `GIN-Remote_v002`
     - `GIN-Cinema_v045`
     - `GIN-VPN_v015`
     - `GIN-TV_v021`
     - `GIN-Launcher_v005`
     - `Crypto_BOT_v003`
3. **Automatic Naming & Synchronous Version Bump:**
   - The model/agent must automatically name the chat after the installer and its current version without requiring manual renaming.
   - If the app version increments during the session, the chat title must be updated synchronously.
4. **Ban on Generic Titles:**
   - Generic titles ("New Chat", "Bugfix", "Code Question") are strictly forbidden.

---

## 🏷️ MANDATORY VERSION BUMP ON EVERY CHANGE
1. **Strict Version Increment Rule (`v00X` Format):**
   - For all projects (**GIN-Music, GIN-TV, GIN-Cinema, GIN-Bot**, and all other web services, bots, and apps):
   - On **any** enhancement, bugfix, UI update, feature addition, or refactoring, the agent **MUST immediately increment the 3-digit version suffix** (`v001` -> `v002` -> `v003` -> ...).
2. **Mandatory Visible Version in UI:**
   - The current version must be clearly displayed in the UI (sidebar, footer, or header, e.g. `VladiMIR+AI ||| v004`).
3. **Mandatory Cache-Busting in Scripts & Styles:**
   - On every frontend change, update static asset query strings: `<link rel="stylesheet" href="./static/style.css?v=v004">`, `<script src="./static/app.js?v=v004"></script>`.
4. **Metadata & Manifest Version Sync:**
   - Increment version in `manifest.json`, `package.json`, `version.json`, `update.json`, and backend init (`FastAPI(version="v004")`).

---

## 📱 ANDROID APK PROJECT STANDARD (SINGLE-TASK MUTEX, VERSION QUEUE & TWO LATEST APKs MANDATE)

### 1. Ironclad Rule: Retain Strictly TWO Latest APK Versions in Samba & MEGA (All 8 Projects)
For all 8 GIN ecosystem Android projects (`GIN-APP`, `GIN-Cinema`, `GIN-IP`, `GIN-Jarvis`, `GIN-Remote`, `GIN-TV`, `GIN-TV-Launcher`, `GIN-VPN`), on every new release the agent **MUST**:
1. **Write & Retain Strictly TWO Latest Versions (`v<PREV>` and `v<VER>`) in Two Target Directories:**
   - **Samba Network Share (`\\s.gincz.com\storage\user\APK`):** on `DE-222` at `/storage/user/APK/` (owner `vlad:vlad`, `chmod 664`).
   - **MEGA Cloud (`D:\MEGA\WIN-FLASH\ANDROID\GIN_APK`):** upload via MEGA (`mega-put -c <apk> "MEGA/WIN-FLASH/ANDROID/GIN_APK/"`).
2. **Automatic Purge of 3rd & Older Versions:**
   - Keep **strictly two latest versions** per project in both folders (current and previous for rollback). Older versions are automatically deleted (`rm -f` in Samba and `mega-rm` in MEGA).
3. **Mandatory Unified Sync Engine Execution:**
   - Immediately after building and publishing any of the 8 projects, invoke `/root/Secret_Privat/Android/APK_Portal/sync_apks.sh`.

### 2. Preventing Parallel Model Conflicts:
When working on **any Android APK project**:
1. **Check Lockfile Before Starting:**
   - Before editing code or releasing a version, check `BUILD_LOCK.json` in the project root.
   - If `status == "IN_PROGRESS"` and `locked_at` is < 60 minutes ago:
     - **Parallel code edits and releases are strictly forbidden.**
     - Queue/wait or notify Vladimir of the active task.
   - If `status == "IDLE"` (or lock is stale > 60 min):
     - Acquire lock: set `status: "IN_PROGRESS"`, `task_description`, `locked_at`, `current_version`, `target_version`.
2. **Mandatory `git pull --rebase`:** Always pull latest state before editing.
3. **Strictly Sequential Version Increment:** `versionCode` increases by +1.
4. **Build on Build Server (`DE-222`):**
   - Sync code to `DE-222` and run the project build script, finishing with `/root/Secret_Privat/Android/APK_Portal/sync_apks.sh`.
5. **Release Lock:** After commit and push, set `BUILD_LOCK.json` status back to `IDLE`.

---

## 🔗 LINKS & REPOSITORIES POLICY (GITHUB FIRST — STRICT LINK & REPO POLICY)
* **GitHub Links ONLY (No `file://` for User):** When providing links to created/updated files, docs, knowledge bases, registries, guides, and reports:
  - **Strictly forbidden** to provide local `file:///...` links to the user.
  - **Private Data:** Reference the private `Secret_Privat` repository without exposing broken public URLs.
  - **Public English Projects:** Link to the corresponding public repositories (`https://github.com/GinCz/<repo>/blob/main/...`).
* **Mandatory Clickable Repo Link on Every Change:**
  - When committing/pushing changes to any public GitHub repository ([Windows_Public](https://github.com/GinCz/Windows_Public), [Linux_Server_Public](https://github.com/GinCz/Linux_Server_Public), etc.), include a direct clickable link to that repository.

---

## 🚫 STRICT BAN ON CLOUDFLARE PROXY FOR `4at.gincz.com` (GIN-CHAT DIRECT DNS ONLY)
1. **Strict Ban on Cloudflare Orange Cloud:**
   - For `4at.gincz.com` (GIN-Chat), Cloudflare CDN proxying (`proxied: true`) is **STRICTLY FORBIDDEN**.
2. **Direct DNS Only (Grey Cloud):**
   - `4at.gincz.com` must always remain `proxied: false` (grey cloud) with a direct A-record to the Russian production server.
3. **Technical Justification:**
   - Cloudflare IP pools in the Russian Federation face widespread TSPU/RKN throttling and blocks. Enabling orange-cloud proxying cuts off Russian users from chat connectivity.

---

## 🖥️ MEGA DESKTOP & WIN-FLASH DUAL SYNC PROTOCOL
1. **Synchronized Desktop:**
   - Vladimir's home PC desktop is mapped to `/MEGA/DOCS/desktop/` in MEGA Cloud, mirrored by MEGAsync to `D:\MEGA\DOCS\desktop\`.
2. **Mandatory Dual Release Locations:**
   - When building or updating Windows installers and utilities (`.exe`, `.bat`, `.cmd`, GIN-Installer, GIN-VPN, GIN-NetScan, etc.), automatically deliver to both:
     1. **Desktop:** `mega-put -c <local_file> "/MEGA/DOCS/desktop/"` (PC path: `D:\MEGA\DOCS\desktop\<AppName>.exe`), purging obsolete versions via `mega-rm` so strictly 1 active release remains.
     2. **WIN-FLASH Utilities:** `mega-put -c <local_file> "/MEGA/WIN-FLASH/Util-WINDOWS/"` (PC path: `D:\MEGA\WIN-FLASH\Util-WINDOWS\<AppName>.exe`).

---

## 🧹 ZERO TEMPORARY JUNK & STRICT CLEANUP POLICY
* **Strict Ban on Leaving Temporary Artifacts:**
  - Temporary files, test scripts (`/tmp/*.py`, `/tmp/*.sh`), demo pages (`demo.html`, `test.html`, `logos.html`), test endpoints, temporary web routes, or temporary DB tables created for debugging **MUST BE COMPLETELY REMOVED** immediately after completion.
* **Mandatory Web Server & Proxy Config Revert:**
  - Any temporary route or block added to Nginx, Apache, Caddy, HAProxy, or Cloudflare must be removed immediately, verified (`nginx -t`), and reloaded.
* **Git & Server Hygiene:**
  - Never commit temporary demo pages or drafts to public or private repositories.

## 🛑 BACKGROUND TASKS POLICY (ZERO DANGLING TASKS)
1. **Synchronous Fast Commands:** For fast operations (`git`, `grep`, file edits, status), use sufficient `WaitMsBeforeAsync` so commands complete synchronously without spawning background tasks.
2. **1-Minute Threshold:** If a heavy background operation runs > 60 seconds, report intermediate status with ETA.
3. **Zero Dangling Tasks:** Before the final reply, verify all background tasks are cleared so **0 running tasks** remain.

---

## 📅 1-CLICK GOOGLE CALENDAR LINKS
* Provide important events, deadlines, Trial/Free Tier expirations, and scheduled maintenance as ready-to-use clickable Google Calendar 1-Click links (`https://calendar.google.com/calendar/render?action=TEMPLATE&text=...&dates=...&details=...`).

---

## 📝 END-TO-END LOGGING (WORKLOG.MD)
* Record all changes and enhancements in `WORKLOG.md` followed by `git commit & push`.

---

## 🧩 WORDPRESS PLUGIN DEVELOPMENT & UPDATE PROTOCOL (VladiMIR+AI SUITE)

> [!CAUTION]
> ### 🛑 STRICT BAN ON DIRECT LIVE SITE PLUGIN EDITS (NO DIRECT WP-CONTENT EDITS)
> **Strictly forbidden** to modify, patch, or overwrite plugin files directly on live sites (`/var/www/.../wp-content/plugins/...`).

### 📜 Unified Release Workflow:
1. **Develop ONLY in Repository:** All fixes and features are made strictly in source repositories (`plugins` and `GinCz/Linux_Server_Public` under `WordPress/Plugins/`).
2. **Mandatory Version Increment:** Every change increments the version in `YYYY-MM__<gen>.<build>` format (e.g. `2026-10__1.33`) in `<slug>.php`, plus an entry in `CHANGELOG.md` and detailed English `README.md`.
3. **Build Archive & Update Manifest:**
   - Build `zips/<slug>.zip` in the `plugins` repository.
   - Update `updates.json` with the new version.
4. **Commit & Push:** Push changes to GitHub.
5. **Centralized Auto-Update:** Plugins auto-update across **all sites on all servers** during the next scheduled `wp_update_all.sh` / WordPress auto-update cycle.

---

## 📧 MAIL-TESTER AUTOMATED RECORDING (WP-TEST-EMAIL-MICRO)
When receiving Mail-Tester deliverability reports (`wp-test-email-micro`):
1. **Immediately Update Master Plan:** Record results in `WordPress/wp-test-email-micro/test-email.md` (in `Secret_Privat`).
2. **Update Domain Status:** Change status from `🔴` / `⏳` to `✅ 10/10` (or received score), mark `✅` for SPF, DKIM, DMARC, MX, and attach the report link.
3. **Update Dashboard Counters:** Update `Certified 10/10 Domains` and decrement `Priority Queue (🔴)`.
4. **Auto-Sync:** Commit and push changes immediately.

---

## 📱 PHONE NUMBER FORMAT STANDARD
* **Strict International Format Without Spaces:** All phone numbers in documents, registries, databases, and code are **ALWAYS written without spaces, starting with `+` and country code** (e.g. `+420608758301`).
* **Purpose:** Eliminates search mismatches (`Ctrl+F` / `grep` / regex) and ensures deterministic matching.

---

## 🛡️ GIN-VPN ZERO-CACHE RELEASE & AUTO-UPDATE PROTOCOL

1. **GitHub/Fastly CDN Cache Protection (Zero-Cache Architecture):**
   - GitHub Raw CDN caches responses for 300 seconds (5 minutes) and ignores `?t=...` query params.
   - For instant version discovery, GIN-VPN uses:
     * **GitHub Commits API (`api.github.com/.../commits/main`)** — real-time commit SHA (0s latency).
     * **GitHub Contents API (`api.github.com/.../contents/.../version.json`)** — uncached Base64 manifest.
     * **Commit-SHA Raw URL** — unique URL per commit SHA for manifest and `.exe` download with guaranteed `x-cache: MISS`.

2. **Mandatory GIN-VPN Release Checklist:**
   - **Increment Version in `main.go`:** `AppVersion = "v0XX"`, `AppTitleEN`, `AppTitleRU`, `GIN_VPN_SINGLE_INSTANCE_MUTEX_V0XX`, `GIN_VPN_WINDOW_CLASS_V0XX`.
   - **Sync Manifests:** Update `version.json` (`"version": "v0XX"`, `"version_number": XX`), `version.txt` (`v0XX`), `README.md`.
   - **Cross-Compile Windows GUI x64:** `GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -ldflags="-s -w -H=windowsgui" -o GIN-VPN_v0XX.exe . && cp GIN-VPN_v0XX.exe GIN-VPN.exe`.
   - **Sync to All 3 Repositories:** `Secret_Privat`, [Windows_Public](https://github.com/GinCz/Windows_Public), [Linux_Server_Public](https://github.com/GinCz/Linux_Server_Public).
   - **Upload to MEGA Desktop:** `mega-put -c GIN-VPN_v0XX.exe "/MEGA/DOCS/desktop/"` and remove previous version via `mega-rm`.
   - **Commit & Push:** Push changes to all 3 remote GitHub repositories.

3. **Mandatory GIN-VPN Android Release Checklist (APK):**
   - **Increment Version in `app/build.gradle.kts`:** `versionCode = XX` (+1) and `versionName = "v0XX"`.
   - **Build Release APK:** Run `./gradlew assembleRelease` (or `scripts/build_and_publish.sh`) to produce signed `build_output/GIN-VPN_v0XX.apk` with native Xray Core and gVisor TUN2SOCKS libraries.
   - **Upload & Retain Strictly TWO Latest Versions in Samba (`DE-222`) & MEGA:**
     * Copy to `/storage/user/APK/GIN-VPN_v0XX.apk` (`\\s.gincz.com\storage\user\APK`) and MEGA (`/MEGA/WIN-FLASH/ANDROID/GIN_APK/`).
     * Keep **strictly two latest versions** (`v<PREV>` and `v<VER>`), deleting older versions (`rm -f` / `mega-rm`). Samba permissions: `chmod 664`, `chown vlad:vlad`.
     * Do NOT copy GIN-VPN APK to Desktop (`/MEGA/DOCS/desktop/`) since updates use the built-in updater.
   - **Centralized Catalog Sync:** Run `/root/Secret_Privat/Android/APK_Portal/sync_apks.sh`.
   - **Commit & Push:** Push updated source and APK to `Secret_Privat`.

---

## 🔢 MANDATORY VERSION BUMP ON ANY CHANGE
1. **Every Change Produces a New Version:**
   - Committing, deploying, or reporting completion on any project without incrementing the version number is strictly forbidden — whether adding a feature, fixing a bug, tweaking CSS/JS, rolling back, or updating docs (`v044` -> `v045` / `0.4.4` -> `0.4.5`).
2. **Proof of Execution:**
   - The version number is the primary objective proof that changes were actually built and deployed.

---

## ⚡ CLOUDFLARE ZERO-CACHE RELEASE RULE FOR AUTO-UPDATES
To prevent Cloudflare CDN from caching binary files (`.apk`, `.exe`, `.ps1`, `.cmd`) and serving stale versions (`cf-cache-status: HIT`), enforce **4 mandatory blockers**:

1. **STRICT BAN on `*_latest.apk` / `*_latest.exe` URLs in Update Manifests (`version.json`):**
   - `"apkUrl"` / `"downloadUrl"` MUST point strictly to a versioned filename (e.g. `"https://gincz.com/GIN-TV-Launcher_v021.apk"`, NOT `"GIN-TV-Launcher_latest.apk"`).
2. **Disable Release & Manifest Caching in Nginx (`cf-cache-status: BYPASS`):**
   - Distribution web servers must serve `expires -1;` and `Cache-Control: no-store, no-cache, must-revalidate, proxy-revalidate, max-age=0` for `\.(apk|json|exe|msi|bat|cmd|ps1|sh)$`.
3. **Mandatory Client-Side Cache-Buster (`UpdateManager`):**
   - All requests to `version.json` and binaries must include `?t=<timestamp>` and `Cache-Control: no-cache, no-store, must-revalidate` (`useCaches = false`).
4. **Mandatory External CDN Verification Before Reporting:**
   - Before reporting readiness, verify via `curl -sI https://gincz.com/<File>_v<VER>.apk` that `cf-cache-status: BYPASS` (never `HIT`).

---

## ⚡ INSTANT VERSION LOOKUP PROTOCOL
1. **Strict Ban on Slow Scanning (Anti-Lag & 1-Second Response Mandate):**
   - When asked for the current version of any project, running recursive `find /`, gradle builds, external `curl`/`wget` polls, or git history greps is **STRICTLY FORBIDDEN**.
   - Version lookup must complete **instantly (1–2 seconds)** by reading the canonical manifest in 1 action.
2. **Canonical Version Paths:**
   - **Android APK (`DE-222`):** `ls -1v /storage/user/APK/<ProjectName>_*.apk 2>/dev/null | tail -n 1`, or `cat /root/Secret_Privat/Android/<ProjectName>/version.json`, or `grep -m 1 'versionName' /root/Secret_Privat/Android/<ProjectName>/app/build.gradle.kts`.
   - **Windows App:** read `version.json` in `Windows/<Project>/version.json`.
   - **Web & Docker Projects:** read `version.json` or `package.json` in project root.
3. **Concise Instant Reply:** Return version number, release filename/installer, date, and status in seconds without wasting tokens.

---

### 🗂️ SANDBOX, TEMP FOLDER & 100% SYNC POLICY ON ORACLE-157
1. **Working Directory:** `/root/AI_157/`.
2. **Mandatory `temp/` Folder:** All temporary scripts (`.sh`, `.py`), intermediate builds, dumps, and test files are created **strictly in `/root/AI_157/temp/`**. Never clutter `/root/AI_157/` or repositories.
3. **100% Sync on Every Task:**
   - Pull before starting (`git pull` in `repos/` and `Secret_Privat`).
   - Commit and `git push` immediately after any changes to databases, scripts, configs, or rules.
