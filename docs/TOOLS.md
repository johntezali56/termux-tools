# Tools

`shizuku-menu` opens the menu. `shizuku-menu <tool> [options]` runs one directly.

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

## All 20 tools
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
| `doctor` | Check the setup, say what to fix | |
| `net` | Local IP and ping | `shizuku-menu net public` |
| `dns` | Private DNS, AdGuard blocks many ads | `shizuku-menu dns adguard` |
| `serve` | Share a folder in the browser | `shizuku-menu serve ~/storage/downloads --lan` |
| `logs` | Why did an app crash? | `shizuku-menu logs crash <pkg>` |

`net` needs `pkg install net-tools`; `serve` needs `pkg install python`.

On Xiaomi/HyperOS, changing permissions or settings may need **Developer options > USB debugging (Security settings)**, and installing may need **Install via USB**.

## Testing
`bash tests/run.sh` runs the tools on a computer against a fake `rish`. It is no substitute for a run on a real phone.
