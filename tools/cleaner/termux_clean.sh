#!/data/data/com.termux/files/usr/bin/bash
# Clean Termux's own download caches. No Shizuku needed.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
[ -n "$PREFIX" ] || die "Run this inside Termux"
targets=("$PREFIX/var/cache/apt/archives" "$HOME/.cache/pip" "$HOME/.npm/_cacache")
title "Termux caches"
for t in "${targets[@]}"; do [ -d "$t" ] && du -sh "$t" 2>/dev/null; done
read -rp "Delete these caches? [y/N] " a
[[ "$a" =~ ^[Yy]$ ]] || { log_warn "Nothing deleted."; exit 0; }
command -v apt >/dev/null && apt clean
rm -rf "$HOME/.cache/pip" "$HOME/.npm/_cacache"
log_success "Done."
