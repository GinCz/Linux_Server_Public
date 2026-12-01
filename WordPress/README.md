# ⚡ WordPress Ultra-Light Plugins Suite (VladiMIR+AI)

A collection of ultra-lightweight, secure, and high-performance micro-plugins for **WordPress**, engineered by **VladiMIR (GinCz) + AI** and **Antigravity AI**.

These plugins were built to replace bloated third-party plugins from WordPress.org that clutter MySQL databases, generate noisy bot logs, ship vulnerable React/JS dashboards, or display annoying "Go Pro" upgrade banners.

---

## 📜 Author & Project Attribution Rules

- **Primary Author:** `VladiMIR (GinCz) + AI` *(Always write as VladiMIR without last name)*
- **AI Co-Developer:** `Antigravity AI`
- **Branding Tag:** `(VladiMIR+AI✅)` — mandatory at the end of `Plugin Name` for every plugin
- **Version Format:** `YYYY-MM__G.BB` — see policy below

### 🔢 Versioning Policy (Mandatory since 2026-09__1.18)

Version format: **`YYYY-MM__<generation>.<build>`**

| Part | Meaning | How It Changes |
| :--- | :--- | :--- |
| `YYYY-MM` | Year and month of the release | Updated on each release — simply the current month |
| `<generation>` | Suite generation. Currently `1` | Changes only on a major architectural overhaul: `1` -> `2` |
| `<build>` | Sequential build number within the generation, `0`–`99` | Increments monotonically and **does not reset** on month change |

Sequence examples:

```
2026-09__1.22   <- current release
2026-09__1.23   <- next fix, same month
2026-10__1.24   <- month changed, counter continues
2027-03__2.01   <- major overhaul: new generation, counter resets
```

Rules:

1. The version is **shared across all suite plugins** — the entire suite is released as a single build.
2. Versions increase monotonically. WordPress compares versions using `version_compare()`, which normalizes `2026-09__1.18` to `2026.09.1.18`, so decreasing any segment is forbidden — otherwise updates will not be offered.
3. The version is specified in the `Version:` header of the main plugin PHP file and in `updates.json`. Both values must match — CI verifies this.

### 📓 Changelog Policy (Mandatory)

Each plugin folder contains a `CHANGELOG.md`. Before **every commit** that changes code, add an entry:

* version number and date;
* exact details of what was fixed or added — specific enough to trace **which version introduced or fixed a given issue**;
* for bugfixes — what was broken and what symptoms it caused on the site, not just "fix".

Include a separate section for suite-wide changes if a release affects all plugins at once.

### 🌍 Translation Policy (Mandatory, 8 Languages)

Every plugin description must exist in eight languages:

| Code | Language | | Code | Language |
| :-- | :--- | :-- | :-- | :--- |
| `en` | English (base, taken from plugin header) | | `it` | Italiano |
| `ru` | Russian | | `es` | Español |
| `cs` | Čeština | | `fr` | Français |
| `de` | Deutsch | | `pl` | Polski |

How it works:

* All translations live **in one place** — `_shared/vladimir-ai-i18n.php`, a `slug -> language -> description` map. A byte-identical copy lives in each plugin folder and is loaded via `require_once`; the first loaded plugin registers the `all_plugins` filter, while the rest exit via `VLADIMIR_AI_I18N_LOADED`. One filter for the entire suite instead of thirteen duplicate blocks.
* **Plugin names are not translated.** They remain identical across all locales including the `(VladiMIR+AI✅)` badge.
* The English description is not duplicated in the table: it is read from the plugin's `Description:` header and serves as the fallback for all other languages.
* New plugins without an entry in the translation table are not accepted into the suite.
* UI strings on settings pages (field labels, buttons) stay in English unless an explicit localized block is defined. Hardcoding non-English text outside the i18n mechanism is forbidden.

---

## 📦 Plugins Catalog (13 Active Modules)

