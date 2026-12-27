#!/data/data/com.termux/files/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"

# The trailing slash matters: /sdcard is a link, and find would not enter it.
TARGET="${EF_TARGET:-/sdcard/}"
[ -r "$TARGET" ] && [ -n "$(ls -A "$TARGET" 2>/dev/null)" ] || { log_error "Cannot read storage. Run: termux-setup-storage"; exit 1; }
print_banner
loading_screen "Scanning /sdcard for empty folders..."
FOUND=$(find "$TARGET" -mindepth 2 -type d -empty -not -path "*/Android/*" 2>/dev/null | wc -l)
log_info "Found $FOUND empty folders (excluding Android/)."

if [ "$FOUND" -eq 0 ]; then
  log_success "Storage is already clean!"
  exit 0
fi

read -rp "$(echo -e "${YELLOW}Delete all $FOUND empty folders? (y/N): ${NC}")" ans
if [[ "$ans" =~ ^[Yy]$ ]]; then
  find "$TARGET" -mindepth 2 -type d -empty -not -path "*/Android/*" -delete 2>/dev/null
  log_success "Removed empty folders."
else
  log_warn "Cancelled."
fi
