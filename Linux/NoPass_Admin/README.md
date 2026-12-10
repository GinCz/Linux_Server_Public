# 🔓 NoPass_Admin — Universal Password-Prompt Removal for Linux Desktops

Отключает надоедливые запросы пароля при администрировании и в браузерах на **Linux Mint (19–22+)**, **Zorin OS (16–18+)**, **Ubuntu (20.04–24.04+)** и **Debian**, **сохраняя основной пароль входа в систему**.

---

## 🚀 Быстрый запуск в 1 команду (на любом ПК)

```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/NoPass_Admin/NoPass_Admin.sh | sudo bash
```

### Откат (вернуть стандартные запросы пароля)
```bash
curl -sL https://raw.githubusercontent.com/GinCz/Linux_Server_Public/main/Linux/NoPass_Admin/NoPass_Admin.sh | sudo bash -s -- --reset
```

---

## ⚙️ Что делает скрипт

1. **Беспарольный `sudo` в терминале:**
   - Создаёт `/etc/sudoers.d/99-nopass-admin` (`0440`) с проверкой через `visudo -cf` для текущего пользователя.
2. **Отключение запросов пароля во всех окнах GUI (`PolicyKit / polkit`):**
   - Поддерживает как **Polkit 0.105** (Linux Mint 19–21, Zorin OS 16–17, Ubuntu 20.04–22.04) через `/etc/polkit-1/localauthority/50-local.d/99-nopass-admin.pkla`, так и **Polkit 0.120+** (Linux Mint 22+, Zorin OS 18+, Ubuntu 24.04+, Debian 12+) через `/etc/polkit-1/rules.d/99-nopass-admin.rules`.
   - Больше не спрашивает пароль при смене языка, управлении службами, установке обновлений, настройке сети, драйверов, Timeshift, GParted и т.д.
3. **Отключение запроса пароля связки ключей (`GNOME Keyring`) во всех браузерах:**
   - Автоматически добавляет `--password-store=basic` в `.desktop`-ярлыки **Brave**, **Google Chrome**, **Chromium**, **CentBrowser**, **Vivaldi**, **Microsoft Edge**, **Opera** и **Yandex Browser** (включая Flatpak/Snap и пользовательские ярлыки).
   - Устанавливает APT-хук `/etc/apt/apt.conf.d/99-nopass-browsers` (`DPkg::Post-Invoke`), который автоматически патчит **любые новые или обновлённые браузеры** сразу после установки.
4. **Пароль входа в систему остаётся на месте:**
   - Пользовательский пароль для экрана входа, блокировки и SSH не удаляется и не изменяется.
