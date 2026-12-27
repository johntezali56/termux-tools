#!/data/data/com.termux/files/usr/bin/bash
# Offline activation for Shizuku builds that start over local ADB (port 5555).
# usage: offline.sh [status|prepare|start]
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
ACT=${1:-status}
SHZ=moe.shizuku.privileged.api
PORT=5555
running() { command -v rish >/dev/null 2>&1 && [ "$(TT_TIMEOUT=15 rsh 'echo ok')" = ok ]; }
tcp_port() { getprop service.adb.tcp.port 2>/dev/null; }

case "$ACT" in
  status)
    title "Offline start"
    if running; then log_success "Shizuku is running"; else log_warn "Shizuku is not running"; fi
    if [ "$(tcp_port)" = "$PORT" ]; then
      log_success "ADB is listening on port $PORT: offline start is possible"
      log_warn "Other devices on your Wi-Fi can reach that port. Only approve debugging prompts you started."
    else
      log_warn "ADB is not on port $PORT. While online, start Shizuku once with wireless debugging."
    fi ;;
  prepare)
    need_shizuku
    title "Preparing Shizuku for offline starts"
    rsh "pm grant $SHZ android.permission.WRITE_SECURE_SETTINGS" >/dev/null && log_success "Shizuku may change debugging settings" || log_warn "Could not grant WRITE_SECURE_SETTINGS"
    rsh "dumpsys deviceidle whitelist +$SHZ" >/dev/null && log_success "Shizuku has no battery restriction" || log_warn "Could not change the battery setting"
    echo "Now open Shizuku, turn on start on boot, and use its offline start option once while online." ;;
  start)
    running && { log_success "Shizuku is already running"; exit 0; }
    command -v adb >/dev/null || die "adb is missing: pkg install android-tools (needs internet once)"
    log_info "Connecting to 127.0.0.1:$PORT ..."
    out=$(timeout 20 adb connect 127.0.0.1:$PORT 2>&1)
    case "$out" in *"connected to"*) ;; *) die "No ADB on port $PORT (it closes on reboot unless your phone keeps it). $out" ;; esac
    log_warn "If Android asks to allow debugging, tick 'Always allow' and accept, then run this again."
    # Shizuku's starter is a native library inside the installed app.
    timeout 40 adb -s 127.0.0.1:$PORT shell 'a=$(pm path '"$SHZ"' | sed -n "s/^package://p" | head -n1); for s in "${a%/*}"/lib/*/libshizuku.so; do [ -f "$s" ] && exec "$s"; done; echo "starter not found"; exit 1' ||
      die "Could not start Shizuku"
    sleep 2
    if running; then log_success "Shizuku is running"; else log_warn "Started, but rish does not answer yet. Try: shizuku-menu doctor"; fi ;;
  *) die "Use: status, prepare or start" ;;
esac
