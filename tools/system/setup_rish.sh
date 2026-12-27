#!/data/data/com.termux/files/usr/bin/bash
# Install Shizuku's own "rish" and "rish_shizuku.dex" into Termux.
# usage: setup_rish.sh [folder with the exported files | Shizuku APK]
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/ui.sh"
die() { log_error "$*"; exit 1; }
print_banner
[ -n "$PREFIX" ] || die "Run this inside Termux"
work=$(mktemp -d) || die "Cannot create a temporary folder"
trap 'rm -rf "$work"' EXIT

from_apk() {
  command -v unzip >/dev/null || { log_warn "unzip is missing: pkg install unzip"; return 1; }
  [ -r "$1" ] && unzip -p "$1" assets/rish >"$work/rish" 2>/dev/null &&
    unzip -p "$1" assets/rish_shizuku.dex >"$work/rish_shizuku.dex" 2>/dev/null &&
    [ -s "$work/rish" ] && [ -s "$work/rish_shizuku.dex" ]
}
from_dir() {
  [ -f "$1/rish" ] && [ -f "$1/rish_shizuku.dex" ] && cp "$1/rish" "$work/rish" && cp "$1/rish_shizuku.dex" "$work/rish_shizuku.dex"
}

found=
if [ -n "$1" ]; then
  if from_dir "$1" || from_apk "$1"; then found=$1; else die "No rish files in: $1"; fi
else
  # The installed app is the safest source: other apps can't change it.
  apk=$(${PM:-/system/bin/pm} path moe.shizuku.privileged.api 2>/dev/null | sed -n 's/^package://p' | head -n1)
  if [ -n "$apk" ] && from_apk "$apk"; then found="the installed Shizuku app"; fi
  if [ -z "$found" ]; then
    for d in "$HOME/storage/downloads/shizuku" "$HOME/storage/downloads/Shizuku" "$HOME/storage/downloads" \
             "$HOME/storage/shared/shizuku" "$HOME/storage/shared/Shizuku"; do
      from_dir "$d" && { found=$d; break; }
    done
  fi
fi
if [ -z "$found" ]; then
  log_error "Could not find the files."
  echo "1. Open Shizuku > Use Shizuku in terminal apps > Export files, pick Download"
  echo "2. In Termux run: termux-setup-storage"
  echo "3. Run again: shizuku-menu rish"
  exit 1
fi
log_info "Using files from $found"

# The exported script has a placeholder where the terminal's package name goes.
sed -i 's/"PKG"/"com.termux"/' "$work/rish"
sed -i "1s|^#!/system/bin/sh.*|#!/system/bin/sh|; s/\r$//" "$work/rish"
rm -f "$PREFIX/bin/rish" "$PREFIX/bin/rish_shizuku.dex"
cp "$work/rish" "$PREFIX/bin/rish" && cp "$work/rish_shizuku.dex" "$PREFIX/bin/rish_shizuku.dex" || die "Copy failed"
chmod 700 "$PREFIX/bin/rish"
chmod 400 "$PREFIX/bin/rish_shizuku.dex"   # Android 14+ refuses a writable dex
log_success "Installed rish and rish_shizuku.dex in $PREFIX/bin"

out=$(timeout 30 "$PREFIX/bin/rish" -c id </dev/null 2>&1)
case "$out" in
  *uid=2000*|*uid=0*) log_success "Shizuku answers: ${out%% groups=*}" ;;
  *) log_warn "Installed, but Shizuku did not answer. Start Shizuku and allow Termux, then: shizuku-menu doctor"
     [ -n "$out" ] && echo "$out" | head -n5 ;;
esac