> 🛑 **Suite Optimization Architectural Decisions (VladiMIR+AI):**
> 
> 1. **Unified `404-410-301` Module Instead of Two:** `wp-redirect-404-to-homepage` was retired and removed as redundant. `404-410-301` covers both needs: search bots (Google/Yandex) receive a true HTTP 404/410 Not Found for fast deindexing of broken URLs (without webmaster console errors), while visitors are smoothly redirected to the homepage via a configurable countdown (0–60s).
> 2. **Merged Classic Editor & TinyMCE:** `classic-editor` and `wp-tinymce-micro` were merged into `classic-editor-tinymce` (`Classic Editor - TinyMCE`). It disables Gutenberg and block widgets, enables the classic editor, and keeps the 2nd Word-style formatting toolbar row always open (fonts, colors, tables, clear formatting).
> 3. **Randomized 5-Digit SKUs in `wp-auto-sku`:** Generates unique random 5-digit codes (e.g. `74921`, `18304`), avoiding predictable 1, 2, 3 sequences, and enables instant SKU search on both frontend and admin.
> 4. **Granular Post & Category Sorting in `wp-simple-post-order`:** Settings allow toggling drag-and-drop sorting individually for posts, products, pages, and categories/product taxonomies.
> 5. **Clean Bulk Deletion in `wp-bulk-delete-clean`:** Complete replacement for WP Bulk Delete with zero ads, banners, or limits. Batch AJAX deletion of any post types, WooCommerce products, and taxonomies by date without server timeouts.
> 6. **Google Analytics & Seznam Webmaster:** Custom modules retired in favor of `Google for WooCommerce` and standard HTML/DNS verification.

| # | Module / Directory | Source | Replaces | Key Features | Action Links |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **1** | [**404-410-301**](./Plugins/404-410-301/) | PHP + README | *404 to 301, Redirection* | Returns true HTTP 404/410 for SEO and redirects visitors to homepage via smooth countdown (0–60s). | Settings • Docs |
| **2** | [**classic-editor-tinymce**](./Plugins/classic-editor-tinymce/) | PHP + README | *Classic Editor + TinyMCE Advanced* | All-in-one classic editor: blocks Gutenberg, opens 2nd Word-like toolbar row (fonts, colors, tables). | Settings • Docs |
| **3** | [**clean-head-meta**](./Plugins/clean-head-meta/) | PHP + README | *Head Meta Data, WP Hide* | Cleans `<head>` clutter, hides WP version, removes pingbacks/emojis, adds `VladiMIR` author. | Settings • Docs |
| **4** | [**disable-update-emails**](./Plugins/disable-update-emails/) | PHP + README | *Manage Notification E-mails* | Completely blocks automatic core, plugin, and theme update notification email spam. | Settings • Docs |
| **5** | [**image-resizer**](./Plugins/image-resizer/) | PHP + README | *Imsanity, Resize Images* | Automatically scales large uploads down to 1600×1600 px with crisp 95% JPEG quality. | Settings • Docs |
| **6** | [**translit-cyr-lat**](./Plugins/translit-cyr-lat/) | PHP + README | *Cyr-To-Lat, RusToLat* | Fast SEO transliteration of Russian, Ukrainian, and Czech/Slovak letters into clean Latin slugs. | Settings • Docs |
| **7** | [**wp-allow-html-cats**](./Plugins/wp-allow-html-cats/) | PHP + README | *Allow HTML in Category Descriptions* | Allows safe formatting HTML in taxonomy descriptions without disabling XSS filtering. | Settings • Docs |
| **8** | [**wp-auto-sku**](./Plugins/wp-auto-sku/) | PHP + README | *Easy Auto SKU Generator* | Generates non-sequential random 5-digit SKUs (74921, 18304) and enables instant storewide search. | Settings • Docs |
| **9** | [**wp-online-counter**](./Plugins/wp-online-counter/) | PHP + README | *Online Active Users, WP Online Counter* | Real-time counts of visitors, admins, editors, and shop managers in admin bar + user list column. | Settings • Docs |
| **10** | [**wp-simple-post-order**](./Plugins/wp-simple-post-order/) | PHP + README | *Simple Custom Post Order, Post Types Order* | Native HTML5 drag-and-drop reordering for posts, products, and taxonomies (categories). | Settings • Docs |
| **11** | [**wp-seo-micro**](./Plugins/wp-seo-micro/) | PHP + README | *Yoast SEO, Rank Math, All in One SEO* | Minimal SEO module: custom title, meta description, Open Graph tags, canonical URL, XML sitemap. | Settings • Docs |
| **12** | [**wp-test-email-micro**](./Plugins/wp-test-email-micro/) | PHP + README | *WP Test Email* | Administrator-only on-demand email delivery test; no database logging or global mail interception. | Settings • Docs |
| **13** | [**wp-bulk-delete-clean**](./Plugins/wp-bulk-delete-clean/) | PHP + README | *WP Bulk Delete, Bulk Delete* | High-speed batch bulk deletion of posts, products, and taxonomies by date via AJAX with zero server timeouts and no ads. | Tools • Docs |

