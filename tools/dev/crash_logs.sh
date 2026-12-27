#!/data/data/com.termux/files/usr/bin/bash
# Find out why an app crashed.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
ACT=$1; PKG=$2
if [ -z "$ACT" ]; then
  echo "1) Recent crashes"; echo "2) Log of a running app"; echo "3) Save log to Download"
  read -rp "Choose [1-3]: " o
  case "$o" in 1) ACT=crash; read -rp "Only this package (enter for all): " PKG ;; 2) ACT=app ;; 3) ACT=save ;; *) die "Invalid option" ;; esac
fi
case "$ACT" in
  crash)
    need_shizuku; out=$(rsh 'logcat -b crash -d -t 400')
    if [ -n "$PKG" ]; then valid_pkg "$PKG" || die "Not a package name: $PKG"; out=$(grep -F -A30 -- "$PKG" <<<"$out"); fi
    if [ -n "$out" ]; then tail -n 120 <<<"$out"; else log_success "No crashes in the log."; fi ;;
  app)
    ask PKG "Package name:"; need_pkg "$PKG"
    pid=$(rsh "pidof $PKG" | awk '{print $1}')
    is_num "$pid" || die "$PKG is not running. Open it first."
    rsh "logcat -d --pid=$pid -t 200" ;;
  save)
    need_shizuku; f="/sdcard/Download/logcat-$(date +%Y%m%d-%H%M%S).txt"
    rsh "logcat -d -t 3000 > $f" && log_success "Saved $f (may contain private info, check before sharing)" ;;
  *) die "Use: crash [package], app <package>, save" ;;
esac
