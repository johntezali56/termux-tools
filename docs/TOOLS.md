# Tools

`shizuku-menu` opens the menu. `shizuku-menu <tool> [options]` runs one directly.

## Setup and elevation
```bash
shizuku-menu rish            # install Shizuku's rish + rish_shizuku.dex into Termux
shizuku-menu elevate grant   # extra permissions (asks first)
shizuku-menu elevate status
shizuku-menu elevate undo
shz id                       # run any command at adb level
```
`rish` looks in the installed Shizuku app first, then in your Download folder.
`elevate grant` gives Termux: change secure settings, system dumps and logs, usage stats, all files access, draw over apps, no battery limit, and no background-process killing. Every script you run in Termux gets these too.

This is adb level, not root: other apps' private data stays closed, and Shizuku has to be started again after a reboot.

## Offline activation
For Shizuku builds with an offline start (such as Shizuku-m 13.6.0.r2), which pins ADB to port 5555:
```bash
shizuku-menu offline prepare   # while Shizuku is running
shizuku-menu offline           # is offline start possible?
shizuku-menu offline start     # start Shizuku over 127.0.0.1:5555 (pkg install android-tools)
```
The first start still needs wireless debugging while online. If your phone closes port 5555 on reboot, you have to do that again.
While port 5555 is open, other devices on the same Wi-Fi can try to connect. Only approve prompts you started yourself.

## Cache cleaner
```bash
clearcache              # user-installed apps
clearcache --all        # include system apps
clearcache --dry-run    # preview, delete nothing
clearcache --no-trim    # skip the system-wide trim
clearcache --fast       # no per-app animation
CC_TIMEOUT=15 clearcache   # wait longer per app
```
1. **External cache** (`Android/data/<app>/cache`) is measured and deleted app by app.
2. **Private cache** is tried app by app with `pm clear --cache-only` (Android 14+). Many phones don't let the shell do this; after three misses in a row it stops trying.
3. **Trim:** `pm trim-caches` asks Android to drop private caches. This covers **all apps, including system apps**, even without `--all`. Use `--no-trim` to avoid that.

It never runs a plain `pm clear`, so logins, chats and settings stay. "Free space gained" is the change in free storage, so other activity on the phone can shift it.

## All 24 tools
| Tool | What it does | Example |
|---|---|---|
| `clean` | Cache cleaner | `shizuku-menu clean --all` |
| `empty` | Delete empty folders (asks first) | |
| `big` | List the largest files | `shizuku-menu big 100` |
| `termux` | Clean Termux's own caches (asks first) | |
| `apps` | List / filter installed apps | |
| `app` | App details, or `top` for the biggest | `shizuku-menu app top` |
| `perms` | See, grant, revoke permissions | `shizuku-menu perms <pkg> revoke CAMERA` |
| `freeze` | Disable apps and bring them back | `shizuku-menu freeze list` |
| `stop` | Force-stop | `shizuku-menu stop background` |
| `backup` | Copy APKs to `Download/apk-backups` | `shizuku-menu backup <pkg>` |
| `install` | Install an APK | `shizuku-menu install /sdcard/Download/a.apk` |
| `info` | Model, Android version, storage | |
| `battery` | Battery details | |
| `screen` | Screenshot or screen recording | `shizuku-menu screen record 30` |
| `anim` | Animation speed | `shizuku-menu anim 0.5` |
| `rish` | Install rish into Termux | |
| `elevate` | Extra permissions, with undo | `shizuku-menu elevate grant` |
| `shell` | Shizuku shell, also `shz` | `shz pm list packages` |
| `offline` | Offline activation | `shizuku-menu offline start` |
| `doctor` | Check the setup, say what to fix | |
| `net` | Local IP and ping | `shizuku-menu net public` |
| `dns` | Private DNS, AdGuard blocks many ads | `shizuku-menu dns adguard` |
| `serve` | Share a folder in the browser | `shizuku-menu serve ~/storage/downloads --lan` |
| `logs` | Why did an app crash? | `shizuku-menu logs crash <pkg>` |

`net` needs `pkg install net-tools`; `serve` needs `pkg install python`.

On Xiaomi/HyperOS, changing permissions or settings may need **Developer options > USB debugging (Security settings)**, and installing may need **Install via USB**.

## Testing
`bash tests/run.sh` runs the tools on a computer against a fake `rish`. It is no substitute for a run on a real phone.
