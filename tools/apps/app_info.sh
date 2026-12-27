#!/data/data/com.termux/files/usr/bin/bash
# Details about one app, or the biggest apps.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
PKG=$1
ask PKG "Package name, or 'top' for the biggest apps:"
if [ "$PKG" = top ]; then
  need_shizuku; title "Biggest installed apps (APK and libraries, not their data)"
  TT_TIMEOUT=180 rsh 'pm list packages -3 -f | while IFS= read -r l; do l=${l#package:}; n=${l##*=}; f=${l%=*}; echo "$(du -sk "${f%/*}" 2>/dev/null | cut -f1) $n"; done' |
    sort -rn | head -n 20 | awk '{printf "  %8.1f MB  %s\n",$1/1024,$2}'
  exit
fi
need_pkg "$PKG"; title "$PKG"
rsh "dumpsys package $PKG" | grep -E '^ *(versionName|versionCode|firstInstallTime|lastUpdateTime|installerPackageName)=' | sed 's/^ */  /' | sort -u -t= -k1,1
title "APK files"; rsh "pm path $PKG" | sed 's/^package:/  /'
