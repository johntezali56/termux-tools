#!/data/data/com.termux/files/usr/bin/bash
# Verifies Shizuku / rish availability before running privileged tools

LIB_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$LIB_DIR/ui.sh"
export RISH_APPLICATION_ID="${RISH_APPLICATION_ID:-com.termux}"

require_rish() {
  if ! command -v rish >/dev/null 2>&1; then
    log_error "rish not found in PATH ($PREFIX/bin)."
    echo -e "${YELLOW}Setup:${NC} Open Shizuku -> Export files -> Copy 'rish' and 'rish_shizuku.dex' to $PREFIX/bin and chmod +x $PREFIX/bin/rish"
    return 1
  fi

  if ! rish -c "id" >/dev/null 2>&1; then
    log_error "Shizuku service is not running or rish is not authorized."
    echo -e "${YELLOW}Fix:${NC} Start Shizuku, grant Termux permission, and try again."
    return 1
  fi
  return 0
}
