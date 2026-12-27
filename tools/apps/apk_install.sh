#!/data/data/com.termux/files/usr/bin/bash
# Install an APK file from shared storage.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
APK=$1
ask APK "Path to the APK (e.g. /sdcard/Download/app.apk):"
[ -f "$APK" ] || die "No such file: $APK"
APK=$(readlink -f "$APK")
case "$APK" in /storage/emulated/0/*|/sdcard/*) ;; *) die "Shizuku can't read that place. Move the APK to Download first." ;; esac
safe_path "$APK"; need_shizuku
tmp="/data/local/tmp/tt-install-$$.apk"
TT_TIMEOUT=300 rsh "cp '$APK' $tmp" || die "Could not copy the APK"
out=$(TT_TIMEOUT=300 rsh "pm install -r $tmp"); rc=$?
rsh "rm -f $tmp"
echo "$out"
case "$out" in *USER_RESTRICTED*) log_warn "Xiaomi: turn on Developer options > Install via USB, then try again." ;; esac
exit $rc
