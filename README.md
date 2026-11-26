![Background App Slayer logo](./LOGO.png)

# Background App Slayer (BAS)

**English** | [Bahasa Indonesia](README_ID.md)

**A Magisk / KernelSU module that automatically closes background apps while you game.**
This is a major evolution of the older [SmartAppClose](https://github.com/UNKNUW/SmartAppClose) project.

## What it does

Background App Slayer (BAS) helps you get the most performance and battery life out of your device while gaming. When a game on your game list is running, BAS automatically force-stops background apps so the game gets the RAM and CPU it needs.

Everything is configured through plain text files — no terminal, no code editing, and no reboot needed when you change the configuration.

## Features

- Auto-kill background apps as soon as a listed game is active.
- 3 working modes (see [Modes](#modes)):
  - `1` **Normal** — light and safe.
  - `2` **Aggressive** — closes more apps.
  - `3` **Extreme** — closes everything except the apps protected in `Extreme.txt`.
- ExtraKill: packages listed in `listkill.txt` are always cleaned up, in every mode.
- Text-file configuration in `/data/adb/modules/appslayer/list/`:
  - `gamelist.txt` — games that trigger the killing.
  - `whitelist.txt` — apps that are never closed.
  - `Extreme.txt` — apps protected in Extreme mode (Mode 3).
  - `listkill.txt` — apps that are always force-closed.
- The active mode is set in `/data/adb/modules/appslayer/config_mode/mode.txt` (`1`, `2`, or `3`).
- Activity logging in `/data/adb/modules/appslayer/log/`.
- Action button in your Magisk / KernelSU manager shows the current mode and system info.
- Lightweight: temporary files live on a RAM disk (`/dev`) to reduce storage wear, and detection slows down while the screen is off to save battery.

## Requirements

- A rooted Android device with **Magisk**, **KernelSU**, or **KSU Next**.
- Optional but recommended: the companion **App Slayer** app (`com.appslayer.official`) for notifications, mode control from the app, the "Execute Now" button, and in-app update notifications.

## Installation

1. Flash the module:
   - Open Magisk / KernelSU > Modules > Install from storage.
   - Pick the BAS module ZIP.
   - Reboot.
2. Adjust the configuration in `/data/adb/modules/appslayer/`:
   - `config_mode/mode.txt` — set the mode: `1`, `2`, or `3`.
   - `list/gamelist.txt` — add the package names of your games.
   - `list/whitelist.txt` — add important apps that must stay alive.
   - `list/Extreme.txt` — add apps you want protected in Mode 3.

**Android 11 users:** if the install fails, follow the same workaround used by the previous project: [read here](https://github.com/UNKNUW/SmartAppClose/blob/main/for_Android_11.md).

## Modes

| Mode | Name | Behavior |
|------|------|----------|
| 1 | Normal | Light and safe. Closes background apps outside the whitelist. |
| 2 | Aggressive | Closes more background apps for extra free RAM. |
| 3 | Extreme | Closes **everything** except the apps listed in `Extreme.txt`. |

### A note on Extreme mode

Mode 3 closes every app except the ones in `list/Extreme.txt`. Do **not** delete the default contents of that file — removing protected system apps from it can cause system errors and freezes.

To protect an additional app in Mode 3, add its package name at the very top or the very bottom of `Extreme.txt`.

Use Extreme mode only when you need it, for example before playing a heavy game. Running it all day is not recommended.

## Comparison with SmartAppClose

| Feature | SmartAppClose | BAS v5.1.4 |
|---------|---------------|------------|
| Working modes | None | 3 modes |
| Modular | No | Yes |
| Logging | Minimal | Full |
| Flexibility | Low | High |
| User friendly | Okay | Very |

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for the full version history. The module can also check for updates by itself through `update.json`.

## Support

Found a bug? Report it on Telegram: [t.me/unknuwprojects](https://t.me/unknuwprojects) — please don't take it to a service center.

## License

Licensed under the GNU General Public License v3.0 — see [LICENSE](LICENSE).

> **DO WITH YOUR OWN RISK**
> Whatever happens to your device is your own responsibility.

Happy modding, and enjoy your game!

— @unknuw Projects Team
