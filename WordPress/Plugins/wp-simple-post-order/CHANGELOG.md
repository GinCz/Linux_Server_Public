# CHANGELOG - WP Simple Post & Category Order

Versioning format: YYYY-MM__<generation>.<build> (see [../../README.md](../../README.md)).
Monotonically increasing version: each update must strictly increment the build number.

---

## 2026-09__1.38 — 2026-09-25

- **Fixed 404 error on category pages (`/cat/...`, `/category/...`).** On plugin update or activation, `flush_rewrite_rules(false)` is now automatically called to prevent WordPress rewrite rule desynchronization.
- **Protected `terms_clauses` from overwriting core system queries.** The category sorting filter no longer affects internal core queries (slug, name, include lookups, count queries, and `id=>parent` hierarchies), preventing taxonomy URL resolution breakage.
- Added `register_activation_hook` and `register_deactivation_hook` to flush rewrite rules.

- **Fixed syntax error that crashed sites.** In version 1.22, malformed lines like `   = '...';` (missing variable name) were accidentally inserted when adding the sorting settings block. PHP could not parse the file (`Parse error: syntax error, unexpected token "="`), causing HTTP 500 on any site with the plugin active. The broken lines were removed and all suite files were verified with `php -l`.
- Root cause: the edit was inserted by a script that stripped variable names, and PHP syntax was not checked locally. Syntax verification is now run on the server before release.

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

- **Merged `wc-admin-default-sort-date` into this plugin.** The standalone plugin was removed from the suite; its functionality became the "Products" row in the new "Admin List Sorting" settings section.
- **Fixed legacy product sorting bug.** The previous version unconditionally forced date DESC sorting on the product list regardless of settings, causing newly added products to appear missing. Products now default to `WordPress default` — the plugin does not interfere with sorting unless explicitly enabled.
- **Added per-post-type sorting options.** Posts, pages, and products can each be configured with a field (date, modified, title, `menu_order`, ID, or "do not interfere") and direction (ASC / DESC).
- Explicit user column selection (`?orderby=` in the URL) now always takes precedence over plugin settings.
- Form values are validated against an allowlist rather than accepted as-is.
- If the legacy `wc-admin-default-sort-date` plugin is still active, an admin notice is displayed with instructions.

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
- Unified update mechanism with GitHub API updater: Update URI: https://vladimir-ai.updates/wp-simple-post-order + ladimir-ai-updater.php.
- Standardized metadata requirements: Requires at least: 6.0 and Requires PHP: 7.4.
- Reorganized codebase into clean modular architecture.
