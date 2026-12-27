#!/data/data/com.termux/files/usr/bin/bash
# Screenshot or screen recording.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
ACT=$1; N=$2
ask ACT "shot or record?"
stamp=$(date +%Y%m%d-%H%M%S)
case "$ACT" in
  shot)
    N=${N:-3}; is_num "$N" || die "Delay must be seconds"; need_shizuku
    log_info "Screenshot in $N s..."; sleep "$N"
    rsh "screencap -p /sdcard/Pictures/tt-$stamp.png" && log_success "Pictures/tt-$stamp.png" ;;
  record)
    N=${N:-15}; is_num "$N" && [ "$N" -ge 1 ] && [ "$N" -le 180 ] || die "Length must be 1-180 seconds"; need_shizuku
    log_info "Recording $N s..."
    TT_TIMEOUT=$((N + 20)) rsh "screenrecord --time-limit $N /sdcard/Movies/tt-$stamp.mp4" && log_success "Movies/tt-$stamp.mp4" ;;
  *) die "Use: shot [delay] or record [seconds]" ;;
esac
