#!/data/data/com.termux/files/usr/bin/bash
ROOT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$ROOT_DIR/lib/ui.sh"

# group|command|script|menu text
TOOLS="Cleaning|clean|cleaner/clearcache|Clear app caches
Cleaning|empty|cleaner/empty_folders|Clean empty folders
Cleaning|big|cleaner/big_files|Find large files
Cleaning|termux|cleaner/termux_clean|Clean Termux caches
Apps|apps|apps/list_apps|List / filter apps
Apps|app|apps/app_info|App details / biggest apps
Apps|perms|apps/permissions|App permissions
Apps|freeze|apps/freeze_app|Freeze / unfreeze apps
Apps|stop|apps/force_stop|Force-stop apps
Apps|backup|apps/apk_backup|Back up an APK
Apps|install|apps/apk_install|Install an APK
Phone|info|system/device_info|Device info and storage
Phone|battery|system/battery_stats|Battery stats
Phone|screen|system/screen_capture|Screenshot / record
Phone|anim|system/anim_speed|Animation speed
Phone|doctor|system/doctor|Check Shizuku setup
Shizuku|rish|system/setup_rish|Install rish into Termux
Shizuku|elevate|system/elevate|Extra permissions for Termux
Shizuku|shell|system/shz|Open a Shizuku shell
Shizuku|offline|system/offline|Offline activation
Network|net|network/net_check|Network check
Network|dns|network/private_dns|Private DNS / ad blocking
Network|serve|network/serve_folder|Share a folder
Developer|logs|dev/crash_logs|Crash logs"

run_tool() {
  local want=$1 group cmd script text; shift
  while IFS='|' read -r group cmd script text; do
    [ "$cmd" = "$want" ] && { bash "$ROOT_DIR/tools/$script.sh" "$@"; return; }
  done <<<"$TOOLS"
  log_error "Unknown tool: $want"; return 2
}
list_tools() {
  local n=0 last="" group cmd script text
  while IFS='|' read -r group cmd script text; do
    [ "$group" = "$last" ] || { echo -e "${MAGENTA} ${group}${NC}"; last=$group; }
    n=$((n+1))
    echo -e "  ${WHITE}[$(printf %2d "$n")]${NC} ${GREEN}$(printf %-26s "$text")${NC} ${DIM}${cmd}${NC}"
  done <<<"$TOOLS"
}

case "$1" in
  "") ;;
  -h|--help|help) echo "shizuku-menu            open the menu"; echo "shizuku-menu <tool> ... run one tool"; list_tools; exit 0 ;;
  *) run_tool "$@"; exit ;;
esac

while true; do
  print_banner
  list_tools
  echo -e "  ${WHITE}[ 0]${NC} ${RED}Exit${NC}"
  echo ""
  read -rp "$(echo -e "${CYAN}Select an option: ${NC}")" choice || exit 0
  [ "$choice" = 0 ] && { log_success "Bye!"; exit 0; }
  [[ "$choice" =~ ^[0-9]{1,3}$ ]] || { log_warn "Invalid choice."; sleep 1; continue; }
  line=$(sed -n "$((10#$choice))p" <<<"$TOOLS")
  [ -n "$line" ] || { log_warn "Invalid choice."; sleep 1; continue; }
  IFS='|' read -r _ cmd _ _ <<<"$line"
  run_tool "$cmd"
  pause_prompt
done
