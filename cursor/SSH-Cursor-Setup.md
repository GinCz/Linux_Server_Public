# Cursor SSH Setup — 222-DE-NetCup
> v2026-04-02 | = Rooted by VladiMIR | AI =

---

## 🎯 Goal
Connect Cursor IDE on Windows to server **222-DE-NetCup** (xxx.xxx.xxx.222) via SSH on port 2222,
and through it (ProxyJump) to all other servers on port 22.

---

## 🖥 Servers

| Host | IP | Port | Panel |
|------|----|------|-------|
| 222-DE-NetCup | xxx.xxx.xxx.222 | **2222** | FASTPANEL |
| fastvds (109) | xxx.xxx.xxx.109 | 22 | FASTPANEL |
| edge nodes | various | 22 | via ProxyJump |

---

## ❌ Issues Encountered & Resolutions

### Issue 1 — SSH Listened Only on IPv6 `[::]`, Not `0.0.0.0`
**Symptom:** `Connection refused` when connecting from Windows
```
ssh: connect to host xxx.xxx.xxx.222 port 2222: Connection refused
```
**Root Cause:** `ssh.socket` (systemd) manages ports on Ubuntu 24 instead of `sshd_config`.
By default it listened only on `[::]` without an explicit `0.0.0.0`.

**Resolution:**
```bash
mkdir -p /etc/systemd/system/ssh.socket.d/
cat > /etc/systemd/system/ssh.socket.d/listen.conf << 'EOF'
[Socket]
ListenStream=
ListenStream=22
ListenStream=2222
ListenStream=0.0.0.0:22
ListenStream=0.0.0.0:2222
EOF

systemctl daemon-reload
systemctl restart ssh.socket
systemctl restart sshd
```
**Verification:**
```bash
ss -tlnp | grep -E ':22|:2222'
# Should show 4 lines: 0.0.0.0:22, 0.0.0.0:2222, [::]:22, [::]:2222
```

---

### Issue 2 — UFW Was Not Open for Port 2222
**Symptom:** Connection refused even after socket configuration

**Resolution:**
```bash
ufw allow 2222/tcp
ufw allow 22/tcp
ufw status
```

---

### Issue 3 — Wrong Key Filename in SSH Config
**Symptom:** `ssh-keygen: id_ed25519_222: No such file or directory`

**Root Cause:** The Windows SSH config referenced a non-existent `id_ed25519_222` file

**Resolution:** Restore the correct filename or generate a new key (see below)

---

### Issue 4 — Windows Public Key Was Not Added to authorized_keys
**Symptom:** Cursor hung on `Waiting for SSH handshake`, PowerShell prompted for a password
```
debug1: Authentications that can continue: publickey,password
debug1: Next authentication method: password
```
**Root Cause:** The `id_ed25519.pub` file on Windows turned out to be the **server's own key** (`root@222-DE-NetCup`),
not the Windows machine's key — it had been copied from the server earlier.

**Resolution:** Generate a new key on Windows:
```powershell
ssh-keygen -t ed25519 -C "VladiMIR-Windows" -f "$HOME\.ssh\id_ed25519_win"
cat "$HOME\.ssh\id_ed25519_win.pub"
```
Add on the server:
```bash
echo "ssh-ed25519 <YOUR_PUBLIC_KEY> VladiMIR-Windows" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

---

## ✅ Final Working Configuration

### /etc/ssh/sshd_config on 222-DE-NetCup
```
Port 22
Port 2222
```

### /etc/systemd/system/ssh.socket.d/listen.conf
```ini
[Socket]
ListenStream=
ListenStream=22
ListenStream=2222
ListenStream=0.0.0.0:22
ListenStream=0.0.0.0:2222
```

### C:\Users\USER\.ssh\config on Windows
```
Host netcup
    HostName xxx.xxx.xxx.222
    User root
    Port 2222
    IdentityFile C:\\Users\\USER\\.ssh\\id_ed25519_win

# All other servers connect through netcup (ProxyJump)
Host fastvds node1 node2
    User root
    Port 22
    IdentityFile C:\\Users\\USER\\.ssh\\id_ed25519_win
    ProxyJump netcup
```

---

## 🔑 Keys on Server (~/.ssh/authorized_keys)
See `cursor/authorized_keys.md`

---

## 📋 Useful Diagnostic Commands

```bash
# Check which ports SSH is listening on
ss -tlnp | grep -E ':22|:2222'

# Check sshd_config
grep -E '^Port|^ListenAddress|^AddressFamily' /etc/ssh/sshd_config

# Check socket config
cat /etc/systemd/system/ssh.socket.d/listen.conf

# Check UFW
ufw status

# Check authorized_keys
cat ~/.ssh/authorized_keys
```

```powershell
# Test connection from Windows
ssh -v -p 2222 -i "$HOME\.ssh\id_ed25519_win" root@xxx.xxx.xxx.222

# List keys on Windows
dir $HOME\.ssh\
```
