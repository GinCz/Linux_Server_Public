# VS Code + Continue — Setup Guide

> = Rooted by VladiMIR + AI | v.2026.06.01 | github.com/GinCz =

Complete guide for setting up VS Code + Continue on Windows 10/11 with free AI APIs.

---

## What You Get

- AI assistant directly inside VS Code (like GitHub Copilot, for free)
- Remote server connections via SSH
- Agent Mode — AI executes commands on the server (with confirmation)
- GitHub repository workflows
- Code autocomplete

---

## Step 1 — Install VS Code

Download: https://code.visualstudio.com/

---

## Step 2 — Install Extensions

In VS Code press `Ctrl+Shift+X` and install:

| Extension | ID | Purpose |
|-----------|-----|---------|
| **Continue** | `Continue.continue` | AI assistant (main extension) |
| **Remote - SSH** | `ms-vscode-remote.remote-ssh` | Connect to remote servers |
| **Remote Explorer** | `ms-vscode.remote-explorer` | Manage SSH connections |

---

## Step 3 — Get Free API Keys

| Service | Link | Limit |
|---------|------|-------|
| **Groq** | https://console.groq.com/keys | Free, fast |
| **Google Gemini** | https://aistudio.google.com/apikey | Free, 1M token context |
| **Mistral** | https://console.mistral.ai/api-keys | Free tier |
| **OpenRouter** | https://openrouter.ai/keys | Free models (`:free`) |

---

## Step 4 — Configure Continue `config.yaml`

Open: `Ctrl+Shift+P` -> `Continue: Open Config`

Or manually:
```
%APPDATA%\Code\User\globalStorage\continue.continue\config.yaml
```

Paste the configuration from `config.yaml` in this folder, replacing `YOUR_KEY` with your keys.

### Models with Agent Mode Support ✅
- Groq Llama3.3 70b
- NVIDIA Nemotron 120b (OpenRouter)
- Mistral Large
- GPT-4o (OpenAI)

### Chat/Edit Only Models
- Gemini 2.5 Flash
- Claude 3.5 Sonnet (OpenRouter)

---

## Step 5 — Configure SSH Connection to Servers

### Generate SSH Key (PowerShell)
```powershell
ssh-keygen
# Press Enter for all prompts
```

### Copy Public Key to Server
```powershell
type C:\Users\USER\.ssh\id_rsa.pub | ssh root@YOUR_SERVER_IP "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

### SSH Config File
Open: `notepad C:\Users\USER\.ssh\config`

Paste contents (see `ssh_config.example` in this folder).

### Connect in VS Code
`Ctrl+Shift+P` -> `Remote-SSH: Connect to Host` -> select your server

---

## Step 6 — Using Agent Mode

1. Connect to the server via Remote-SSH
2. Click **Open Folder** -> select `/root` or target directory
3. In Continue switch: **Chat -> Agent**
4. Choose a model with Agent support
5. Enter your task — Continue executes with confirmation

### Example Prompt for Agent:
```
Open /root/Linux_Server_Public/blacklist/collect-blacklist.sh
and add a root user check at the beginning of the script
```

---

## Continue Modes

| Mode | Purpose |
|------|---------|
| **Chat** | Questions, code explanations |
| **Edit** | Edit selected code |
| **Agent** | Autonomous task execution on the server |

---

## Useful Hotkeys

| Shortcut | Action |
|----------|--------|
| `Ctrl+Alt+I` | Open Continue chat |
| `Ctrl+Alt+Space` | Force autocomplete |
| `Ctrl+Shift+P` -> `Remote-SSH: Connect` | Connect to server |
