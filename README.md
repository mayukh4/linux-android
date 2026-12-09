<div align="center">

# Linux on Android: GPU-Accelerated Desktop and Home Assistant, No Root

**Turn any old Android phone or tablet into a real Linux desktop (XFCE, KDE Plasma, LXQt, MATE) or an always-on Home Assistant server. One command, no root, no PC.**

[![shellcheck](https://github.com/mayukh4/linux-android/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/mayukh4/linux-android/actions/workflows/shellcheck.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: Android](https://img.shields.io/badge/platform-Android%207%2B-3ddc84.svg)](https://termux.dev)
[![Termux](https://img.shields.io/badge/Termux-F--Droid-000000.svg)](https://f-droid.org/en/packages/com.termux/)
[![Stars](https://img.shields.io/github/stars/mayukh4/linux-android?style=flat)](https://github.com/mayukh4/linux-android/stargazers)
[![listed on unshittify.dev](https://unshittify.dev/badge.svg)](https://unshittify.dev/p/linux-android/)

**English** · [中文](README.zh.md)

[![Watch the video walkthrough](https://github.com/user-attachments/assets/bb2efabe-ffff-4098-ba58-45d1e68a6aaf)](https://youtu.be/tYm2rQpkOcg)

▶ **[Watch the full build on YouTube](https://youtu.be/tYm2rQpkOcg)**: every step below, on a real phone.

</div>

---

## Quick start: 3 steps

**1. Install two apps.** [Termux from F-Droid](https://f-droid.org/en/packages/com.termux/) (not the Play Store version) and the [Termux-X11 app](https://github.com/termux/termux-x11/releases) (latest APK from the releases page).

**2. Open Termux and paste this:**

```bash
termux-wake-lock; pkg upgrade -y && curl -fsSL https://raw.githubusercontent.com/mayukh4/linux-android/main/termux-linux-setup.sh | bash
```

Pick a desktop when asked (press Enter for XFCE4). It takes 10–30 minutes.

**3. Start the desktop:**

```bash
bash ~/start-linux.sh
```

Then open the **Termux-X11** app. That's it.

> **Want a smart home server instead?** Same thing, different script:
> ```bash
> termux-wake-lock; pkg upgrade -y && curl -fsSL https://raw.githubusercontent.com/mayukh4/linux-android/main/setup-homeassistant.sh | bash
> ```
> Then `bash ~/start-homeassistant.sh` and open `http://<phone-ip>:8123`. [Details below](#home-assistant-smart-home-server).

If something goes wrong, check [Troubleshooting](#troubleshooting). If this saved you buying a Raspberry Pi, a star helps other people find it.

---

## Contents

- [What you get](#what-you-get)
- [Will it work on my phone?](#will-it-work-on-my-phone)
- [How is this different from Andronix / UserLAnd?](#how-is-this-different-from-andronix--userland)
- [Installation, step by step](#installation-step-by-step)
- [Which desktop should I pick?](#which-desktop-should-i-pick)
- [GPU acceleration (Turnip + Zink)](#gpu-acceleration-turnip--zink)
- [SSH into your phone from a PC](#ssh-into-your-phone-from-a-pc)
- [ADB on the phone itself (no PC)](#adb-on-the-phone-itself-no-pc)
- [Windows apps (Wine)](#windows-apps-wine)
- [Make it look like macOS](#make-it-look-like-macos)
- [Home Assistant smart home server](#home-assistant-smart-home-server)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [Advanced notes](#advanced-notes)
- [Contributing](#contributing)

---

## What you get

| | Linux desktop | Smart home server |
|---|---|---|
| **Script** | `termux-linux-setup.sh` | `setup-homeassistant.sh` |
| **What** | Full GUI desktop on your phone, GPU-accelerated on Snapdragon | Home Assistant Core + optional HACS, running 24/7 |
| **Includes** | XFCE4 / LXQt / MATE / KDE Plasma, Firefox, VLC, Python 3, Git, SSH, optional Wine | Ubuntu container, Python venv, start/stop/upgrade scripts |
| **Good for** | Learning Linux, Python dev, SSH dev box, browsing, media | Smart lights and plugs, automations, dashboards |
| **Time** | 10–30 min | 15–45 min |

Both scripts:
- **No root.** Everything runs as a normal Android app.
- **Safe to re-run.** Anything already installed is skipped; launchers are regenerated.
- **Show live progress.** Each package shows a timer and the latest apt line, so a big download doesn't look like a hang.
- **Log everything** to `~/termux-setup.log`.
- **Run unattended** with flags (`--de kde --no-wine -y`), see [below](#installation-step-by-step).

You can run both on the same phone. They don't conflict.

---

## Will it work on my phone?

You need:
- **arm64 (64-bit)** Android 7+ phone or tablet. Almost everything from the last ~8 years.
- **3 GB+ RAM** (4 GB+ for KDE Plasma)
- **5–10 GB free storage** (more with Wine)
- A **Qualcomm Snapdragon** (Adreno GPU) gets full hardware acceleration. Mali, PowerVR and others work too, with software rendering, so pick XFCE4 or LXQt.

Check your GPU in Termux: `getprop ro.hardware.egl`. If it says `adreno`, you get Turnip acceleration.

### Tested devices

| Device | Android | GPU | What | Notes |
|---|---|---|---|---|
| OnePlus 5T | LineageOS | Adreno 540 | Desktop (XFCE4) | Used in the video |
| OnePlus 7 Pro (GM1917) | 12 | Adreno 640 | Desktop (XFCE4) | [#10](https://github.com/mayukh4/linux-android/issues/10) |
| Samsung Galaxy S25 (SM-S931B) | 16 | Adreno 830 | Desktop | Turnip acceleration works, [#4](https://github.com/mayukh4/linux-android/issues/4) |
| Samsung Galaxy Tab A8 | 14 | Mali | Home Assistant + HACS | [#2](https://github.com/mayukh4/linux-android/issues/2) |

**Ran it on something else?** [Add your device](https://github.com/mayukh4/linux-android/issues/new?template=device_report.yml). A one-line report helps the next person more than you'd think.

---

## How is this different from Andronix / UserLAnd?

Most "Linux on Android" apps run a full distro inside **proot** and show it over **VNC**. That works, but every app goes through a translation layer and the GPU sits idle.

| | **This repo** | Typical proot distro (Andronix, UserLAnd, …) |
|---|---|---|
| Desktop runs as | Native Termux packages | A Linux distro inside proot |
| Display | Termux-X11 (direct X server) | Usually VNC |
| GPU | **Turnip + Zink hardware acceleration** on Adreno | Usually software rendering |
| Root | Not needed | Not needed |
| Cost | Free, MIT, one open bash script you can read | Varies |
| Home Assistant | Included (second script) | No |

Home Assistant is the one place this repo does use proot (an Ubuntu container), because HA needs a glibc Python.

---

## Installation, step by step

The [quick start](#quick-start-3-steps) is all most people need. Here is the same thing with the reasoning.

### 1. Install the apps

| App | Where to get it |
|---|---|
| **Termux** | [F-Droid](https://f-droid.org/en/packages/com.termux/) or [GitHub releases](https://github.com/termux/termux-app/releases). **Not the Play Store**, which is years out of date and can't install current packages. |
| **Termux-X11** | [GitHub releases](https://github.com/termux/termux-x11/releases), latest APK |

Grant both apps the permissions they ask for.

### 2. Upgrade Termux first

```bash
termux-wake-lock
pkg upgrade -y
```

`termux-wake-lock` keeps Android from suspending Termux when the screen turns off mid-install. `pkg upgrade` brings the base system up to date first, which avoids a known `libpcre` / `libandroid-selinux` crash. If the upgrade asks about config files, press Enter for the default.

### 3. Run the script

```bash
curl -fsSL https://raw.githubusercontent.com/mayukh4/linux-android/main/termux-linux-setup.sh | bash
```

It asks two things: which desktop, and whether you want Wine. Everything else is automatic.

Prefer to read it before running it? Good habit:

```bash
curl -O https://raw.githubusercontent.com/mayukh4/linux-android/main/termux-linux-setup.sh
less termux-linux-setup.sh
bash termux-linux-setup.sh
```

<details>
<summary><b>Unattended install (no questions)</b></summary>

```bash
curl -fsSL https://raw.githubusercontent.com/mayukh4/linux-android/main/termux-linux-setup.sh | bash -s -- --de kde --no-wine -y
```

| Flag | Meaning |
|---|---|
| `--de xfce\|lxqt\|mate\|kde` | Desktop to install (default `xfce`) |
| `--wine` / `--no-wine` | Windows app support (default: no) |
| `-y`, `--yes` | Don't ask anything |
| `-h`, `--help` | Show all options |

`setup-homeassistant.sh` takes `--hacs` / `--no-hacs` and `-y` the same way.
</details>

### 4. Start and stop the desktop

```bash
bash ~/start-linux.sh    # then open the Termux-X11 app
bash ~/stop-linux.sh
```

### What gets installed

| Component | Details |
|---|---|
| **Termux-X11** | Display server that renders the desktop on screen |
| **Desktop environment** | XFCE4, LXQt, MATE, or KDE Plasma |
| **Mesa + Zink** | OpenGL on top of Vulkan, for GPU-accelerated graphics |
| **Turnip** | Open-source Vulkan driver for Qualcomm Adreno (if detected) |
| **D-Bus** | Session bus every desktop's settings daemon needs |
| **PulseAudio** | Audio |
| **Firefox, VLC** | Browser and media player |
| **Git, wget, curl, Python 3 + pip** | Developer basics |
| **OpenSSH** | SSH server and client |
| **Wine** *(optional)* | Windows x86 apps via Hangover + Box64 |

---

## Which desktop should I pick?

| # | Desktop | Best for | Resource use |
|---|---|---|---|
| 1 | **XFCE4** *(default)* | Most people. Fast, customizable, macOS-style dock | Low–Medium |
| 2 | **LXQt** | Old or low-RAM phones (2–3 GB) | Very low |
| 3 | **MATE** | Classic desktop feel | Medium |
| 4 | **KDE Plasma** | Powerful phones only, Windows 11 style | High |

Not sure? **XFCE4.**

---

## GPU acceleration (Turnip + Zink)

The script detects the GPU from hardware properties, not the brand name. Samsung ships both Adreno and Mali phones depending on region, so the brand tells you nothing.

- **Qualcomm Adreno (Snapdragon):** the open-source **Turnip** Vulkan driver plus **Zink** (OpenGL on Vulkan). Near-native performance.
- **Mali / others:** **Zink + SwRast** (software Vulkan). Works, but stick to XFCE4 or LXQt.

Zink comes from Termux's own `mesa` package (`$PREFIX/lib/dri/zink_dri.so`, shipped since Mesa 23). The script only falls back to the third-party `mesa-zink` build if your Mesa lacks Zink or you already have `mesa-zink` from an earlier run. The two stacks ship the same filenames and can't be mixed.

The GPU environment lives in `~/.config/linux-gpu.sh` and is loaded on every `start-linux.sh`. Check what you're actually getting, from a terminal inside the desktop:

```bash
vulkaninfo --summary | head -30                       # which Vulkan driver loaded
glxinfo -B | grep -i "renderer\|opengl version"       # should say "zink"
```

---

## SSH into your phone from a PC

OpenSSH is already installed. In Termux (the normal app, not inside the desktop):

```bash
sshd                                  # start the server
passwd                                # set a password
whoami                                # your username, e.g. u0_a123
ip addr show wlan0 | grep 'inet '     # your IP, e.g. 192.168.1.42
```

From your PC:

```bash
ssh u0_a123@192.168.1.42 -p 8022
```

Termux uses **port 8022**, not 22 (ports below 1024 need root).

<details>
<summary>Shorter login, file transfer, keep sshd running, key auth</summary>

**`~/.ssh/config` on your PC:**

```
Host myphone
    HostName 192.168.1.42
    User u0_a123
    Port 8022
```

Then just `ssh myphone`.

**Copy files:**

```bash
scp -P 8022 myfile.txt u0_a123@192.168.1.42:~/     # PC → phone
scp -P 8022 u0_a123@192.168.1.42:~/somefile.txt ./  # phone → PC
```

Any SFTP client (FileZilla, Cyberduck) works on the same IP and port.

**Start sshd whenever Termux opens:**

```bash
echo 'sshd 2>/dev/null' >> ~/.bashrc
```

**Passwordless login:** on your PC, `ssh-keygen -t ed25519`, then `ssh-copy-id -p 8022 u0_a123@192.168.1.42`.
</details>

---

## ADB on the phone itself (no PC)

Termux can run `adb` against **its own phone** over Android's Wireless debugging (Android 11+). Useful for fixing the [phantom process killer](#troubleshooting) without a computer, granting permissions, or scripting the phone from Termux.

```bash
pkg install android-tools
```

1. Turn on **Developer options → Wireless debugging** (your phone must be on Wi-Fi).
2. Tap **Pair device with pairing code**. Use split-screen (or a floating window) so you can see the code and Termux at the same time.
3. In Termux, with the port and code shown on that screen:
   ```bash
   adb pair localhost:<pairing-port> <code>
   adb connect localhost:<port shown on the Wireless debugging screen>
   adb shell
   ```

You now have a shell-level ADB session on the phone, from the phone.

---

## Windows apps (Wine)

If you said yes to Wine, you get **Hangover Wine** with **Box64**, which translates Windows x86 calls to ARM64. Simple tools and utilities tend to work; heavy software and games usually don't. Run `winecfg` from a terminal inside the desktop, or use the Wine Config shortcut.

---

## Make it look like macOS

XFCE already comes with the Plank dock. Add a macOS-style theme and icons from a terminal inside the desktop:

```bash
pkg install papirus-icon-theme
mkdir -p ~/.themes ~/.local/share/plank/themes
curl -fsSL https://raw.githubusercontent.com/vinceliuice/WhiteSur-gtk-theme/master/release/WhiteSur-Dark.tar.xz | tar -xJ -C ~/.themes
cp -r ~/.themes/WhiteSur-Dark/plank ~/.local/share/plank/themes/WhiteSur-Dark

xfconf-query -c xsettings -p /Net/ThemeName     -s WhiteSur-Dark
xfconf-query -c xfwm4     -p /general/theme     -s WhiteSur-Dark
xfconf-query -c xsettings -p /Net/IconThemeName -s Papirus-Dark
```

For the dock theme, Ctrl + right-click Plank → Preferences → Theme → WhiteSur-Dark. Swap `Dark` for `Light` if you prefer. Theme by [vinceliuice/WhiteSur-gtk-theme](https://github.com/vinceliuice/WhiteSur-gtk-theme).

---

## Home Assistant smart home server

Turn your old phone into an **always-on smart home hub** for Wi-Fi lights, plugs and other devices, reachable from any browser on your network. Home Assistant Core runs in a lightweight Ubuntu container (proot-distro). No root, no cloud needed for local devices.

### Install

```bash
termux-wake-lock; pkg upgrade -y && curl -fsSL https://raw.githubusercontent.com/mayukh4/linux-android/main/setup-homeassistant.sh | bash
```

Unattended: `... | bash -s -- --hacs -y`. Takes **15–45 minutes**; the slow part is compiling HA's Python dependencies.

### Start, stop, upgrade

```bash
bash ~/start-homeassistant.sh
bash ~/stop-homeassistant.sh
bash ~/upgrade-homeassistant.sh   # newest version your container's Python supports
```

Then open **`http://<your-phone-ip>:8123`** from any device on your Wi-Fi (`ip addr show wlan0 | grep 'inet '` gives the IP). The first launch takes **5–10 minutes**; you create your admin account in the browser.

### Keep it running 24/7

Android kills backgrounded Termux processes unless you hold a wake lock:

```bash
# Run in the background
termux-wake-lock
nohup bash ~/start-homeassistant.sh > ~/hass.log 2>&1 &

# Or start it every time Termux opens
echo 'termux-wake-lock && nohup bash ~/start-homeassistant.sh > ~/hass.log 2>&1 &' >> ~/.bashrc
```

Leave it on a charger and it's a dedicated server. Also turn off battery optimisation for Termux (Settings → Apps → Termux → Battery → Unrestricted).

### What it can control

| Device type | Examples | How it connects |
|---|---|---|
| Wi-Fi smart lights | TP-Link Kasa, Govee, LIFX | Direct IP on your network |
| Wi-Fi smart plugs | TP-Link Kasa, Wemo | Direct IP on your network |
| Cloud devices | Tuya / Smart Life, Govee | Cloud API |
| Bluetooth devices | Thermometers, trackers, locks | Via an [ESPHome Bluetooth proxy](#bluetooth-sensors-and-zigbee) |
| Zigbee | Bulbs, sensors, switches | Via a [network Zigbee coordinator](#bluetooth-sensors-and-zigbee) |

### Limitations on Android

- **No direct Bluetooth.** HA reaches Bluetooth through BlueZ, which Termux and proot can't access. Use a Bluetooth proxy, see below.
- **No USB dongles.** Zigbee/Z-Wave USB sticks need root and kernel support. Use a network coordinator instead.
- **No auto-discovery (mDNS).** Android 10+ blocks `/proc/net/dev`, which breaks Zeroconf. Add devices by IP or cloud integration.
- **No add-ons.** This is HA Core, not HA OS, so Docker-based add-ons don't run. The 2000+ core integrations and HACS do.

### Bluetooth, sensors and Zigbee

- **Bluetooth: ESPHome Bluetooth proxy.** Flash a ~$5 ESP32 with [ESPHome's Bluetooth proxy](https://esphome.io/components/bluetooth_proxy.html) (one click from the browser at [esphome.github.io/bluetooth-proxies](https://esphome.github.io/bluetooth-proxies/)). It joins your Wi-Fi and HA picks it up through the ESPHome integration. Range is better than a phone's anyway.
- **The phone's own sensors:** install the [Home Assistant Companion app](https://companion.home-assistant.io/) on the same phone and point it at `http://127.0.0.1:8123`. Battery, charging state, Wi-Fi, light sensor and more show up as entities. Its Beacon Monitor sensor also reports iBeacons the phone sees.
- **Zigbee without USB:** a network coordinator (SMLIGHT SLZB-06, TubesZB and similar) connects over Ethernet/Wi-Fi. In ZHA, use `socket://<coordinator-ip>:6638` as the serial path.

### HACS (community store)

[HACS](https://www.hacs.xyz) adds community integrations, themes and dashboard cards. The setup script offers to install it.

> **Install HACS before any other custom integration.** If `custom_components/` already contains hand-installed integrations, remove them first, otherwise HACS can end up broken.

To install it later by hand:

```bash
proot-distro login ubuntu -- sh -c "cd ~/hass-config && wget -O - https://get.hacs.xyz | bash -"
```

Restart Home Assistant, then **Settings → Devices & Services → + Add Integration → HACS**, tick the acknowledgements and authorize with GitHub. [HACS configuration docs](https://www.hacs.xyz/docs/use/configuration/basic/).

### Adding devices

**TP-Link Kasa:** note the device IP in the Kasa app (Device Settings → Device Info), then in HA **Settings → Devices & Services → + Add Integration → TP-Link Kasa Smart** and enter the IP. Since mDNS doesn't work on Android, always add by IP.

**Tuya / Smart Life:** create a free account at [iot.tuya.com](https://iot.tuya.com) → **Cloud Project** (pick your data center, add the **Smart Home** API) → **Devices → Link Tuya App Account** and scan the QR code with the Smart Life app. Then in HA add the **Tuya** integration with your Access ID and Secret.

### Why am I on an older Home Assistant version?

`pip` installs the newest release whose `requires-python` your container's Python satisfies, then stops. It is not a failed install:

| Container Python | Newest Home Assistant you can run |
|---|---|
| 3.12 | 2025.1.x |
| 3.13.0 – 3.13.1 | 2025.5.x |
| 3.13.2+ | **2026.2.x** |
| 3.14.2+ | 2026.3 and later |

`proot-distro install ubuntu` tracks a rolling Ubuntu release, so your Python depends on when you installed. `bash ~/upgrade-homeassistant.sh` prints your Python version and tells you if you've hit the ceiling.

<details>
<summary>Advanced: get past the ceiling with a newer Python</summary>

Not automated, because it replaces the interpreter under a working install. Back up `~/hass-config` first.

```bash
proot-distro login ubuntu

# 1. Fetch a standalone CPython 3.14 (no PPA, no compiling)
curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"
uv python install 3.14

# 2. Build a fresh venv on it, leaving the old one in place
uv venv --python 3.14 ~/hass-venv-314
~/hass-venv-314/bin/python -m pip install --upgrade pip wheel setuptools
uv pip install --python ~/hass-venv-314/bin/python homeassistant

# 3. Test it against your existing config before switching over
~/hass-venv-314/bin/hass -c ~/hass-config
```

If it starts cleanly, point `~/start-homeassistant.sh` at `hass-venv-314/bin/hass`. If not, your old `~/hass-venv` is untouched.

Home Assistant Core (the Python/venv method) was [deprecated upstream in 2025](https://www.home-assistant.io/blog/2025/05/22/deprecating-core-and-supervised-installation-methods-and-32-bit-systems/). It still works and still gets releases; it just isn't officially supported. On a phone it's the only realistic option, since HA OS and HA Container need Docker or bare metal.
</details>

---

## Troubleshooting

**Stuck at step 9 ("Creating startup scripts") / "No valid command specified"**
A bug in versions from late October to December 2026: a comment inside the launcher template ran `termux-x11` while the script was writing it, which never returns. Fixed now. Press `Ctrl+C`, then download a fresh copy and re-run it. Everything already installed is skipped:

```bash
curl -fsSL https://raw.githubusercontent.com/mayukh4/linux-android/main/termux-linux-setup.sh | bash
```

**The install looks stuck on some other step**
Big packages (KDE Plasma, Firefox, Wine) are hundreds of MB and can take 10+ minutes. If the line next to the timer keeps changing, it's working. If nothing moves for 5 minutes the script warns you. Then:
- Keep Termux in the foreground with the screen on, and make sure `termux-wake-lock` is active.
- Watch the live log from a second Termux session (swipe from the left edge → New session): `tail -f ~/termux-setup.log`
- `Ctrl+C` and re-run. Installed packages are skipped.
- Slow mirror? Pick another with `termux-change-repo`.

**Termux closes with "[Process completed (signal 9)]" (Android 12+)**
Android's "phantom process killer" kills processes Termux starts. On **Android 14+**: *Developer options → Disable child process restrictions*. On **Android 12–13**, run this once, either from a PC with [ADB](https://developer.android.com/tools/adb) or [from Termux itself](#adb-on-the-phone-itself-no-pc):

```bash
adb shell "/system/bin/device_config set_sync_disabled_for_tests persistent; /system/bin/device_config put activity_manager max_phantom_processes 2147483647"
```

**Script exits mid-install without a clear error**
Check `~/termux-setup.log`. Every package result is logged; the last lines name the one that failed.

**"library not found" / "cannot link executable" during install**
The libpcre crash. Close Termux completely, reopen it, run `pkg upgrade -y`, then re-run the script.

**Desktop doesn't appear after `start-linux.sh`**
Open the Termux-X11 app. The desktop renders there, not in the Termux terminal.

**Black screen in Termux-X11**
`bash ~/stop-linux.sh`, then `bash ~/start-linux.sh`. KDE Plasma takes 20–30 seconds longer than the others on first boot.

**"Unable to contact settings server" / "Failed to connect to socket .../dbus-XXXX: Connection refused"**
No D-Bus session bus, or a dead socket from a force-killed session. Current `start-linux.sh` clears the stale state and starts a fresh bus. On an older install, re-run `termux-linux-setup.sh` to regenerate the launchers, or by hand:

```bash
pkg install dbus
pkill -9 -f dbus-daemon
rm -rf ~/.dbus "$PREFIX"/tmp/dbus-*
mkdir -p "$PREFIX/var/run/dbus"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$PREFIX/var/run/dbus/session_bus_socket"
dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" --nopidfile --fork
```

**Vulkan / Mesa errors: "Conflicts: vulkan-loader-android" or "trying to overwrite libvulkan_freedreno.so"**
Fixed in the current script, which installs `vulkan-loader-generic` and sticks to one Mesa stack. On an older install GPU acceleration probably still worked; those errors were loud but not fatal. Re-running the script cleans it up.

**"unmet dependencies" or "Conflicts" on some other package**
Open an issue with the log, your device model and Android version.

**Audio not working**
Wait 5–10 seconds after the desktop appears; PulseAudio takes a moment the first time.

**SSH "connection refused"**
Make sure `sshd` is running (`pgrep sshd`), and that you're using port 8022.

**Wine doesn't launch**
Wine needs a running desktop. Start it first, then run `winecfg` from a terminal inside it.

**Home Assistant: `pip install homeassistant` fails with compilation errors**
A build dependency is missing. `proot-distro login ubuntu`, check `python3-dev`, `libffi-dev`, `libssl-dev` and `cargo` are installed, then `~/hass-venv/bin/pip install homeassistant`.

**Home Assistant: dashboard not loading on port 8123**
First launch takes 5–10 minutes. Run `bash ~/start-homeassistant.sh` in the foreground and watch the output. Phone and browser must be on the same Wi-Fi.

**Home Assistant: "address already in use"**
Another instance is running. `bash ~/stop-homeassistant.sh` first.

**Home Assistant: devices not discovered automatically**
Expected on Android 10+ (no mDNS). Add devices by IP or through a cloud integration.

---

## FAQ

**Do I need root?** No. Neither script uses root.

**Does it work on Samsung / Pixel / Xiaomi / tablets?** Any arm64 Android 7+ device with 3 GB+ RAM should work. Snapdragon gets hardware acceleration; others get software rendering. See [tested devices](#tested-devices).

**Can I use the Play Store version of Termux?** No. It's been out of date for years. Use F-Droid or [GitHub releases](https://github.com/termux/termux-app/releases).

**Keyboard, mouse, external monitor?** Yes. Bluetooth or USB keyboards and mice work in Termux-X11, and phones with DisplayPort over USB-C (or Samsung DeX) can put the desktop on a monitor.

**Can I run Ubuntu / Debian / Arch instead?** The desktop script uses native Termux packages on purpose, because that is what makes GPU acceleration work. If you specifically need a glibc distro, `proot-distro` is the way, but expect software rendering.

**How do I uninstall?** `bash ~/stop-linux.sh`, then `pkg uninstall <name>`, or clear Termux's app data to start fresh. For Home Assistant: `proot-distro remove ubuntu` and delete `~/hass-config`.

**What can I actually do with it?** Learn Linux without buying a PC, run Python projects, use the phone as an SSH dev box, serve files on your network, or run Home Assistant 24/7 on a charger. There's a small Flask demo in [`examples/`](examples/).

---

## Advanced notes

<details>
<summary>Customize GPU flags</summary>

`~/.config/linux-gpu.sh` is sourced on every desktop start. Common tweaks:

```bash
export GALLIUM_DRIVER=llvmpipe        # force software rendering (debugging)
export MESA_DEBUG=1                   # Mesa debug output
export MESA_GL_VERSION_OVERRIDE=3.3   # change the reported OpenGL version
```
</details>

<details>
<summary>Auto-start the desktop when Termux opens</summary>

```bash
echo 'bash ~/start-linux.sh' >> ~/.bashrc
```
</details>

<details>
<summary>How the conflict-safe installer works</summary>

Termux has packages that hard-conflict (`vulkan-loader-android` and `vulkan-loader-generic` declare a mutual `Conflicts`). Plain `apt-get` fails on those and would end the script mid-run. `safe_install_pkg` reads each package's metadata first:

1. **Already installed or already provided** → skip. `vulkan-loader-generic` *provides* `vulkan-loader-android`.
2. **Version constraints are honoured.** `Conflicts: ndk-sysroot (<< 23b-6)` only applies below `23b-6`, checked with `dpkg --compare-versions`.
3. **Replacements go through.** A package that `Replaces:`/`Provides:` what it conflicts with is a supported swap; apt handles it.
4. **Genuine conflicts are skipped** with a warning, and the script carries on.
</details>

<details>
<summary>Custom Termux paths</summary>

Nothing hardcodes `/data/data/com.termux/...`; the scripts use `$PREFIX` and `$HOME`. So they also work on non-standard installs such as Termux on a secondary Android user profile.
</details>

---

## Contributing

PRs and issues welcome. Most useful of all are reports from hardware I don't have. [Add your device](https://github.com/mayukh4/linux-android/issues/new?template=device_report.yml), or [file a bug](https://github.com/mayukh4/linux-android/issues/new?template=bug_report.yml) with `~/termux-setup.log` attached. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [changelog](CHANGELOG.md).

**Translations:** [中文](README.zh.md). Others are welcome: open a PR with a `README.<lang>.md` and I'll link it.

## Support this project

If this saved you buying a Raspberry Pi, you can [sponsor the work on GitHub](https://github.com/sponsors/mayukh4). Starring the repo helps too, since that's what puts it in front of the next person trying to do this.

## License

MIT. Use and modify freely.
