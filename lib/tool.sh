#!/data/data/com.termux/files/usr/bin/bash
# Helpers shared by the tools: safe input checks and a time-limited rish call.
LIB_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$LIB_DIR/ui.sh"
source "$LIB_DIR/rish_check.sh"

die() { log_error "$*"; exit 1; }
title() { echo -e "${CYAN}${BOLD}-- $* --${NC}"; }
# ask VARIABLE "question" : only asks when the variable is still empty.
ask() {
  [ -n "${!1}" ] && return
  local reply
  read -rp "$(echo -e "${CYAN}$2 ${NC}")" reply
  printf -v "$1" '%s' "$reply"
}
# Run a command in the Shizuku shell. TT_TIMEOUT = seconds. Keeps the exit code.
rsh() {
  local out rc
  out=$(timeout "${TT_TIMEOUT:-60}" rish -c "$1; echo __rc=\$?" </dev/null 2>&1)
  rc=$?
  out=${out//$'\r'/}
  if [[ "$out" =~ __rc=([0-9]+)$ ]]; then rc=${BASH_REMATCH[1]}; out=${out%__rc=*}; out=${out%$'\n'}; fi
  [ -n "$out" ] && printf '%s\n' "$out"
  return "$rc"
}
is_num() { [[ "$1" =~ ^[0-9]{1,6}$ ]]; }
valid_pkg() { [[ "$1" =~ ^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)*$ ]]; }
need_shizuku() { require_rish || exit 1; }
need_pkg() {
  valid_pkg "$1" || die "Not a package name: ${1:-(empty)}"
  need_shizuku
  rsh 'pm list packages' | grep -qxF "package:$1" || die "$1 is not installed"
}
# Paths are put inside single quotes for the device shell, so refuse quotes.
safe_path() { case "$1" in *\'*|*$'\n'*) die "File names with quotes are not supported: $1" ;; esac; }
