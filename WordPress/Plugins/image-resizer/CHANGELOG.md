# CHANGELOG - Smart Image Resizer on Upload

Versioning format: YYYY-MM__<generation>.<build> (see [../../README.md](../../README.md)).
Monotonically increasing version: each update must strictly increment the build number.

---

## 2026-10__1.41 — 2026-10-21

- **Clean Core & Cloudflare Removal**: Completely removed Cloudflare CDN routing, custom CDN subdomains, and URL rewrite filters from the plugin. The plugin returns to its single core purpose: ultra-fast, reliable automatic resizing and optimization of image uploads on local disk. This eliminates any risks of broken image URLs (404/NXDOMAIN), CORS font blocking, or Cloudflare accessibility issues in Russia.
- **Maintained Instant Update Check**: Preserved direct in-admin button (`🔄 Check for plugin updates now`) to flush transients on demand.

---

## 2026-10__1.40 — 2026-10-21

- **Zero-Config Cloudflare Mode**: Enabling Cloudflare CDN now operates 100% automatically without requiring any manual subdomain or URL input. Sends 1-year Cloudflare Edge caching headers (`Cache-Control: public, max-age=31536000`, `CDN-Cache-Control: max-age=31536000`). Custom subdomain input moved to an optional advanced toggle.
- **Instant Update Check & Transient Bypass**: Added a direct in-admin button (`🔄 Check for plugin updates now`) to immediately flush WordPress transient caches and trigger core plugin update checks. `vladimir-ai-updater` now forces fresh manifest fetches whenever WordPress checks for updates.

---

## 2026-10__1.39 — 2026-10-21

- **Branding & Clarity**: Renamed plugin to **Image Resizer on Upload & Cloudflare CDN (VladiMIR+AI✅)** to explicitly reflect Cloudflare Edge CDN caching capabilities.
- **Interactive Cloudflare Setup Guide**: Added 1-click domain auto-suggestion button (`🪄 Insert: https://cdn.domain.com`) and a clear 3-step in-admin DNS setup walkthrough.
- **Fail-Safe Preserved**: Retains strict local execution by default for Russian servers and `.RU` domains.

---

## 2026-10__1.38 — 2026-10-20

- **Cloudflare Edge Delivery & Optimization Integration**: Added optional Cloudflare Edge delivery toggle (`enable_cloudflare`) and custom CDN/Worker domain input (`cloudflare_domain`).
- **Fail-Safe for Russian Domains (.RU / .XN--P1AI)**: Disabled strictly by default (`default: 0`). When disabled, operates 100% locally via GD/Imagick with zero external network requests.
- **Dynamic URL Rewriting Without Database Modification**: Image URLs are dynamically filtered on-the-fly (`wp_get_attachment_url`, `the_content`, `wp_calculate_image_srcset`), guaranteeing zero DB pollution. Turning off the checkbox immediately restores local URLs.

---

## 2026-09__1.37 — 2026-09-21

- **Codebase maintenance & independence**: Removed standalone updater dependency, streamlined standalone micro-plugin architecture, synchronized suite versioning.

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
- Unified update mechanism with GitHub API updater: Update URI: https://vladimir-ai.updates/image-resizer + ladimir-ai-updater.php.
- Standardized metadata requirements: Requires at least: 6.0 and Requires PHP: 7.4.
- Reorganized codebase into clean modular architecture.
