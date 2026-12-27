#!/data/data/com.termux/files/usr/bin/bash
# Termux Shizuku Cache Cleaner v1.1.3 (per-app 1-100% animated clearing + honest reporting)

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"
source "$ROOT_DIR/lib/rish_check.sh"

get_free_kb() {
  df -k /data 2>/dev/null | awk 'NR==2 {print $4}'
}

human_kb() {
  local kb="${1:-0}"
  if [ "$kb" -ge 1048576 ]; then
    awk "BEGIN {printf \"%.2f GB\", $kb/1048576}"
  elif [ "$kb" -ge 1024 ]; then
    awk "BEGIN {printf \"%.2f MB\", $kb/1024}"
  else
    echo "${kb} KB"
  fi
}

get_ext_cache_kb() {
  local pkg="$1"
  local out
  out=$(timeout 4 rish -c "du -sk /sdcard/Android/data/${pkg}/cache 2>/dev/null" 2>/dev/null | awk '{print $1}' | tr -d '\r')
  echo "${out:-0}"
}

print_banner
require_rish || exit 1

BEFORE_KB=$(get_free_kb)
log_info "Free storage before: $(human_kb "$BEFORE_KB")"
loading_screen "Initializing Shizuku rish cache sweep..."

log_info "Running system trim-caches API..."
timeout 12 rish -c "pm trim-caches 999G" >/dev/null 2>&1 || true

PACKAGES=$(rish -c "pm list packages -3" 2>/dev/null | sed 's/package://g' | tr -d '\r' | sort)
TOTAL=$(echo "$PACKAGES" | grep -c . || echo 0)
COUNT=0
CLEARED_EXT_KB=0
BLOCKED_COUNT=0
CLEANED_APPS=0

echo ""
for pkg in $PACKAGES; do
  [ -z "$pkg" ] && continue
  COUNT=$((COUNT + 1))

  BEFORE_PKG_KB=$(get_ext_cache_kb "$pkg")

  # Perform actual external cache sweep or package trim hint
  if [ "$BEFORE_PKG_KB" -gt 0 ]; then
    timeout 6 rish -c "rm -rf /sdcard/Android/data/${pkg}/cache/*" >/dev/null 2>&1 || true
  else
    timeout 4 rish -c "cmd package trim-caches ${pkg} 0" >/dev/null 2>&1 || true
  fi

  # Per-app 0% -> 100% loading screen animation
  app_clear_animation "$pkg" "$COUNT" "$TOTAL"

  AFTER_PKG_KB=$(get_ext_cache_kb "$pkg")
  DIFF_KB=$((BEFORE_PKG_KB - AFTER_PKG_KB))

  if [ "$DIFF_KB" -gt 0 ]; then
    CLEARED_EXT_KB=$((CLEARED_EXT_KB + DIFF_KB))
    CLEANED_APPS=$((CLEANED_APPS + 1))
    echo -e "${MAGENTA}└─${NC} ${GREEN}[CLEARED ✓]${NC} Freed: ${WHITE}$(human_kb "$DIFF_KB")${NC} ${DIM}(external cache)${NC}"
  elif [ "$BEFORE_PKG_KB" -gt 0 ]; then
    BLOCKED_COUNT=$((BLOCKED_COUNT + 1))
    echo -e "${MAGENTA}└─${NC} ${YELLOW}[PROTECTED]${NC} Freed: ${WHITE}0 KB${NC} ${DIM}(OS locked internal/scoped cache)${NC}"
  else
    echo -e "${MAGENTA}└─${NC} ${CYAN}[CHECKED ✓]${NC} Freed: ${WHITE}0 KB${NC} ${DIM}(no external cache found; trim-caches sent)${NC}"
  fi

  if [ "$COUNT" -lt "$TOTAL" ]; then
    sweep_wave_anim "$pkg"
  fi
  echo ""
done

AFTER_KB=$(get_free_kb)
DELTA_KB=$((AFTER_KB - BEFORE_KB))
[ "$DELTA_KB" -lt 0 ] && DELTA_KB=0

echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${GREEN}            CACHE SWEEP COMPLETE  (v1.1.3)            ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo -e "${GREEN}  Free storage after:       ${NC}$(human_kb "$AFTER_KB")"
echo -e "${CYAN}  Apps with cache freed:    ${NC}${CLEANED_APPS}/${TOTAL}"
echo -e "${CYAN}  External cache reclaimed: ${NC}$(human_kb "$CLEARED_EXT_KB")"
echo -e "${YELLOW}  Partition delta (df):     ${NC}$(human_kb "$DELTA_KB")"
if [ "$BLOCKED_COUNT" -gt 0 ]; then
  echo -e "${MAGENTA}  Note:                     ${NC}${BLOCKED_COUNT} app(s) still show cache in Settings (Android/HyperOS protects /data/data/<pkg>/cache & code_cache from non-root rish)."
fi
