# Termux Shizuku Cache Cleaner & Toolkit (v1.2.0)

A colorful, modular CLI toolkit for **Termux** that uses **Shizuku (`rish`)** without root—featuring per-app `1–100%` loading screens, spinner animations, wave transitions, honest cache reporting, and symlink-safe path resolution.

## What's New in v1.2.0
- `shizuku-menu rish` installs rish for you, `shizuku-menu elevate grant` gives Termux extra permissions, `shz <cmd>` runs commands at adb level
- `shizuku-menu offline` helps builds that start over local ADB
- 24 tools in one menu, full list in [docs/TOOLS.md](docs/TOOLS.md). Run one directly: `shizuku-menu <tool>`
- `clearcache --all`, `--dry-run`, `--no-trim`, `--fast`
- Fixed: the per-app trim call did nothing, and the empty-folder cleaner never found anything
- Freeze refuses core system packages; `shizuku-menu doctor` checks your Shizuku setup

## Per-app animation
- Every app now gets its own animated block:
  1. `┌─[i/total] Initializing: <pkg>`
  2. Animated Braille spinner + `Clearing cache... ▰▱ 10% → 100%`
  3. `└─ [CLEARED ✓] Freed: <amount>` (or `[PROTECTED]` / `[CHECKED ✓]` with honest `0 KB` reporting)
  4. Wave transition (`[WAVE] · ✦ ⚡ ✧ » ✓ [NEXT APP]`) before moving to the next app.

## Installation
```bash
git clone https://github.com/johntezali56/termux-tools.git
cd termux-tools
chmod +x install.sh
./install.sh
```

## Credits
- **Author & Maintainer:** `johntezali56@gmail.com`

## License
MIT License — see [LICENSE](LICENSE).
