#!/data/data/com.termux/files/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"
source "$ROOT_DIR/lib/rish_check.sh"

print_banner
require_rish || exit 1
loading_screen "Reading Android & Shizuku properties..."

echo -e "${WHITE}Model:${NC}         $(rish -c 'getprop ro.product.model' | tr -d '\r')"
echo -e "${WHITE}Brand:${NC}         $(rish -c 'getprop ro.product.brand' | tr -d '\r')"
echo -e "${WHITE}Android:${NC}       $(rish -c 'getprop ro.build.version.release' | tr -d '\r') (API $(rish -c 'getprop ro.build.version.sdk' | tr -d '\r'))"
echo -e "${WHITE}Security Patch:${NC}$(rish -c 'getprop ro.build.version.security_patch' | tr -d '\r')"
echo -e "${WHITE}ABI:${NC}           $(rish -c 'getprop ro.product.cpu.abi' | tr -d '\r')"
echo -e "${WHITE}Kernel:${NC}        $(uname -r)"
echo ""
log_info "Storage summary:"
df -h /data /sdcard 2>/dev/null
