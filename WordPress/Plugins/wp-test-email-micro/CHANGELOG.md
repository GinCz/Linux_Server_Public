# CHANGELOG - WP Test Email Micro

Versioning format: YYYY-MM__<generation>.<build> (see [../../README.md](../../README.md)).
Monotonically increasing version: each update must strictly increment the build number.

## 2026-10__1.45 — 2026-10-02

- **Mail-Tester Session Persistence (`Cookie` Header).** Added browser session cookies (`lang=en; visited=1; lasttest=<id>`) to background polling requests to prevent Mail-Tester anti-bot redirects to the Pricing page during rapid checks.
- **Chrome User-Agent Emulation.** Upgraded HTTP client headers to match standard Chrome desktop browser requests.

---

## 2026-10__1.44 — 2026-10-02

- **Direct Canonical Endpoint (0 Redirects).** Replaced `www.mail-tester.com` with canonical `mail-tester.com` to eliminate unnecessary HTTP 301 redirect round-trips on every polling check.
- **Optimized Polling Speed & Tab Wakeup (`visibilitychange`).** Reduced poll interval from 3.0s to 2.0s and added an automatic tab-focus listener that instantly fires a check when returning from external tabs, overcoming browser background timer throttling.
- **Enhanced Polling Headers.** Added standard browser headers and User-Agent to avoid Cloudflare edge delays.

---

## 2026-10__1.43 — 2026-10-02

- **Universal 1-Click Summary Report (`📋 Copy Report`).** Dedicated diagnostic summary card directly below live delivery metrics with structured text, emojis, delivery seconds, transport milliseconds, authentication checks, and direct report link ready to copy to clipboard in one click.
- **Strict 10/10 Clean State.** Hides confusing neutral SpamAssassin placeholder warnings on flawless 10/10 scores.
- **WordPress Auto-Updater Release.** Packaged and published for seamless native WordPress 1-click update across all network sites.

---

## 2026-10__1.42 — 2026-10-02

- **Universal 1-Click Summary Report (`📋 Copy Report`).** Added a dedicated formatted summary card directly below the live diagnostic metrics. Automatically outputs clean, emoji-styled summary text with delivery seconds, Mail-Tester score, wp_mail transport milliseconds, AUTH/SPAM/LIST flags, full report URL, and an itemized breakdown of errors (or flawless confirmation for 10/10), ready to paste into chat or tickets in one click.
- **Strict 10/10 Clean State.** If score is 10/10, hides confusing neutral SpamAssassin placeholder warnings and confirms flawless inbox delivery.

---

## 2026-10__1.41 — 2026-10-02

- **Live Error & Penalty Breakdown (Strictly Issues, No Clutter).** If Mail-Tester score is below 10/10, automatically parses and lists all negative score penalties (SpamAssassin deductions, DKIM/SPF/DMARC warnings, missing rDNS, blocklist flags) in a dedicated panel directly under the score card in the WordPress admin interface.
- **1-Click Copy Issues Button (`📋 Copy Issues`).** Added instant clipboard copy button that formats all detected negative items with exact point deductions and rule explanations for easy paste into chat or support tickets.
- **Positive checks filtered out.** Passing rules (+0.1, valid signatures, etc.) are excluded to keep the focus exclusively on actionable problems.
- **Flawless score banner.** Displays a green verified confirmation when a perfect 10/10 score with 0 penalties is achieved.

---

## 2026-09__1.40 — 2026-09-25

- **Fixed certified domain badge encoding & translated to English.** Restored clean UTF-8 encoding and English text for the 10/10 verified deliverability banner on certified production domains.

---

## 2026-09__1.39 — 2026-09-25

- **Full 8-language UI localization.** Translated every UI element (titles, descriptions, button labels, stopwatch metrics, status texts, error notices, DNS guidelines) across all 8 mandatory languages: English, Russian, Czech, German, Italian, Spanish, French, Polish.
- **Reorganized UI Layout.** Standardized section order:
  1. Section 1 (Top): Automatic Mail-Tester Score (1-click run, delivery stopwatch, live score, full report link).
  2. Section 2 (Middle): Manual Test Email Form (recipient input, sender configuration, custom message, site logo preview).
  3. Section 3 (Bottom): DNS Records Panel (SPF, DKIM with selector picker, DMARC, MX, PTR).
