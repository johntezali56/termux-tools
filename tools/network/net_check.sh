#!/data/data/com.termux/files/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"

print_banner
loading_screen "Checking local IP & DNS reachability..."
# "ip" is blocked for apps on newer Android, so try ifconfig first.
addr=$(ifconfig 2>/dev/null | awk '/inet / && $2!="127.0.0.1"{print $2}' | head -n3 | xargs)
[ -n "$addr" ] || addr=$(ip addr show wlan0 2>/dev/null | awk '/inet / {print $2}' | head -n1)
echo -e "${WHITE}Local IP:${NC} ${addr:-unavailable (pkg install net-tools)}"
[ "$1" = public ] && echo -e "${WHITE}Public IP:${NC} $(curl -fsS --max-time 8 https://api.ipify.org || echo unavailable)"
echo ""
log_info "Ping test (1.1.1.1, 4 packets)..."
ping -c 4 1.1.1.1 2>/dev/null || log_error "Ping failed. Check your connection."
