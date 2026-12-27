#!/data/data/com.termux/files/usr/bin/bash
# shz            open a Shizuku (adb level) shell
# shz <command>  run one command in it
export RISH_APPLICATION_ID="${RISH_APPLICATION_ID:-com.termux}"
command -v rish >/dev/null || { echo "rish is not installed. Run: shizuku-menu rish" >&2; exit 1; }
[ $# -eq 0 ] && exec rish
exec rish -c "$*"
