#!/data/data/com.termux/files/usr/bin/bash
# Termux Shizuku Cache Cleaner (per-app 1-100% animated clearing + honest reporting)
# Removes CACHE only. It never runs a plain "pm clear", which wipes app data.

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
source "$ROOT_DIR/lib/ui.sh"
source "$ROOT_DIR/lib/tool.sh"

usage() {
  cat <<USAGE
clearcache              user-installed apps
clearcache --all        include system apps
clearcache --dry-run    show what would be cleared, delete nothing
clearcache --no-trim    skip the system-wide cache trim
clearcache --fast       no per-app animation
CC_TIMEOUT=15 clearcache   wait longer for each app (default 8s)
USAGE
}
ALL=0; DRY=0; TRIM=1; FAST=0
for a in "$@"; do
  case "$a" in
    -a|--all) ALL=1 ;;
    -n|--dry-run) DRY=1 ;;
    --no-trim) TRIM=0 ;;
    -f|--fast) FAST=1 ;;
    -h|--help) usage; exit 0 ;;
    *) log_error "Unknown option: $a"; usage; exit 2 ;;
  esac
done
APP_TIMEOUT="${CC_TIMEOUT:-8}"
is_num "$APP_TIMEOUT" && [ "$APP_TIMEOUT" -gt 0 ] || die "CC_TIMEOUT must be a number of seconds"
DATA_DIR="${CC_DATA_DIR:-/sdcard/Android/data}"   # override is for tests only

get_free_kb() { rsh "df -k /data" | awk 'END{print $(NF-2)}'; }
human_kb() {
  local kb="${1:-0}"
  if [ "$kb" -ge 1048576 ]; then awk "BEGIN {printf \"%.2f GB\", $kb/1048576}"
  elif [ "$kb" -ge 1024 ]; then awk "BEGIN {printf \"%.2f MB\", $kb/1024}"
  else echo "${kb} KB"; fi
}

print_banner
need_shizuku
BEFORE_KB=$(get_free_kb); BEFORE_KB=${BEFORE_KB:-0}
log_info "Free storage before: $(human_kb "$BEFORE_KB")"
[ "$DRY" = 1 ] && log_warn "Dry run: nothing will be deleted."
[ "$FAST" = 1 ] || loading_screen "Initializing Shizuku rish cache sweep..."

flag="-3"; [ "$ALL" = 1 ] && flag=""
PACKAGES=$(rsh "pm list packages $flag" | sed -n 's/^package://p' | sort)
[ -n "$PACKAGES" ] || die "No apps found."
TOTAL=$(wc -l <<<"$PACKAGES")

