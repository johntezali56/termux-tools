#!/data/data/com.termux/files/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"
source "$ROOT_DIR/lib/rish_check.sh"

print_banner
require_rish || exit 1

read -rp "$(echo -e "${CYAN}Package name (e.g. com.brave.browser): ${NC}")" PKG
[ -z "$PKG" ] && { log_error "No package name entered."; exit 1; }

echo "1) Disable (freeze) app"
echo "2) Enable (unfreeze) app"
read -rp "$(echo -e "${YELLOW}Choose [1-2]: ${NC}")" OPT

case "$OPT" in
  1)
    rish -c "pm disable-user --user 0 $PKG" && log_success "Disabled $PKG"
    ;;
  2)
    rish -c "pm enable $PKG" && log_success "Enabled $PKG"
    ;;
  *)
    log_warn "Invalid option."
    ;;
esac
