#!/data/data/com.termux/files/usr/bin/bash
ROOT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$ROOT_DIR/lib/ui.sh"

print_banner
loading_screen "Installing shortcuts & permissions..."
chmod +x "$ROOT_DIR/menu.sh" "$ROOT_DIR/install.sh" "$ROOT_DIR"/lib/*.sh "$ROOT_DIR"/tools/*/*.sh
[ -n "$PREFIX" ] && [ -f "$PREFIX/bin/rish_shizuku.dex" ] && chmod 400 "$PREFIX/bin/rish_shizuku.dex"

TARGET_BIN="${PREFIX:-/data/data/com.termux/files/usr/bin}/bin"
if [ ! -d "$TARGET_BIN" ]; then
  TARGET_BIN="/usr/local/bin"
fi

if [ -d "$TARGET_BIN" ] && [ -w "$TARGET_BIN" ]; then
  ln -sf "$ROOT_DIR/menu.sh" "$TARGET_BIN/shizuku-menu"
  ln -sf "$ROOT_DIR/tools/cleaner/clearcache.sh" "$TARGET_BIN/clearcache"
  ln -sf "$ROOT_DIR/tools/system/shz.sh" "$TARGET_BIN/shz"
  log_success "Installed commands:"
  echo -e "  • ${GREEN}shz${NC}           → run a command with Shizuku (adb level)"
  echo -e "  • ${GREEN}clearcache${NC}    → run the cache cleaner directly"
  echo -e "  • ${GREEN}shizuku-menu${NC}  → open the full toolkit menu"
else
  log_warn "Could not symlink to $TARGET_BIN. Run ./menu.sh directly."
fi
