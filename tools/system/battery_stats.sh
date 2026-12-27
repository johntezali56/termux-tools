#!/data/data/com.termux/files/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"
source "$ROOT_DIR/lib/rish_check.sh"

print_banner
require_rish || exit 1
loading_screen "Querying dumpsys battery..."
rish -c "dumpsys battery" | tr -d '\r'
