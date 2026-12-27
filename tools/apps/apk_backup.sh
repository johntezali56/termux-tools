#!/data/data/com.termux/files/usr/bin/bash
# Copy an app's APK (all splits) to Download/apk-backups.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
PKG=$1
ask PKG "Package name:"
need_pkg "$PKG"
dest="/sdcard/Download/apk-backups/$PKG"
rsh "mkdir -p '$dest'" || die "Cannot create $dest"
while IFS= read -r p; do
  safe_path "$p"
  TT_TIMEOUT=600 rsh "cp '$p' '$dest/'" || die "Copy failed: ${p##*/}"
  log_success "${p##*/}"
done < <(rsh "pm path $PKG" | sed -n 's/^package://p')
echo "Saved in Download/apk-backups/$PKG"
