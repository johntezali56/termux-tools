#!/data/data/com.termux/files/usr/bin/bash
# Give Termux extra Android permissions through Shizuku, or take them back.
# usage: elevate.sh [grant|undo|status] [--yes]
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
ACT=$1
ask ACT "grant, undo or status?"
APP=com.termux
PERMS="WRITE_SECURE_SETTINGS DUMP READ_LOGS PACKAGE_USAGE_STATS"
FAILS=0
step() { # "label" "command"
  if rsh "$2" >/dev/null; then log_success "$1"; else log_warn "$1: Android refused"; FAILS=$((FAILS+1)); fi
}
case "$ACT" in
  grant)
    log_warn "After this, ANY script you run in Termux can read system logs and change system settings."
    if [ "$2" != --yes ]; then
      read -rp "Continue? [y/N] " a; [[ "$a" =~ ^[Yy]$ ]] || { echo "Nothing changed."; exit 0; }
    fi
    need_shizuku
    for p in $PERMS; do step "$p" "pm grant $APP android.permission.$p"; done
    step "All files access" "appops set --uid $APP MANAGE_EXTERNAL_STORAGE allow"
    step "Draw over other apps" "appops set $APP SYSTEM_ALERT_WINDOW allow"
    step "No battery restriction" "dumpsys deviceidle whitelist +$APP"
    step "Stop Android killing background processes" "settings put global settings_enable_monitor_phantom_procs false"
    step "Higher background process limit" "device_config put activity_manager max_phantom_processes 2147483647"
    echo
    if [ "$FAILS" = 0 ]; then log_success "Done. Close Termux fully and open it again."
    else log_warn "$FAILS step(s) refused. On Xiaomi turn on Developer options > USB debugging (Security settings)."; fi ;;
  undo)
    need_shizuku
    # Android restarts an app when a permission is removed, so these go last.
    step "Draw over other apps: default" "appops set $APP SYSTEM_ALERT_WINDOW default"
    step "Battery restriction: default" "dumpsys deviceidle whitelist -$APP"
    step "Process monitor: default" "settings delete global settings_enable_monitor_phantom_procs"
    step "Process limit: default" "device_config delete activity_manager max_phantom_processes"
    log_warn "Termux may close while the last permissions are removed."
    step "All files access: default" "appops set --uid $APP MANAGE_EXTERNAL_STORAGE default"
    for p in $PERMS; do step "removed $p" "pm revoke $APP android.permission.$p"; done ;;
  status)
    need_shizuku
    dump=$(rsh "dumpsys package $APP")
    for p in $PERMS; do
      if grep -q "android.permission.$p: granted=true" <<<"$dump"; then echo -e "  ${GREEN}on ${NC} $p"; else echo -e "  ${DIM}off${NC} $p"; fi
    done
    echo "  All files: $(rsh "appops get --uid $APP MANAGE_EXTERNAL_STORAGE")" ;;
  *) die "Use: grant, undo or status" ;;
esac
