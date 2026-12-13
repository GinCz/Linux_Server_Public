# CHANGELOG - SEO 404/410 + Auto-Redirect to Homepage

Versioning format: YYYY-MM__<generation>.<build> (see [../../README.md](../../README.md)).
Monotonically increasing version: each update must strictly increment the build number.

---
## 2026-11__1.34 — 2026-11-20

- **Universal Meta-Refresh & Automated Bot Redirection:**
  - Added `<meta http-equiv="refresh">` in the `<head>` of 404/410 cards for search engine crawlers and non-JavaScript clients.
  - Automatically redirects crawlers and visitors to the homepage, eliminating persistent 404 dead-ends and protecting crawl equity.

---
## 2026-10__1.33 — 2026-10-03

- **Official v1.33 release for all sites:**
  - Built-in Maintenance Mode (Site Under Construction / Maintenance) with a dedicated configurable redirect URL (for partner projects, e.g. `https://4ton-96.ru/`).
  - Separate management of 404/410 errors and Maintenance Mode.
  - Complete English documentation (`README.md`) in the public repository.
  - Full auto-update support via the central manifest across the entire server pool.

---
## 2026-09__1.24 — 2026-09-20

- **Permanent fix for HTTP 500 crash.** Shared modules (`vladimir-ai-updater.php`, `vladimir-ai-i18n.php`) are no longer duplicated in every plugin — they are shipped only inside `404-410-301`, while other plugins load them if present and work cleanly without them.
- Root cause: side-by-side copies from different releases caused function redeclaration errors and crashed the entire site. Code edits did not help because PHP-FPM served stale bytecode from OPcache; only physical removal of duplicate files resolved it. With a single copy, the issue is eliminated at the root.
- The deployment script `WordPress/deploy/wp_deploy_vladimir_plugins.sh` now automatically removes leftover copies from older installations.

---

## 2026-09__1.23 — 2026-09-20

- **Fixed fatal error causing HTTP 500 responses.** Shared modules (`vladimir-ai-updater.php`, `vladimir-ai-i18n.php`) were copied into each plugin folder. When copies from different releases coexisted on a site, constant guards were insufficient — PHP threw a function redeclaration error (`Cannot redeclare vladimir_ai_update_manifest()`) and the site crashed.
- Both modules now check not only the constant but also `function_exists()`. Multiple side-by-side copies are no longer dangerous, even across different versions or stale PHP OPcache.

---

## 2026-09__1.22 — 2026-09-20

- Suite release synchronization: shared update client and i18n module updated to this version.
- Removed `wc-admin-default-sort-date` from the suite — it was merged into `wp-simple-post-order`, where admin list sorting is now configurable and leaves products untouched by default.

---

## 2026-09__1.21 — 2026-09-20

- **Final plugin repository location.** The suite lives in the public repository `GinCz/Linux_Server_Public` under `WordPress/Plugins/<plugin>`. All internal plugin links (`Plugin URI`, Documentation button, settings footer) now point here; intermediate `Secret_Privat` and `WordPress-Plugins` URLs are no longer used.
- **Token-free auto-updates.** Since the repository is public, the update client fetches the manifest via standard HTTPS and downloads the ZIP as a public release. No configuration in `wp-config.php` is required.
- **Auto-update security.** The archive URL from the manifest is now validated against a strict allowlist: only HTTPS releases from `github.com/GinCz/Linux_Server_Public` are installed. A tampered manifest cannot redirect the site to an external archive.
- Added `index.php` ("Silence is golden") to the plugin directory to prevent directory listing on servers with indexing enabled.

---


## 2026-09__1.19 - 2026-09-19

- Added 8-language localization for plugin descriptions: EN, RU, CS, DE, IT, ES, FR, PL.
- Unified localization in ladimir-ai-i18n.php using the ll_plugins hook and fallback to English.
- Integrated branding tag (VladiMIR+AIâś…) across all language descriptions.

---

## 2026-09__1.18 - 2026-09-19

### Suite Standardization Release

- Adopted standard versioning schema YYYY-MM__<generation>.<build> across all suite modules.
- Standardized branding tag (VladiMIR+AIâś…) in Plugin Name.
- Unified update mechanism with GitHub API updater: Update URI: https://vladimir-ai.updates/404-410-301 + ladimir-ai-updater.php.
- Standardized metadata requirements: Requires at least: 6.0 and Requires PHP: 7.4.
- Reorganized codebase into clean modular architecture.
