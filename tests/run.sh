#!/usr/bin/env bash
# Runs the tools against a fake rish and fake Android commands.
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"
printf '#!/usr/bin/env bash\nbash -c "$2"\n' > "$T/bin/rish"
cat > "$T/bin/pm" <<R
#!/usr/bin/env bash
echo "\$*" >> "$T/pm.log"
case "\$*" in
  "list packages -3") printf 'package:com.a.app\npackage:com.b.app\npackage:com.c.app\npackage:com.d.app\n' ;;
  "list packages"|"list packages ") printf 'package:android\npackage:com.a.app\n' ;;
  "list packages -d") echo package:com.old.app ;;
  help) echo "clear [--user USER_ID] [--cache-only] PACKAGE" ;;
  clear*) case "\$PM_MODE" in hang) sleep 30 ;; *) echo Success ;; esac ;;
  revoke*) exit 1 ;;
esac
R
printf '#!/usr/bin/env bash\necho "Filesystem 1K-blocks Used Available Use%% Mounted"\necho "/dev/x 1000000 500000 500000 50%% /data"\n' > "$T/bin/df"
printf '#!/usr/bin/env bash\necho "$*" >> "%s/settings.log"\n' "$T" > "$T/bin/settings"
chmod +x "$T"/bin/*
export PATH="$T/bin:$PATH" TERM=dumb PREFIX="$T" CC_DATA_DIR="$T/data" CC_TIMEOUT=1
fail=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
reset() {
  rm -rf "$T/data" "$T/pm.log"; mkdir -p "$T/data/com.a.app/cache/sub" "$T/data/com.a.app/files"
  head -c 100000 /dev/zero > "$T/data/com.a.app/cache/sub/x"; echo keep > "$T/data/com.a.app/files/save"; echo h > "$T/data/com.a.app/cache/.hidden"
}
menu() { bash menu.sh "$@" > "$T/out" 2>&1 </dev/null; }

reset; menu clean --dry-run
check "dry run deletes nothing" '[ -f "$T/data/com.a.app/cache/sub/x" ]'
check "dry run never clears or trims" '! grep -Eq "^(clear|trim)" "$T/pm.log"'
reset; PM_MODE=ok menu clean
check "cache emptied" '[ -d "$T/data/com.a.app/cache" ] && [ -z "$(ls -A "$T/data/com.a.app/cache")" ]'
check "app data kept" '[ -f "$T/data/com.a.app/files/save" ]'
check "every clear is cache-only" '! grep "^clear" "$T/pm.log" | grep -v -- --cache-only'
check "trim ran" 'grep -q "^trim-caches" "$T/pm.log"'
reset; PM_MODE=hang menu clean --fast
check "gives up after 3 hanging apps" '[ "$(grep -c "^clear" "$T/pm.log")" = 3 ] && grep -q "one app at a time" "$T/out"'
check "still trims" 'grep -q "^trim-caches" "$T/pm.log"'
reset; menu clean --no-trim --fast
check "--no-trim" '! grep -q "^trim-caches" "$T/pm.log"'

for f in tools/*/*.sh; do bash -n "$f" || fail=1; done
for c in $(sed -n 's/^[A-Za-z="]*|[a-z]*|\([a-z_/]*\)|.*/\1/p' menu.sh); do check "menu script exists: $c" "[ -f tools/$c.sh ]"; done
rm -f "$T/pm.log"; menu freeze list; check "freeze list" 'grep -q com.old.app "$T/out"'
menu freeze freeze com.a.app; check "freeze" 'grep -q "^disable-user --user 0 com.a.app" "$T/pm.log"'
menu freeze freeze com.android.systemui; check "protected app refused" 'grep -q protected "$T/out"'
menu stop "x;reboot"; check "bad package refused" 'grep -q "Not a package name" "$T/out"'
menu dns set "a.com;reboot"; check "bad host refused" 'grep -q "Not a host name" "$T/out" && [ ! -f "$T/settings.log" ]'
menu dns adguard; check "dns set" 'grep -q "private_dns_specifier dns.adguard-dns.com" "$T/settings.log"'
menu perms com.a.app revoke CAMERA; check "Android refusal reported" 'grep -q "Android refused" "$T/out"'
menu nosuch; check "unknown tool" 'grep -q "Unknown tool" "$T/out"'
mkdir -p "$T/sd/a/empty" "$T/sd/a/full"; echo 1 > "$T/sd/a/full/f"; ln -s "$T/sd" "$T/sdlink"
echo y | EF_TARGET="$T/sdlink/" bash tools/cleaner/empty_folders.sh >/dev/null 2>&1
check "empty folders removed through a link" '[ ! -d "$T/sd/a/empty" ] && [ -f "$T/sd/a/full/f" ]'
menu help; check "help lists 24 tools" '[ "$(grep -c "\[ *[0-9]*\]" "$T/out")" = 24 ]'
# rish installer: from an exported folder and from an APK
mkdir -p "$T/pfx/bin" "$T/exp" "$T/apk/assets"
printf '#!/system/bin/sh\r\n[ -z "$RISH_APPLICATION_ID" ] && export RISH_APPLICATION_ID="PKG"\r\n' > "$T/exp/rish"; echo dex > "$T/exp/rish_shizuku.dex"
PREFIX="$T/pfx" bash menu.sh rish "$T/exp" >/dev/null 2>&1 </dev/null
check "rish installed with package name" 'grep -q "com.termux" "$T/pfx/bin/rish" && ! grep -q "\"PKG\"" "$T/pfx/bin/rish"'
check "dex is read-only" '[ "$(stat -c %a "$T/pfx/bin/rish_shizuku.dex")" = 400 ]'
cp "$T/exp/rish" "$T/exp/rish_shizuku.dex" "$T/apk/assets/"; (cd "$T/apk" && python3 -m zipfile -c "$T/s.apk" assets)
rm -rf "$T/pfx/bin"; mkdir -p "$T/pfx/bin"
PREFIX="$T/pfx" bash menu.sh rish "$T/s.apk" >/dev/null 2>&1 </dev/null
if command -v unzip >/dev/null; then check "rish taken from an APK" '[ -s "$T/pfx/bin/rish" ] && [ -s "$T/pfx/bin/rish_shizuku.dex" ]'; else echo "skip APK test (no unzip)"; fi
for c in pm appops dumpsys device_config settings; do printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/elev.log"\n' "$c" "$T" > "$T/bin/$c"; chmod +x "$T/bin/$c"; done
menu elevate grant; check "grant asks first" '[ ! -f "$T/elev.log" ]'
menu elevate grant --yes; check "grant runs" 'grep -q "pm grant com.termux android.permission.WRITE_SECURE_SETTINGS" "$T/elev.log"'
menu elevate undo; check "undo runs" 'grep -q "pm revoke com.termux android.permission.READ_LOGS" "$T/elev.log"'
# offline activation with a fake adb and getprop
printf '#!/usr/bin/env bash\necho 5555\n' > "$T/bin/getprop"
printf '#!/usr/bin/env bash\necho "$*" >> "%s/adb.log"\n[ "$1" = connect ] && echo "failed to connect"\n' "$T" > "$T/bin/adb"
chmod +x "$T/bin/getprop" "$T/bin/adb"
menu offline status; check "offline status sees port" 'grep -q "offline start is possible" "$T/out"'
mv "$T/bin/rish" "$T/bin/rish.off"
menu offline start; check "start stops when adb cannot connect" 'grep -q "No ADB on port" "$T/out" && ! grep -q shell "$T/adb.log"'
mv "$T/bin/rish.off" "$T/bin/rish"
exit $fail
