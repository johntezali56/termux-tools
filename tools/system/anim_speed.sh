#!/data/data/com.termux/files/usr/bin/bash
# Animation speed. Lower numbers make the phone feel faster.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
V=$1
ask V "Speed: show, off, 0.5 or 1 (normal):"
keys="window_animation_scale transition_animation_scale animator_duration_scale"
case "$V" in
  show) need_shizuku; for k in $keys; do echo "  $k: $(rsh "settings get global $k")"; done ;;
  off|0.5|1)
    [ "$V" = off ] && V=0; need_shizuku
    for k in $keys; do rsh "settings put global $k $V" || die "Android refused. On Xiaomi turn on USB debugging (Security settings)."; done
    log_success "Animation speed set to $V" ;;
  *) die "Use: show, off, 0.5 or 1" ;;
esac