- **Embedded updater & translation clients.** Bundled byte-identical `vladimir-ai-updater.php` and `vladimir-ai-i18n.php` for seamless native WordPress core auto-updates.

---

## 2026-09__1.38 — 2026-09-25

- **One-click Mail-Tester check.** The plugin now builds the Mail-Tester address itself (`test-<9 random characters>@srv1.mail-tester.com`), sends the same rich diagnostic message to it and polls the public report page every three seconds until the verdict appears, giving up after 180 seconds. No API, account, key or third-party library is involved: Mail-Tester's own front page generates that address in the visitor's browser, so the plugin reproduces it server-side. The previous copy-and-paste instructions are gone.
- **Three live figures.** Seconds from dispatch to analysed report, the score out of ten (green from 9, amber from 7, red below) with AUTH / SPAM / LIST flags, and the milliseconds `wp_mail()` itself needed. The two timings measure different things and are deliberately shown apart: only the first one describes the real journey of the message.
- **Big button to the full report** appears as soon as the address is created, so the verdict can be opened on mail-tester.com at any moment.
- **DNS panel.** SPF, DKIM, DMARC, MX and PTR are read straight from the resolvers with no external service. DKIM is recognised both as TXT and as CNAME, because Seznam publishes the provider key as a CNAME. The selector is editable: `dkim` is the server key that Exim/FastPanel uses for site mail, while `mail`, `mailru` or `szn20221014` show the provider key.
- **Shared dispatch path.** The manual form and the Mail-Tester run now go through one function, so both send byte-identical messages and both report the transport time.

---

## 2026-09__1.37 — 2026-09-21

- **Codebase maintenance & independence**: Removed standalone updater dependency, streamlined standalone micro-plugin architecture, synchronized suite versioning.

---

## 2026-09__1.36 — 2026-09-20

- Added substantial diagnostic, server environment, and deliverability compliance text to the email body to achieve an optimal text-to-image ratio and eliminate SpamAssassin `HTML_IMAGE_RATIO` penalty.
- Enhanced site logo embedding with graceful fallback to styled site branding badge when no logo is configured.
- Synchronized rich multipart/alternative plain-text AltBody for complete MIME deliverability.
- Updated direct GitHub updater endpoint and package verification.

---
## 2026-09__1.34 — 2026-09-20

- Replaced the shared suite updater dependency with a plugin-specific update checker.
- Test Email now checks only its own manifest entry and release package.
- Removed the stale six-hour shared manifest cache that could hide a newly published version after pressing **Check again** in WordPress.
- No other plugin version or release is changed.

---
## 2026-09__1.33 — 2026-09-20

- Added a prominent **Open Mail Tester** button that opens the deliverability service in a new tab.
- Replaced the raw HTML textarea with a readable English plain-text message field.
- The outgoing HTML email now inserts the current site logo automatically and includes a large **Open Website** button plus the visible site URL.
- Released only `wp-test-email-micro`; no other plugin version is changed.

---
## 2026-09__1.32 — 2026-09-20

- Restored the green check mark in the WordPress plugin name after the UTF-8 cleanup.

---
## 2026-09__1.31 — 2026-09-20

- Replaced the malformed mixed-encoding source with a UTF-8-only admin screen.
- Made the complete form, status messages, subject, and default HTML message English.
- Simplified the default email to a neutral website check: it contains the site's own URL and its current custom logo (or site icon as a fallback).
- Removed mail-scoring and promotional wording from the default message. Delivery still depends on the site's configured SMTP/PHP mail transport and sender-domain authentication.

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
- Unified update mechanism with GitHub API updater: Update URI: https://vladimir-ai.updates/wp-test-email-micro + ladimir-ai-updater.php.
- Standardized metadata requirements: Requires at least: 6.0 and Requires PHP: 7.4.
- Reorganized codebase into clean modular architecture.
