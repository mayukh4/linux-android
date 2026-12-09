# Changelog

Notable changes to the two setup scripts. Dates are when the change landed on `main`.

## Unreleased

- **Fixed: install hangs at step 9 ("Creating startup scripts") with "No valid command specified".** A comment inside the `start-linux.sh` template quoted commands in backticks. The template is an unquoted heredoc, so bash ran `pulseaudio --start`, `pactl` and `termux-x11` while *writing* the file, and `termux-x11` never returns. ([#7](https://github.com/mayukh4/linux-android/issues/7), [#10](https://github.com/mayukh4/linux-android/issues/10); thanks @oliveruh for finding it)
- CI now lints every unquoted heredoc for backticks and `$( )`, and generates all launchers with stub commands to prove nothing runs at install time (`tests/`).
- README rewritten around a 3-step quick start, with tested devices, a comparison with proot/VNC setups, ADB on the phone itself without a PC ([#11](https://github.com/mayukh4/linux-android/issues/11)), Bluetooth/Zigbee options for Home Assistant, and a macOS-style theme recipe ([#12](https://github.com/mayukh4/linux-android/issues/12)).
- New "Works on my device" issue template.

## 2026-11-09

- One-line install: `curl … | bash`, with `--de`, `--wine/--no-wine`, `--hacs/--no-hacs` and `-y` for unattended runs.
- Live install progress: elapsed timer plus the latest apt line, and a warning after 5 minutes with no output.
- apt calls retry and time out on a stalled mirror instead of hanging.

## 2026-10-23

- Fixed device info showing blank values when `getprop` returns nothing (@RafayGhafoor, [#6](https://github.com/mayukh4/linux-android/pull/6)).
- PulseAudio startup is time-bounded so a wedged audio HAL can't block the desktop.

## 2026-08-26

- Fixed Vulkan/Mesa install failures: versioned conflicts are evaluated properly, `vulkan-loader-generic` replaces `vulkan-loader-android`, and one Mesa stack is used instead of two that overwrite each other ([#4](https://github.com/mayukh4/linux-android/issues/4)).
- Fixed "Unable to contact settings server": `dbus` is installed and `start-linux.sh` starts a clean session bus ([#5](https://github.com/mayukh4/linux-android/issues/5)).
- Home Assistant: optional HACS install, `upgrade-homeassistant.sh`, and the installer reports which HA version your container's Python allows ([#2](https://github.com/mayukh4/linux-android/issues/2)).
- shellcheck CI, issue templates, license.

## 2026-04-30

- Chinese README (@pdone, [#3](https://github.com/mayukh4/linux-android/pull/3)).

## 2026-03-01

- First release: Linux desktop script and Home Assistant script.
