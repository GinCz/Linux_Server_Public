# XRAY / REALITY — Known Issues

## 2026-08-24 — 3x-ui v3.6.0 / v3.7.0 (Xray-core v26.7.11+) Requires Explicit minClientVer = 0.0.0

> ⚠️ **RULE:** In 3x-ui 3.6.0 / 3.7.0+, every Reality inbound configuration MUST explicitly set `minClientVer = 0.0.0`.

## 2026-08-07 — Xray-core v26.7.11+ Breaks Connections for Older Clients (minClientVer)

**Symptom:**
After updating Xray-core (via 3x-ui, core updated to `v26.7.28`), clients (mobile and desktop) fail to connect to the REALITY inbound. Both mobile and desktop experience timeouts/rejections during the TLS handshake. Previous similar updates caused the same issue, requiring a core rollback.

**Root Cause:**
Starting with Xray-core `v26.7.11`, the behavior of the `minClientVer` field in REALITY settings changed. When left empty, the server no longer treats it as "unrestricted" — instead, a built-in default of `26.3.27` is applied. Any client with an older internal core below this version is rejected. In the 3x-ui panel, the field looks empty, but actually displays a `26.3.27` placeholder that the engine enforces at runtime.

**Where to Check in 3x-ui Panel:**
`Edit Inbound` -> `Security` tab (Reality) -> `Min Client Version` (`minClientVer`).

**Fix (Verified on retired-AWS-node):**
1. Open the x-ui panel -> target inbound -> `Edit` -> `Security`.
2. In `Min Client Version`, explicitly enter: `0.0.0`
3. Leave `Max Client Version` empty.
4. Save.

**Important:** The change applies on the fly — no Xray/service restart was required, and clients connected immediately after saving.

**Affected Servers:**
Verified and fixed on retired-AWS-node. Ensure this field is checked on all other Xray/3x-ui nodes before updating Xray-core to v26.7.11 or higher — otherwise clients will experience the same connection drop.

**Sources:**
- 3x-ui v3.6.0 changelog: bundled core moved to xray-core v26.7.28, breaking change note re: minClientVer / Final Mask.
- Community reports on 3x-ui Reality troubleshooting confirming the `minClientVer` default behavior change.

---

## 2026-09-23 — Properly Changing 3X-UI Panel Username & Password (Bcrypt Hashing)

**Symptom:**
Attempting to change the password by writing plaintext directly into the SQLite database `/etc/x-ui/x-ui.db` (`UPDATE users SET password='...'`) causes the web panel to fail with:
> ❌ *Invalid credentials.*

**Root Cause:**
Modern `3X-UI` versions (v2.4+) store administrator passwords exclusively as **bcrypt hashes** (`$2a$10$...`). A direct SQL `UPDATE` writes plaintext, which the web UI cannot match against the entered password.

**Correct Method (CLI via Binary):**
To properly generate a bcrypt hash and apply settings, invoke the built-in 3x-ui binary module:

```bash
# 1. Set new username and password (automatically computes bcrypt):
/usr/local/x-ui/x-ui setting -username "<USERNAME>" -password "<PASSWORD>"

# 2. Restart service to apply changes:
systemctl restart x-ui

# 3. Verify hash in SQLite:
sqlite3 /etc/x-ui/x-ui.db "SELECT id, username, password FROM users;"
# (The password column must show a hash like $2a$10$...)
```

**Alternative Method via Interactive Menu:**
1. Run `x-ui` in the server console.
2. Select `7. Reset Username & Password`.
3. Enter the new username and password.
4. Confirm panel restart.
