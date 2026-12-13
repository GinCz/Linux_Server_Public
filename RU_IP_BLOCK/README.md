# RU Block — Server Reachability Checker from Russia

Compares reachability of an **existing TCP port on a public IPv4** from Russian and international networks via Check-Host. Runs from a single Linux server: no dedicated Russian devices are required for basic checks.

**This is an indicator of potential filtering, not proof of RKN blocking and not a VPN functionality test.** A successful TCP connection does not mean the VPN protocol or tunnel data transfer works. Russian Check-Host nodes are mostly located in data centers; results cannot be extrapolated to all residential and mobile ISPs.

## Quick Start

Purpose: one-off check. Environment: Linux, Bash, Python 3.8+, and curl. Where to run: server SSH terminal (such as the VS Code Remote SSH integrated terminal). SFTP/FTP clients do not execute commands. Root is not required.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/RU_IP_BLOCK/run.sh) --public-checks
```

Enter a **full 4-octet IPv4** and an **existing TCP port**. Server names and partial IPs are not guessed. For WireGuard/AmneziaWG on UDP, do not enter a UDP port as TCP: that would test something else. You may check a separate open TCP port on the same IP, though that does not verify UDP/VPN.

Before entering an address, a warning is displayed: the IP and port will be sent to the public Check-Host service and its nodes. The service may retain reports. Keys, passwords, VPN profiles, and logs are never sent. If the address must not be disclosed to a public service, do not run public checks — use your own probing devices instead.

The script is downloaded into a temporary directory and its SHA-256 is verified against the launcher's expected value. The directory is deleted on exit. The launcher on `main` remains trusted mutable code; the hash protects the integrity of the downloaded Python file, not against repository compromise. If nothing is printed, check for a curl error: process substitution does not propagate curl's exit code to Bash.

No packages are installed on the server, and VPN, SSH, firewall, routes, cron, or systemd are not modified. Only temporary files and the results directory `./RU_IP_BLOCK_DATA` in the current working directory are created. Lightweight TCP checks are performed; an optional custom `probe_command` has its own behavior.

## Repeated Checks & Multiple Servers

Purpose: monitor every 5 minutes until Ctrl+C. Environment: Linux/Bash. Where to run: SSH terminal in a writable working directory.

```bash
set -euo pipefail
bash <(curl -fsSL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/RU_IP_BLOCK/run.sh) --public-checks --watch
```

This mode runs in the foreground. Closing SSH may stop it; no automatic startup after reboot is installed. For a persistent service, save and audit a local copy first, then configure supervisor/systemd separately. Do not download mutable code from GitHub every five minutes via cron.

For multiple servers, copy `targets.example.json` to a local `targets.local.json`, replace the placeholder with a real public IP, specify the port, and add objects to `targets`. Names must be unique, using only English letters, digits, `_`, `.`, and `-`. Maximum 20 targets. Do not commit a populated configuration to a public repository.

Purpose: check a local list of servers. Environment: Linux/Bash. Where to run: SSH terminal in the directory containing `targets.local.json`.

```bash
set -euo pipefail
bash <(curl -fsSL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/RU_IP_BLOCK/run.sh) --public-checks --config ./targets.local.json --public-checks --watch
```

Options: `--ip` and `--port` instead of config; `--name`; `--output /absolute/path`; `--interval 300` (minimum 300 seconds pause between completed cycles); `--threshold 3`; `--control example.com:443`; `--help`. Non-interactive runs require `--public-checks`. You may replace the control address with your own independent, reliably reachable TCP service; its unavailability reduces confidence in results.

## Algorithm & Statuses

1. Fetch the current Check-Host node catalog. Select up to three Russian and up to three international nodes with distinct ASNs within each group. Actual counts may be lower.
2. Probe the independent control target `example.com:443` from the selected nodes.
3. Probe each target's IP and TCP port from the same nodes. Wait time is bounded; incomplete, missing, or invalid results become `NO_DATA`.
4. Compare results. A TCP failure counts as evidence of network failure only if the control connection succeeded from that same node.
5. After three consecutive identical statuses, emit `EVENT` when the confirmed state changes, including recovery. Missing data breaks a streak of another status. The first confirmed state also emits an event.

| Status | Meaning |
| --- | --- |
| `TCP_REACHABLE` | All selected Russian nodes (at least two distinct ASNs) and at least one international node connected successfully. VPN is not verified. |
| `RU_RESTRICTION_SUSPECTED` | Failure in at least two Russian ASNs with passing control checks and international reachability. Possible filtering or regional routing issue. |
| `RU_NETWORK_FAILURE` | Such failure detected in only one Russian ASN. |
| `TARGET_OR_ROUTE_FAILURE` | Control-confirmed failures in both Russia and abroad with no successful international connection; check service, firewall, and routes. |
| `PARTIAL_DATA` | At least one Russian connection succeeded, but coverage is insufficient for a full positive result. |
| `INCONCLUSIVE` | Insufficient reliable data, no suitable nodes, API unavailable, or ambiguous results. |

In the console, each node is shown individually: country, ASN, target result, and control result. The `confirmed_status` field in JSON is the last steady state and may differ from the current `status`. Inspect both fields and timestamps rather than relying solely on the older confirmed status.

Exit code 0 means a completed cycle, **not** server reachability. Argument/local write error is 2, Ctrl+C is 130. API failures are recorded as `INCONCLUSIVE` and monitoring continues; retries follow the normal interval without aggressive bursts on rate limits.

## Local Data

- `latest.json`: latest full report, including nodes and public measurement IDs.
- `history.jsonl`: cycle history; rotated to `history.jsonl.1` at 5 MB, replacing any previous archive. Maximum ~10 MB plus one cycle.
- `state.json`: consecutive result counters and steady state. After a long gap (more than two intervals), prior state is not reused.
- `.lock`: OS lock preventing two concurrent processes from sharing one results directory; automatically released on exit or crash.

On Linux, new files are created with a private `077` umask. An existing directory must be owned by you and inaccessible to others. Reports contain real IPs: do not publish them. Use separate `--output` directories for independent runs.

## True VPN Verification: Extension

A complete setup requires at least a Russian residential and mobile network plus an international control point. Probing devices must establish a real VPN session, pass traffic, and prevent direct bypass. Result collection must run independently of the tested VPN, and losing the probing device itself must report "no data".

The optional target field `probe_command` is an argument array for a local command, e.g. `["/opt/vpn-check/probe.sh", "test-profile"]`. It executes **on the monitor host**, without a shell, with a 45-second timeout. stdout/stderr are discarded; never pass secrets as arguments. Exit code 0 means `PASS`, 1 means `FAIL`, and any other code, missing file, or timeout means `NO_DATA`. Without a command, it reports `NOT_CONFIGURED`. This result is displayed separately from the public TCP classification and does not trigger a separate VPN failure event.

Your adapter contract:

1. Use a dedicated test profile and an already prepared isolated namespace/container; do not alter the SSH session route.
2. Verify the specific client's handshake/state, then request two independent URLs through the tunnel.
3. Verify the expected route or external IP; forbid direct fallback.
4. Return 0 only after verifying data transfer; 1 for a confirmed VPN failure; 2 if test preconditions are missing.
5. Store credentials locally and never print them. Leave no background child processes behind.

No ready-made adapter for WireGuard, AmneziaWG, OpenVPN, or Xray is included yet, as it depends on the specific protocol and local profiles. Running from an international server does not turn a local adapter into a Russian vantage point. Do not use untrusted downloaded configs: `probe_command` executes the specified binary with your user privileges.

## Additional Methods & v1 Boundaries

RKN registry checks, DNS/TLS with target SNI, ping, traceroute/MTR, packet loss/speed/MTU, server logs, and metrics help pinpoint root causes. Absence from the registry or a successful ping does not prove VPN functionality. Sending UDP packets without a reply also does not prove blocking.

These methods, a fallback measurement provider, agent infrastructure, dashboard, Telegram/email alerts, and systemd installation are **not implemented in v1**. Implemented features are public TCP monitoring, control checks, history, console steady-state events, and the local test interface. The script does not bypass CAPTCHAs and does not claim to detect all forms of filtering.

Sources & extension references:

- [Check-Host API](https://check-host.net/about/api?lang=en): API used and TCP result formats.
- [Globalping](https://globalping.io/): alternative distributed measurements.
- [RIPE Atlas](https://atlas.ripe.net/docs/apis/rest-api-manual/measurements/creating-measurements/definitions/): routes, DNS, TLS, and other measurement types.
- [OONI Explorer](https://explorer.ooni.org/): network restriction context, not a turnkey private VPN test.
- [Roskomsvoboda: VPN Protocol Blocking Analysis](https://roskomsvoboda.org/ru/analysis/vpn-russia-2023-eng/).

## Development Verification

Purpose: offline regression tests without network requests. Environment: Python 3.8+. Where to run: terminal in the `RU_IP_BLOCK` directory.

```bash
set -euo pipefail
python3 -m unittest -v test_monitor.py
bash -n run.sh
```

A live provider test against a public control target does not confirm reachability of your servers. For that, you need a valid full IP, an existing TCP port, and separately a VPN protocol test.
