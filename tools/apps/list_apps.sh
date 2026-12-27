#!/data/data/com.termux/files/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"
source "$ROOT_DIR/lib/rish_check.sh"

print_banner
require_rish || exit 1

read -rp "$(echo -e "${CYAN}Filter keyword (leave blank for all): ${NC}")" FILTER
loading_screen "Listing user-installed packages..."
if [ -n "$FILTER" ]; then
  rish -c "pm list packages -3" | sed 's/package://g' | tr -d '\r' | grep -i -F -- "$FILTER" | sort
else
  rish -c "pm list packages -3" | sed 's/package://g' | tr -d '\r' | sort
fi
