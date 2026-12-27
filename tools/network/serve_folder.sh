#!/data/data/com.termux/files/usr/bin/bash
# Share a folder in the browser.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
lan=0; dir=; port=8080
for a in "$@"; do case "$a" in --lan) lan=1 ;; [0-9]*) port=$a ;; *) dir=$a ;; esac; done
ask dir "Folder to share (enter for the current one):"
dir=${dir:-.}
is_num "$port" || die "Bad port"
[ -d "$dir" ] || die "No such folder: $dir"
command -v python3 >/dev/null || die "Python is missing: pkg install python"
bind=127.0.0.1
if [ "$lan" = 1 ]; then
  bind=0.0.0.0
  log_warn "Everyone on this Wi-Fi can read $(readlink -f "$dir") until you press Ctrl+C."
  ifconfig 2>/dev/null | awk -v p="$port" '/inet / && $2!="127.0.0.1"{print "  open http://"$2":"p}'
else
  echo "  open http://127.0.0.1:$port  (add --lan to share with other devices)"
fi
exec python3 -m http.server "$port" --bind "$bind" --directory "$dir"
