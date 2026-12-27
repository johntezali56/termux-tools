#!/data/data/com.termux/files/usr/bin/bash
# Largest files in shared storage. Lists only, deletes nothing.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
MB=${1:-50}
is_num "$MB" || die "Give a minimum size in MB"
need_shizuku; title "Files over $MB MB"
TT_TIMEOUT=240 rsh "find /sdcard/ -type f -size +${MB}M -exec du -k {} + 2>/dev/null | sort -rn | head -n 25" |
  awk -F'\t' '$1 ~ /^[0-9]+$/ {printf "  %8.1f MB  %s\n",$1/1024,$2; n++} END{if(!n)print "  none"}'
