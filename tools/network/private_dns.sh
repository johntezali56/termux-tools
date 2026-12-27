#!/data/data/com.termux/files/usr/bin/bash
# Private (encrypted) DNS. AdGuard also blocks many ads.
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
source "$SCRIPT_DIR/../../lib/tool.sh"
print_banner
ACT=$1; HOST=$2
ask ACT "show, adguard, cloudflare, google, set, auto or off:"
set_host() {
  [[ "$1" =~ ^[A-Za-z0-9]([A-Za-z0-9-]*\.)+[A-Za-z]{2,}$ ]] || die "Not a host name: $1"
  need_shizuku
  rsh "settings put global private_dns_specifier $1" && rsh "settings put global private_dns_mode hostname" || die "Android refused"
  log_success "Private DNS: $1 (if the internet stops, choose auto)"
}
case "$ACT" in
  show) need_shizuku; echo "  mode: $(rsh 'settings get global private_dns_mode')"; echo "  host: $(rsh 'settings get global private_dns_specifier')" ;;
  adguard) set_host dns.adguard-dns.com ;;
  cloudflare) set_host one.one.one.one ;;
  google) set_host dns.google ;;
  set) ask HOST "DNS host name:"; set_host "$HOST" ;;
  auto) need_shizuku; rsh "settings put global private_dns_mode opportunistic" && log_success "Automatic" ;;
  off) need_shizuku; rsh "settings put global private_dns_mode off" && log_success "Off" ;;
  *) die "Unknown choice: $ACT" ;;
esac