---

## 🔐 Suite Security Audit (2026-09__1.22)

Full audit of all 13 plugins and shared modules via automated checks and manual code review.

### Verified Clean

| Check | Result |
| :--- | :--- |
| Direct output of `$_GET` / `$_POST` / `$_SERVER` into HTML (XSS) | None found |
| SQL built from variables without `$wpdb->prepare()` | None found; `prepare()` + `esc_like()` used everywhere |
| `admin_post_*` and `wp_ajax_*` handlers without capability checks | None found; nonce + `current_user_can()` enforced everywhere |
| Direct browser access to plugin files | `ABSPATH` guard present in all files |
| Dangerous functions (`eval`, `exec`, `system`, `unserialize`, `extract`) | Not used |
| Attribute and URL escaping | `esc_attr()`, `esc_url()`, `esc_html()` |

### Fixed During Audit

1. **Drag-and-drop ordering was overly permissive.** `wp-simple-post-order` accepted any post ID from the browser and only checked `edit_posts`. Now `edit_others_posts`, per-post capability, and post type are verified; same for taxonomy terms.
2. **XML-RPC remained exposed.** Disabling XML-RPC in `clean-head-meta` previously only closed `pings_open`, leaving `xmlrpc.php` (a primary brute-force and pingback-DDoS vector) active. Now `xmlrpc_enabled` is disabled, `pingback.*` methods are stripped, and the `X-Pingback` header is removed.
3. **Taxonomy description HTML is properly sanitized.** `wp-allow-html-cats` previously disabled filtering globally. Now `wp_kses_post()` is applied to enabled taxonomies — safe markup is preserved while `<script>`, `<iframe>`, and `on*` handlers are stripped. Unfiltered input remains restricted to users with `unfiltered_html`.
4. **Auto-updater rejects untrusted packages.** ZIP URLs from the manifest are validated against a strict allow-list: HTTPS only and strictly releases from this repository.
5. **Directory listing blocked.** Added stub `index.php` files to every plugin directory.
6. **Hardened JS URL output** on the 404 page (`wp_json_encode` with `JSON_HEX_TAG`).

### Accepted Design Trade-offs

| Plugin | Risk | Rationale |
| :--- | :--- | :--- |
| `classic-editor-tinymce` | "Extended tags" option sets TinyMCE `extended_valid_elements = *[*]` | Intentional feature for trusted editors. Server-side `kses` filtering remains active for users without `unfiltered_html`. Do not enable on sites with untrusted external authors. |
| `wp-test-email-micro` | Allows sending test email with arbitrary `From` address | Restricted to `manage_options` and nonce-protected. Diagnostic tool where testing custom `From` headers is its primary purpose. |
| `wp-allow-html-cats` | Allows images and links in category descriptions | Core purpose of the plugin; `wp_kses_post()` filtering remains enforced. |
| Auto-updater | GitHub repository compromise = site compromise | True for any update source including wordpress.org. Mitigated via GitHub 2FA and restricted write access. |

---

## ✂️ Module Granularity Review

Evaluated whether larger plugins should be split into smaller modules:

| Plugin | Scope / Contents | Conclusion |
| :--- | :--- | :--- |
| `wp-seo-micro` | Largest: title, meta description, keywords, Open Graph, canonical, robots, XML sitemap, metabox | **Keep unified.** Single SEO module replacing Yoast/RankMath; splitting would duplicate meta-field reads and complicate SEOPress migration. The only heavy part — sitemap generation — is already cached for 12 hours. |
| `classic-editor-tinymce` | Disable Gutenberg + formatting toolbar + disable block CSS | **Keep unified.** Always enabled together; previously two separate plugins intentionally merged. |
| `clean-head-meta` | `<head>` cleanup + XML-RPC + emoji + author meta | **Keep unified**, noting XML-RPC is security-focused while the rest is output hygiene. |
| Remaining 10 | Single responsibility per plugin | Already minimal. |

## 🔍 Module Overlap Audit

Full check across all plugins for duplicate logic:

### 1. Merged ✅ (2026-09__1.22)

**`wc-admin-default-sort-date`** was merged into **`wp-simple-post-order`** and removed from the suite.

Both plugins set default admin product list sorting to date DESC on empty `orderby`. Now this lives as the "Products" setting inside **Admin List Sorting** in `wp-simple-post-order`.

