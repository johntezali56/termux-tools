#!/data/data/com.termux/files/usr/bin/bash
# Freeze (disable) apps you don't use, and bring them back. Nothing is uninstalled.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"

# Freezing these can leave the phone unusable.
protected() {
  case "$1" in
    android|com.termux|moe.shizuku.privileged.api|com.android.systemui|com.android.settings|\
    com.android.phone|com.android.shell|com.android.providers.*|com.android.permissioncontroller|\
    com.google.android.permissioncontroller|com.google.android.gms|com.google.android.packageinstaller|\
    com.android.packageinstaller|com.miui.home|com.miui.securitycenter|com.mi.android.globallauncher|\
    com.android.launcher*|com.google.android.inputmethod.*) return 0 ;;
  esac
  return 1
}
print_banner
ACT=$1; PKG=$2
if [ "$ACT" = list ]; then need_shizuku; title "Frozen apps"; rsh 'pm list packages -d' | sed 's/^package:/  /'; exit; fi
if [ -z "$ACT" ]; then
  echo "1) Disable (freeze) app"; echo "2) Enable (unfreeze) app"; echo "3) List frozen apps"
  read -rp "Choose [1-3]: " o
  case "$o" in 1) ACT=freeze ;; 2) ACT=unfreeze ;; 3) exec bash "$0" list ;; *) die "Invalid option" ;; esac
fi
ask PKG "Package name (e.g. com.brave.browser):"
case "$ACT" in
  freeze)
    valid_pkg "$PKG" || die "Not a package name: $PKG"
    protected "$PKG" && die "$PKG is protected: freezing it can break the phone"
    need_pkg "$PKG"
    if ! rsh 'pm list packages -3' | grep -qxF "package:$PKG" && [ "$3" != --force ]; then
      die "$PKG is a system app. If you are sure: shizuku-menu freeze freeze $PKG --force"
    fi
    rsh "pm disable-user --user 0 $PKG" && log_success "Disabled $PKG" ;;
  unfreeze)
    valid_pkg "$PKG" || die "Not a package name: $PKG"; need_shizuku
    rsh "pm enable $PKG" && log_success "Enabled $PKG" ;;
  *) die "Use: list, freeze <package>, unfreeze <package>" ;;
esac
