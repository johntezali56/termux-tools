#!/data/data/com.termux/files/usr/bin/bash
# Force-stop an app, or drop background processes.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
PKG=$1
ask PKG "Package name, or 'background' for all background processes:"
case "$PKG" in
  background) need_shizuku; rsh 'am kill-all' && log_success "Background processes dropped" ;;
  com.termux|moe.shizuku.privileged.api|android|com.android.systemui) die "Not stopping $PKG" ;;
  *) need_pkg "$PKG"; rsh "am force-stop $PKG" && log_success "Stopped $PKG" ;;
esac
