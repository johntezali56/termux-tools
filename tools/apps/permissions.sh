#!/data/data/com.termux/files/usr/bin/bash
# See and change an app's permissions.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
PKG=$1; ACT=${2:-list}; PERM=$3
ask PKG "Package name:"
need_pkg "$PKG"
case "$ACT" in
  list)
    title "$PKG"
    rsh "dumpsys package $PKG" | grep -E '^ *[A-Za-z0-9_.]+: granted=(true|false)' | grep -i permission |
      sed -E 's/^ *//; s/, flags=.*//' | sort -u |
      while IFS= read -r l; do case "$l" in *granted=true*) echo -e "  ${GREEN}on ${NC} ${l%%:*}" ;; *) echo -e "  ${DIM}off${NC} ${l%%:*}" ;; esac; done
    echo; echo "Change one: shizuku-menu perms $PKG revoke CAMERA" ;;
  grant|revoke)
    [[ "$PERM" =~ ^[A-Za-z0-9_.]+$ ]] || die "Give a permission name, e.g. CAMERA"
    [[ "$PERM" == *.* ]] || PERM="android.permission.$PERM"
    rsh "pm $ACT $PKG $PERM" || die "Android refused. On Xiaomi turn on Developer options > USB debugging (Security settings)."
    log_success "$ACT $PERM" ;;
  *) die "Use: list, grant <NAME>, revoke <NAME>" ;;
esac
