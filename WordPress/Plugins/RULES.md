# 📜 WordPress Plugin Versioning & Release Policy
> **WordPress Ultra-Light Plugins Suite (VladiMIR+AI)**  
> *Repository:* [Linux_Server_Public](https://github.com/GinCz/Linux_Server_Public) • [GinCz/plugins](https://github.com/GinCz/plugins)  
> *Author:* **VladiMIR (GinCz) + AI**  
> *Policy Version:* v2026-09-21

---

## 🚨 MANDATORY RULES

> [!CAUTION]
> ### 🛑 1. STRICT BAN ON DIRECT LIVE SITE PLUGIN EDITS (NO DIRECT WP-CONTENT EDITS)
> **Strictly forbidden** to modify, patch, or overwrite plugin files directly on live sites (`/var/www/.../wp-content/plugins/...`).
> 
> **Unified Development Cycle:**
> 1. All changes are made **exclusively in the central repository** (`GinCz/plugins` / `Linux_Server_Public/WordPress/Plugins/`).
> 2. A **new monotonically increasing version** of the plugin is created (e.g. `2026-10__1.33`).
> 3. `CHANGELOG.md`, `updates.json`, and the release ZIP archive in `zips/` are updated.
> 4. Changes are pushed to GitHub (`git push origin main`).
> 5. The plugin **auto-updates across all sites and servers simultaneously** during the next scheduled update cycle (`wp_update_all.sh` / WordPress auto-updates).

> [!IMPORTANT]
> ### 🔢 2. MANDATORY VERSION INCREMENT ON EVERY CHANGE
> Each plugin in the suite has its **own independent version**.
> When making **ANY** change to a plugin (code edit, bugfix, refactoring, adding/removing files, style or markup tweaks):
> 1. **MUST** increment the version number in the `Version: YYYY-MM__<G>.<BB>` header of the main plugin PHP file (`WordPress/Plugins/<slug>/<slug>.php`).
> 2. **MUST** add a change description in `CHANGELOG.md` of the respective plugin under the new version.

---

## 🔢 Versioning Format
Versions follow a unified pattern:
`YYYY-MM__<Generation>.<Build>`

* **`YYYY-MM`** — Current year and month (e.g. `2026-09`).
* **`__`** — Double underscore (separator between date and generation).
* **`<Generation>`** — Plugin architectural generation (currently `1`).
* **`.<Build>`** — Monotonically increasing build number (e.g. `.37`, `.38`, `.39`...).

**Example:** `2026-09__1.37`

---

## ⚙️ Automated CI/CD Release Pipeline (`.github/workflows/wp-plugins-release.yml`)
On every push to `main` under `WordPress/Plugins/**`, the build process runs automatically:

1. **Version Comparison:** The script reads the version from `<slug>.php` header and compares it against [updates.json](updates.json).
2. **Processing Conditions:**
   * **`File Version > Version in updates.json`** -> Plugin is included in the release plan (`build/release-plan.json`). A ZIP archive is built, a GitHub Release is created with tag `wp-<slug>-<version>`, and [updates.json](updates.json) is automatically updated and committed by the bot.
   * **`File Version == Version in updates.json`** -> Plugin is skipped (no changes).
   * **`File Version < Version in updates.json`** -> **CRITICAL ERROR (`SystemExit`)**. Pipeline fails because version downgrades are forbidden!

---

## 📋 Plugins Catalog (13 Modules)
1. [`404-410-301`](./404-410-301/) — `404-410-301.php`
2. [`classic-editor-tinymce`](./classic-editor-tinymce/) — `classic-editor-tinymce.php`
3. [`clean-head-meta`](./clean-head-meta/) — `clean-head-meta.php`
4. [`disable-update-emails`](./disable-update-emails/) — `disable-update-emails.php`
5. [`image-resizer`](./image-resizer/) — `image-resizer.php`
6. [`translit-cyr-lat`](./translit-cyr-lat/) — `translit-cyr-lat.php`
7. [`wp-allow-html-cats`](./wp-allow-html-cats/) — `wp-allow-html-cats.php`
8. [`wp-auto-sku`](./wp-auto-sku/) — `wp-auto-sku.php`
9. [`wp-bulk-delete-clean`](./wp-bulk-delete-clean/) — `wp-bulk-delete-clean.php`
10. [`wp-online-counter`](./wp-online-counter/) — `wp-online-counter.php`
11. [`wp-seo-micro`](./wp-seo-micro/) — `wp-seo-micro.php`
12. [`wp-simple-post-order`](./wp-simple-post-order/) — `wp-simple-post-order.php`
13. [`wp-test-email-micro`](./wp-test-email-micro/) — `wp-test-email-micro.php`

---

## 🏷️ CHAT & TOPIC NAMING CONVENTION
1. **Strict Topic/Session Naming Standard:**
   - When creating a new conversation or receiving any question/task within this project, the chat title (Chat / Topic / Session Title) **MUST** be formatted strictly as:
     `WordPress/Plugins - <Brief task description>`
   - *Examples:*
     - `WordPress/Plugins - Task description`
     - `WordPress/Plugins - Fix player error`
     - `WordPress/Plugins - Add new feature`
2. **No Manual Renaming:**
   - The AI agent must automatically format the chat title strictly with the `WordPress/Plugins - ` prefix so Vladimir never has to rename topics manually.
