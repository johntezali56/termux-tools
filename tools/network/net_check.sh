#!/data/data/com.termux/files/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"

print_banner
loading_screen "Checking local IP & DNS reachability..."
echo -e "${WHITE}Local IP:${NC} $(ip addr show wlan0 2>/dev/null | awk '/inet / {print $2}' | head -n1 || echo 'N/A')"
echo ""
log_info "Ping test (1.1.1.1, 4 packets)..."
ping -c 4 1.1.1.1 2>/dev/null || log_error "Ping failed. Check your connection."