# Measure every app's external cache in one call (much faster than one per app).
log_info "Measuring caches..."
declare -A EXT
while read -r kb path; do
  [[ "$kb" =~ ^[0-9]+$ ]] || continue
  p=${path%/cache}; p=${p##*/}
  valid_pkg "$p" && EXT[$p]=$kb
done < <(TT_TIMEOUT=180 rsh "for d in $DATA_DIR/*/cache; do [ -d \"\$d\" ] && du -sk \"\$d\"; done 2>/dev/null; true")

# Clearing one app's PRIVATE cache needs Android 14+, and many builds ignore the
# request from the shell. Stop trying after three misses in a row.
PER_APP=0
if [ "$DRY" = 0 ] && rsh "pm help" | grep -q -- --cache-only; then PER_APP=1; fi

COUNT=0; CLEARED_EXT_KB=0; CLEANED_APPS=0; BLOCKED_COUNT=0; misses=0
echo ""
for pkg in $PACKAGES; do
  COUNT=$((COUNT + 1))
  valid_pkg "$pkg" || continue
  size=${EXT[$pkg]:-0}
  freed=0; private=0; failed=0

  if [ "$size" -gt 4 ]; then   # 4 KB is just an empty folder
    if [ "$DRY" = 1 ]; then freed=$size
    elif TT_TIMEOUT=30 rsh "find '$DATA_DIR/$pkg/cache' -mindepth 1 -delete" >/dev/null; then freed=$size
    else failed=1; fi
  fi
  if [ "$PER_APP" = 1 ]; then
    if TT_TIMEOUT=$((APP_TIMEOUT + 10)) rsh "timeout $APP_TIMEOUT pm clear --user 0 --cache-only $pkg" | grep -q Success; then
      private=1; misses=0
    else
      misses=$((misses + 1))
      if [ "$misses" -ge 3 ]; then
        PER_APP=0
        log_warn "This phone won't clear private caches one app at a time. The trim step handles them."
      fi
    fi
  fi

  [ "$FAST" = 1 ] || app_clear_animation "$pkg" "$COUNT" "$TOTAL"
  lead="${MAGENTA}└─${NC}"; [ "$FAST" = 1 ] && lead=" ${WHITE}$pkg${NC}"
  if [ "$freed" -gt 0 ]; then
    CLEARED_EXT_KB=$((CLEARED_EXT_KB + freed)); CLEANED_APPS=$((CLEANED_APPS + 1))
    word="CLEARED ✓"; [ "$DRY" = 1 ] && word="FOUND"
    echo -e "$lead ${GREEN}[$word]${NC} ${WHITE}$(human_kb "$freed")${NC} ${DIM}(external cache)${NC}"
  elif [ "$private" = 1 ]; then
    CLEANED_APPS=$((CLEANED_APPS + 1))
    echo -e "$lead ${GREEN}[CLEARED ✓]${NC} ${DIM}(private cache, size not readable)${NC}"
  elif [ "$failed" = 1 ]; then
    BLOCKED_COUNT=$((BLOCKED_COUNT + 1))
    echo -e "$lead ${YELLOW}[PROTECTED]${NC} ${DIM}(could not delete)${NC}"
  else
    echo -e "$lead ${CYAN}[CHECKED ✓]${NC} ${DIM}(no external cache)${NC}"
  fi
  if [ "$FAST" = 0 ]; then
    [ "$COUNT" -lt "$TOTAL" ] && sweep_wave_anim "$pkg"
    echo ""
  fi
done

TRIMMED="skipped"
if [ "$TRIM" = 1 ] && [ "$DRY" = 0 ]; then
  log_info "System trim (Android drops private caches of ALL apps, app data is kept)..."
  # Asking for an impossible amount of free space makes Android drop every cache.
  if TT_TIMEOUT=180 rsh "pm trim-caches 9223372036854775807" >/dev/null; then TRIMMED="done"; sleep 2
  else TRIMMED="failed or timed out"; fi
fi

AFTER_KB=$(get_free_kb); AFTER_KB=${AFTER_KB:-0}
DELTA_KB=$((AFTER_KB - BEFORE_KB)); [ "$DELTA_KB" -lt 0 ] && DELTA_KB=0

echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${GREEN}                 CACHE SWEEP COMPLETE                 ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
if [ "$DRY" = 1 ]; then
  echo -e "${CYAN}  Apps with external cache: ${NC}${CLEANED_APPS}/${TOTAL}"
  echo -e "${CYAN}  External cache found:     ${NC}$(human_kb "$CLEARED_EXT_KB")"
else
  echo -e "${GREEN}  Free storage after:       ${NC}$(human_kb "$AFTER_KB")"
  echo -e "${CYAN}  Apps cleared one by one:  ${NC}${CLEANED_APPS}/${TOTAL}"
  echo -e "${CYAN}  External cache reclaimed: ${NC}$(human_kb "$CLEARED_EXT_KB")"
  echo -e "${CYAN}  System-wide trim:         ${NC}${TRIMMED}"
  echo -e "${YELLOW}  Free space gained:        ${NC}$(human_kb "$DELTA_KB")"
  [ "$BLOCKED_COUNT" -gt 0 ] && echo -e "${MAGENTA}  Could not delete:         ${NC}${BLOCKED_COUNT} app(s)"
fi
exit 0
