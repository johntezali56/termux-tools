#!/data/data/com.termux/files/usr/bin/bash
# Check the Termux + Shizuku setup and say what to fix.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
FAILS=0
bad() { log_error "$1"; echo -e "       ${YELLOW}fix:${NC} $2"; FAILS=$((FAILS+1)); }
[ -n "$PREFIX" ] && log_success "Running in Termux" || bad "Not running in Termux" "Run this inside the Termux app"
command -v timeout >/dev/null && log_success "timeout available" || bad "timeout missing" "pkg install coreutils"
if path=$(command -v rish); then
  log_success "rish found: $path"
  dex="$(dirname "$path")/rish_shizuku.dex"
  if [ ! -f "$dex" ]; then bad "rish_shizuku.dex missing" "Export both files again from Shizuku into \$PREFIX/bin"
  elif [ -w "$dex" ]; then bad "rish_shizuku.dex is writable (Android 14+ refuses that)" "chmod 400 '$dex'"
  else log_success "rish_shizuku.dex is read-only"; fi
  out=$(TT_TIMEOUT=20 rsh 'id -u')
  case "$out" in 2000|0) log_success "Shizuku answers" ;; *) bad "Shizuku is not answering" "Open Shizuku, start it, allow Termux. Output: ${out:-none}" ;; esac
else
  bad "rish not found" "Run: shizuku-menu rish, or Shizuku > Use Shizuku in terminal apps > Export files, copy both into \$PREFIX/bin, chmod +x \$PREFIX/bin/rish"
fi
echo
if [ "$FAILS" = 0 ]; then log_success "All good."; else log_error "$FAILS problem(s)."; exit 1; fi