Key behavior changes:

* **Products are untouched by default.** All post types default to `WordPress default`.
* **Per-type configuration.** Posts, pages, and products are configured independently: sort field (creation date, modified date, title, `menu_order`, ID, or "do not touch") and direction (ASC/DESC).
* **Explicit user sort always wins.** If `?orderby=` is present in the URL, the plugin steps aside.
* If the legacy `wc-admin-default-sort-date` plugin is still active, an admin warning is shown.

### 2. Kept Separate ❌

**`clean-head-meta`** and **`disable-update-emails`** remain **separate plugins**.

Though both "reduce noise", they serve distinct purposes: one cleans HTML output and closes XML-RPC, while the other silences update emails. Keeping them separate allows independent toggling per site.

### 3. Verified Non-Overlapping

| Pair | Conclusion |
| :--- | :--- |
| `404-410-301` <-> `wp-seo-micro` | Both mark 404 as `noindex`, but `404-410-301` serves its own page and exits before `wp_head()`, so there is no conflict. |
| `clean-head-meta` <-> `wp-seo-micro` | The former **removes** core clutter tags; the latter **adds** SEO tags. No overlapping tags. |
| `translit-cyr-lat` <-> `wp-seo-micro` | The former handles slugs; the latter handles metadata. Independent. |
| `disable-update-emails` <-> suite auto-updates | Silences emails only without affecting update delivery — weekly update daemon continues working. |
| `image-resizer` <-> others | Only plugin touching uploaded media files. |

---

## ⚙️ Plugin Management: Settings & Documentation Action Links

Every plugin displays quick action links under its title in WordPress (`wp-admin/plugins.php`), similar to **Google for WooCommerce**:
- **Settings** — direct link to the plugin's single-page settings screen with zero extra tabs.
- **Documentation** — clickable link to the module's source code and documentation on GitHub.
- **Deactivate** — standard deactivation action.

---

## 🛡️ Security, Patches & Hardening Tools

| Module / Document | Purpose | Description |
| :--- | :--- | :--- |
| [**htaccess_Shield**](./htaccess_Shield/) | `.htaccess` Security Shield | Hardened `.htaccess` template protecting WordPress against scanners, bots, malicious query strings, and direct file access |
| [**ADBLOCK_SAFE_FOOTER_BADGES.md**](./ADBLOCK_SAFE_FOOTER_BADGES.md) | Safe Footer Badges | Configuring clean HTML/CSS footer counters and badges without triggering AdBlock |

---

## 🚀 Core Advantages

1. **Zero Database Bloat:** None of these plugins create extra MySQL tables or pollute `wp_options`.
2. **Sub-millisecond Execution:** Average execution overhead is under **0.5 ms**.
3. **Multilingual (EN / RU / CS):** Built-in seamless translation for English, Russian (`ru_RU`), and Czech (`cs_CZ`) in WordPress Admin, descriptions, and UI tools.
4. **All-In-One Settings Page:** Each plugin includes an intuitive single-page settings dashboard with smart defaults.
5. **Direct Plugin Action Links:** Fast access to Settings and Documentation directly from the WordPress Plugins list table.
6. **AdBlock Safe:** Free of external scripts, trackers, or React mount containers that break in ad blockers.

---

## 🛠️ Installation & Deployment

### Option A: Direct Copy to Plugins Directory
1. Copy the desired plugin folder (e.g. `wp-online-counter`) into `/wp-content/plugins/`.
2. In WordPress Admin, navigate to **Plugins** and click **Activate**.

### Option B: Upload via WordPress Admin
1. Compress the plugin folder into a standard `.zip` (e.g. `wp-online-counter.zip`).
2. In WordPress Admin, navigate to **Plugins** -> **Add New** -> **Upload Plugin**.
3. Choose the `.zip` file and click **Install Now** -> **Activate**.

---

## 🔄 Native Auto-Updates Directly from GitHub

The suite updates itself via **native WordPress core mechanisms**: the standard "New version available" banner appears in Plugins, and the "Update" button, auto-updates, and `wp plugin update` all work out of the box. No third-party libraries (`plugin-update-checker`, Git Updater) or tokens on sites are needed — the repository is public.

### How It Works

