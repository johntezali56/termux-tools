#!/data/data/com.termux/files/usr/bin/bash
ROOT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$ROOT_DIR/lib/ui.sh"

while true; do
  print_banner
  echo -e "${WHITE}  [1]${NC} ${GREEN}Clear App Caches${NC}        (Shizuku / 1-100% per-app anim)"
  echo -e "${WHITE}  [2]${NC} ${GREEN}Clean Empty Folders${NC}     (/sdcard)"
  echo -e "${WHITE}  [3]${NC} ${CYAN}Device Info & Storage${NC}   (getprop / df)"
  echo -e "${WHITE}  [4]${NC} ${CYAN}Battery Stats${NC}           (dumpsys battery)"
  echo -e "${WHITE}  [5]${NC} ${YELLOW}List / Filter Apps${NC}      (pm list packages)"
  echo -e "${WHITE}  [6]${NC} ${YELLOW}Freeze / Unfreeze App${NC}   (pm disable/enable)"
  echo -e "${WHITE}  [7]${NC} ${MAGENTA}Network Check${NC}           (IP & ping test)"
  echo -e "${WHITE}  [0]${NC} ${RED}Exit${NC}"
  echo ""
  read -rp "$(echo -e "${CYAN}Select an option: ${NC}")" choice

  case "$choice" in
    1) bash "$ROOT_DIR/tools/cleaner/clearcache.sh"; pause_prompt ;;
    2) bash "$ROOT_DIR/tools/cleaner/empty_folders.sh"; pause_prompt ;;
    3) bash "$ROOT_DIR/tools/system/device_info.sh"; pause_prompt ;;
    4) bash "$ROOT_DIR/tools/system/battery_stats.sh"; pause_prompt ;;
    5) bash "$ROOT_DIR/tools/apps/list_apps.sh"; pause_prompt ;;
    6) bash "$ROOT_DIR/tools/apps/freeze_app.sh"; pause_prompt ;;
    7) bash "$ROOT_DIR/tools/network/net_check.sh"; pause_prompt ;;
    0) log_success "Bye!"; exit 0 ;;
    *) log_warn "Invalid choice."; sleep 1 ;;
  esac
done
