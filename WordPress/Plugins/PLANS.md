# 📋 Development Roadmap & Third-Party Plugin Replacement Plans

> **Project:** [VladiMIR+AI WordPress Plugin Suite](https://github.com/GinCz/Linux_Server_Public/tree/main/WordPress/Plugins)  
> **Plugins Repository:** [GinCz/plugins](https://github.com/GinCz/plugins)  
> **Author:** `VladiMIR (GinCz) + AI`  
> **Current Status:** Reinstalling early versions on production sites for native auto-updates + Micro-development queue `(VladiMIR+AI✅)`.

---

## 🚨 TOP PRIORITY #1: Standardization & Reinstallation of Custom Plugins for Auto-Updates

### 1. Problem & Goal
Some production sites may still run early builds of custom plugins `(VladiMIR+AI✅)` that lacked the built-in native auto-update client (`vladimir-ai-updater.php`) or were unpacked with an older directory structure.
**Goal:** Cleanly reinstall plugins from official ZIP releases in [GinCz/plugins](https://github.com/GinCz/plugins), guaranteeing seamless native WordPress updates via `updates.json`.

---

### 2. Standardization Policy for All 13 Suite Plugins

Because all plugins in the suite use optimal reference defaults (including `wp-seo-micro`, `404-410-301`, `image-resizer`, and `wp-simple-post-order`), all 13 plugins are standardized for direct updates and clean file replacement while preserving database settings:
1. `404-410-301` — SEO 404/410 + redirects.
2. `classic-editor-tinymce` — classic editor and toolbar.
3. `clean-head-meta` — `<head>` cleanup and anti-fingerprinting.
4. `disable-update-emails` — blocks update notification emails.
5. `image-resizer` — automatic upload resizing.
6. `translit-cyr-lat` — transliteration of Cyrillic/European characters in URLs (slugs).
7. `wp-allow-html-cats` — allows HTML tags in category descriptions.
8. `wp-auto-sku` — generates 5-digit SKUs for WooCommerce.
9. `wp-bulk-delete-clean` — batch deletion utility.
10. `wp-online-counter` — online user counter in the admin bar.
11. `wp-seo-micro` — ultra-lightweight SEO module.
12. `wp-simple-post-order` — post and category sorting.
13. `wp-test-email-micro` — diagnostic test email sender.

---

### 3. Strict System Permissions Policy (Non-Root Rule)
> [!CAUTION]
> **Strictly forbidden to install or extract plugins as `root`!**
> If files or folders inside `wp-content/plugins/` are owned by `root:root`, the native WordPress updater will fail to overwrite files on new releases due to permission errors.

* All operations are executed **strictly as the site owner** (`chown -R <web_user>:<web_user>` and `chmod -R u=rwX,go=rX`).

---

### 4. Deployment Status & Results

| Server / Scope | Coverage | Sites Count | Plugins Updated | Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`DE-222`** | All WordPress sites on server | **40 sites** | **481 modules** | ✅ 100% replaced with fresh builds containing `vladimir-ai-updater.php` and `vladimir-ai-i18n.php`, permissions aligned to FastPanel owners (`user:group`). | 🟢 **100% DONE** |
| **Pilot `detailing-alex.eu`** | Pilot validation | 1 site (`alex_detailing`) | 11 modules | ✅ Verified: all plugins active, HTTP 200 OK. | 🟢 **Success** |

---

## 🎯 Third-Party Plugins Targeted for Lightweight Micro-Replacements

Below is a list of bloated third-party plugins to audit on live sites, strip of ad spam, telemetry, unnecessary scripts, and heavy DB tables, and replace with lightweight standalone micro-plugins.

---

### 1. 💬 wpDiscuz
- **Original Plugin:** `wpdiscuz` (gVectors Team)
- **Original Issue:** Bloated commenting system that loads massive JS/CSS libraries (Font Awesome, rating/voting/poll scripts), creates dozens of extra MySQL tables, and slows page loads.
- **Micro-Version Goals (`wp-comments-micro`):**
  - Fast, modern comment form with AJAX submission without page reloads.
  - Nested replies with a clean modern design.
  - Basic rating system ("Like" / upvotes) in pure Vanilla JS without external icon fonts.
  - Spam protection via hidden honeypot fields and Cloudflare Turnstile integration.
  - 100% compatible with native WordPress comments without creating extra tables.

---

### 2. 🧩 WPCode Lite (Insert Headers and Footers)
- **Original Plugin:** `insert-headers-and-footers` (WPCode / WPBeginner)
- **Original Issue:** Aggressive marketing, intrusive Pro upsells, cloud snippet library with remote requests, telemetry, and admin overhead.
- **Micro-Version Goals (`wp-code-micro` / `wp-seo-micro` extension):**
  - Part of the functionality (inserting code into `<head>`, after `<body>`, and before `</body>`) is already built into `wp-seo-micro`.
  - For standalone custom PHP/JS/CSS snippets: an ultra-simple snippet manager on WordPress hooks with zero cloud connections, telemetry, or ads.
  - Conditional tags support (homepage only, products only, logged-in users only).

---

### 3. 🧾 PDF Invoices & Packing Slips for WooCommerce
- **Original Plugin:** `woocommerce-pdf-invoices-packing-slips` (WP Overnight)
- **Original Issue:** Heavy third-party PDF rendering libraries, bloated settings, intrusive paid template upsells.
- **Micro-Version Goals (`woo-pdf-invoices-micro`):**
  - Lightweight 1-click PDF Invoice and Packing Slip generation from WooCommerce admin and customer emails.
  - Full support for Czech and European business fields (IČO, DIČ, order number as variable symbol).
  - Support for generating Czech bank QR payment codes (QR platba) directly on the invoice.
  - Clean HTML/CSS template without inflating server memory.

---

### 4. 🔐 LoginPress
- **Original Plugin:** `loginpress` (WPBrigade)
- **Original Issue:** Dozens of unnecessary customizer scripts, add-on upsell banners (Social Login, 2FA Pro, reCAPTCHA Pro), heavy styles.
- **Micro-Version Goals (`wp-login-micro`):**
  - Branding for `wp-login.php`: logo upload, background color/image, form and button colors.
  - Change logo URL to site homepage (`login_headerurl`) and title (`login_headertext`).
  - Option to safely hide/change the default login URL (`/wp-login.php` -> custom slug) to block brute-force attacks.
  - Entire module under 150 lines of clean PHP with zero external dependencies.

---

### 5. 🍪 EU Cookie Law
- **Original Plugin:** `eu-cookie-law`
- **Original Issue:** Legacy jQuery scripts, render-blocking behavior, limited styling flexibility, inconsistent compatibility with modern caching (WP Rocket, Nginx FastCGI).
- **Micro-Version Goals (`wp-cookie-consent-micro`):**
  - Micro cookie consent banner in pure Vanilla JS (< 3 KB, zero jQuery).
  - Stores user consent in `localStorage` / cookies without extra AJAX requests to the server.
  - Zero layout shift (CLS = 0) and full mobile responsiveness.
  - GDPR / Czech law compliant with "Accept All", "Reject", and Privacy Policy link.

---

### 6. 🎥 Embed Plus for YouTube Gallery, Livestream and Lazy Loading with Facades
- **Original Plugin:** `youtube-embed-plus`
- **Original Issue:** Extremely bloated plugin with hundreds of options, Pro banners, heavy YouTube API calls, and slow JS players hurting PageSpeed.
- **Micro-Version Goals (`wp-youtube-facade-micro`):**
  - Smart Lazy Load Facade: renders only a lightweight preview thumbnail with an SVG "Play" button.
  - Loads the heavy YouTube `<iframe>` **only on user click**.
  - Bandwidth savings: speeds up initial page load by 1–2 MB and significantly boosts Google PageSpeed Insights scores.
  - Responsive 16:9 aspect ratio and playlist shortcode/link support.

---

## 📅 Status & Priorities

| # | Area / Plugin | Planned Micro-Plugin | Complexity | Priority |
|---|---|---|---|---|
| **0** | **Standardize auto-updates for zero-config plugins** | *All 13 suite plugins* | Medium | 🔥 **TOP-1 (In Progress / Test OK)** |
| 1 | **EU Cookie Law** | `wp-cookie-consent-micro` | Low | 🔥 High |
| 2 | **Embed Plus for YouTube** | `wp-youtube-facade-micro` | Medium | 🔥 High |
| 3 | **LoginPress** | `wp-login-micro` | Low | ⚡ Medium |
| 4 | **WPCode Lite** | `wp-code-micro` / `wp-seo-micro` | Medium | ⚡ Medium |
| 5 | **PDF Invoices & Packing Slips** | `woo-pdf-invoices-micro` | High | ⏳ Planned |
| 6 | **wpDiscuz** | `wp-comments-micro` | High | ⏳ Planned |

---
*Document created as part of the [VladiMIR+AI WordPress Suite](https://github.com/GinCz/Linux_Server_Public/tree/main/WordPress/Plugins) development.*