```
GitHub (public: GinCz/Linux_Server_Public)
  WordPress/Plugins/<slug>/<slug>.php     Version: 2026-09__1.22
  WordPress/Plugins/updates.json          manifest: version + ZIP URL for each plugin
  .github/workflows/                      CI: builds ZIP, creates Release, updates manifest
        |
        |  standard HTTPS GET to raw.githubusercontent.com,
        |  every 6 hours, ONE request for the entire suite
        v
WordPress Site
  wp-content/plugins/<slug>/vladimir-ai-updater.php   shared client (identical copy in each plugin)
```

Mechanics:

1. Each plugin header declares `Update URI: https://vladimir-ai.updates/<slug>`. WordPress 5.8+ routes this to the `update_plugins_vladimir-ai.updates` filter and **stops** querying `wordpress.org` for that slug.
2. `vladimir-ai-updater.php` fetches `WordPress/Plugins/updates.json` via `wp_remote_get()` and caches it for 6 hours (errors cached for 15 minutes).
3. Shared across all suite plugins via `VLADIMIR_AI_UPDATER_LOADED`: regardless of how many suite plugins are installed, only **one** request is made to GitHub.
4. If the manifest version is higher than installed, WordPress downloads the public release ZIP using its native upgrader.
5. Cache clears automatically when visiting Dashboard -> Updates or after any update.

### Site Configuration

**None required.** Simply ensure the plugin folder is up to date (contains `vladimir-ai-updater.php`). No constants in `wp-config.php`, no API keys, no settings.

Enable unattended auto-updates via **Plugins -> Enable auto-updates**.

### Releasing a New Version

1. Bump the version in modified plugins using `YYYY-MM__<generation>.<build>` and update `CHANGELOG.md` in each affected plugin folder.
2. Commit and push to `main`.
3. CI (`.github/workflows/wp-plugins-release.yml`) builds ZIPs for updated plugins, publishes a Release tagged `wp-<version>`, and updates `WordPress/Plugins/updates.json`.
4. Sites detect the update within 6 hours or immediately via "Check again".

Manual fallback if CI is unavailable: build a ZIP containing **a single root folder `<slug>/`**, attach it to the release, and update `updates.json` with `https://github.com/GinCz/Linux_Server_Public/releases/download/wp-<version>/<slug>.zip`.

### Upgrading from Legacy Format

Plugins released before the format transition used `2026.09.18`. `version_compare()` evaluates `2026-09__1.22` as `2026.09.1.20` (`1 < 18`). This is a one-time transition solved by either updating the plugin folders once manually or upgrading to `2026-10__1.21+`.

### Compatibility with Weekly Update Daemon (Nodes 222 & 109)

Because the mechanism is **native**, `wp_update_all.sh` treats suite plugins identically to wordpress.org plugins:

| Update Method | Supported | Reason |
| :--- | :-- | :--- |
| `wp plugin update --all` (WP-CLI) | ✅ | Calls `wp_update_plugins()`, triggering our `update_plugins_{host}` filter |
| `wp plugin update <slug>` | ✅ | Same mechanism |
| Native WordPress auto-update (`wp_maybe_auto_update` cron) | ✅ | Enabled via "Enable auto-updates" on Plugins page |
| Admin "Update" button | ✅ | Standard `Plugin_Upgrader` |
| 1-click update from Updates list | ✅ | Same mechanism |

Verify on server that core sees our version:

```bash
wp plugin list --fields=name,version,update,update_version --path=/var/www/<site>
```

```bash
wp plugin update wp-seo-micro --dry-run --path=/var/www/<site>
```

### Checking on Site

```
Plugins -> Updates -> "Check again"
```

If an update does not appear:

* version in `updates.json` is not higher than installed;
* site cannot reach `api.github.com` / `raw.githubusercontent.com` (firewall).

---

## 🙈 IP Masking Policy (Mandatory Repository-Wide)

Because this repository is public, **real server IP addresses are never committed** — not in documentation, scripts, configs, or command examples.

Format: mask the first three octets, keeping only the last octet as the short node identifier.

```
198.51.100.222  ->   xxx.xxx.xxx.222      (node 222)
203.0.113.109   ->   xxx.xxx.xxx.109      (node 109)
```

Rules:

1. Write masked IPs in new files from the start.
2. Real IPs live exclusively in private locations: KeePass, private repository, local `~/.ssh/config`.
3. Same applies to compromised domains, account lists, and incident histories.
4. Pre-commit check:

```bash
grep -rnE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' . --exclude-dir=.git | grep -vE '0\.0\.0\.0|127\.0\.0\.1|xxx\.xxx\.xxx\.'
```
