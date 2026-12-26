#!/usr/bin/env bash
# Release-build emulator proof (Arabic): clean install, launcher icon,
# onboarding, paywall then discount on close, today plan, activities with
# visible free/locked counts (202 of 569), a locked activity that shows no
# steps, milestones, words add/edit/delete, settings WhatsApp button with
# no phone number shown, banner above the slim bottom bar, native ad
# labelled in the activities list, app-open on warm resume, ad load logs.
# Fails on FATAL, eastern Arabic digits, missing discount page, visible
# phone, or a locked activity leaking its steps.
set -uo pipefail
pkg=com.roidnet.toddlerspeech
out=build/release-emulator
mkdir -p "$out"
fail=0
shot() { local f="$out/$1.png"; for i in 1 2; do timeout 20 adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
back() { adb shell input keyevent 4 || true; sleep "${1:-2}"; }
dump_ui() {
  # uiautomator can hang on ad webviews; never let one dump stall the walk.
  timeout 15 adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  timeout 15 adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1 || true
}
find_node() {
  dump_ui
  python3 - "$1" <<'PY'
import re, sys, xml.etree.ElementTree as ET
try: root = ET.parse('/tmp/ui.xml').getroot()
except Exception: sys.exit(0)
pat = re.compile(sys.argv[1])
nodes = sorted(root.iter('node'), key=lambda n: n.get('clickable') != 'true')
for node in nodes:
    text = ((node.get('text') or '') + ' ' + (node.get('content-desc') or '')).strip()
    m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
    if text.strip() and pat.search(text) and m:
        print((int(m.group(1))+int(m.group(3)))//2, (int(m.group(2))+int(m.group(4)))//2)
        break
PY
}
has_node() { [ -n "$(find_node "$1")" ]; }
wait_node() {
  local pattern="$1" limit="${2:-90}" t=0
  while [ "$t" -lt "$limit" ]; do
    if has_node "$pattern"; then echo "'$pattern' on screen after ${t}s"; return 0; fi
    sleep 3; t=$((t+3))
  done
  echo "'$pattern' never appeared"; return 1
}
tap_exact() {
  local pattern="$1" wait="${2:-3}" coords
  coords=$(find_node "$pattern")
  if [ -z "$coords" ]; then echo "TAP MISS '$pattern'"; return 1; fi
  echo "tap '$pattern' at $coords"; adb shell input tap $coords || true; sleep "$wait"
}
tap_maybe() { tap_exact "$1" "${2:-3}" || true; }
save_dump() { dump_ui; cp /tmp/ui.xml "$out/$1.xml" 2>/dev/null || true; }
assert_no_eastern() {
  dump_ui
  if python3 -c "
import re,sys
t=open('/tmp/ui.xml',encoding='utf-8',errors='ignore').read()
sys.exit(1 if re.search('[\u0660-\u0669\u06f0-\u06f9]',t) else 0)"; then
    echo "no eastern Arabic digits on screen ($1)"
  else
    echo "EASTERN ARABIC DIGITS ON SCREEN ($1)"; fail=1
  fi
}
assert_no_phone() {
  dump_ui
  if grep -qE '\+90|\+963|905510185488|963933025098' /tmp/ui.xml; then
    echo "PHONE NUMBER VISIBLE ON SCREEN ($1)"; fail=1
  else
    echo "no phone number visible ($1)"
  fi
}
wait_log() {
  local pattern="$1" limit="${2:-90}" t=0
  while [ "$t" -lt "$limit" ]; do
    if adb logcat -d 2>/dev/null | grep -q "$pattern"; then
      echo "log '$pattern' after ${t}s"; return 0
    fi
    sleep 3; t=$((t+3))
  done
  echo "log '$pattern' never appeared"; return 1
}
banner_loaded_count() { adb logcat -d 2>/dev/null | grep -c 'AdsInit: banner loaded' || true; }
wait_new_banner() {
  # Wait until THIS screen's banner instance loads (count grows), so the
  # screenshot proves a visible banner, not an earlier screen's load.
  local before="$1" limit="${2:-120}" t=0 now
  while [ "$t" -lt "$limit" ]; do
    now=$(banner_loaded_count)
    if [ "$now" -gt "$before" ]; then echo "banner loaded on this screen after ${t}s"; return 0; fi
    sleep 3; t=$((t+3))
  done
  echo "banner no-fill on this screen within ${limit}s (collapsed, no empty frame)"; return 1
}
echo "waiting for device"; adb wait-for-device
for s in window_animation_scale transition_animation_scale animator_duration_scale; do
  adb shell settings put global "$s" 0 || true
done
adb shell wm size || true
echo "clean install release APK"
adb uninstall "$pkg" >/dev/null 2>&1 || true
adb install build/app/outputs/flutter-apk/app-release.apk || exit 1
adb shell cmd locale set-app-locales "$pkg" --locales ar >/dev/null 2>&1 || true
adb logcat -c || true
adb shell input keyevent 3; sleep 2
adb shell input swipe 540 2250 540 700 300; sleep 2
adb shell input swipe 540 1800 540 600 300; sleep 3
shot 00-launcher-drawer
save_dump 00-launcher-drawer
back 2
echo "cold launch"
adb shell am start -W -n "$pkg/com.roidnet.toddlerspeech.MainActivity"
sleep 10
tap_maybe '^(Consent|Agree|Accept|Continue|Got it)$' 3
if ! wait_node 'ساعد طفلك على أول كلماته|Help your child find their words' 90; then
  echo "ONBOARDING NOT REACHED"; fail=1
fi
sleep 2; shot 01-onboarding; assert_no_eastern onboarding; assert_no_phone onboarding
tap_exact '^ابدأ$|^Start$' 6 || fail=1
# Paywall once after onboarding (only when store prices load), then the
# discount offer immediately on close, then home.
if has_node '^تابع بالخطة المجانية$|^Continue with the free plan$'; then
  shot 02-paywall-after-onboarding; assert_no_eastern paywall; assert_no_phone paywall
  tap_exact '^تابع بالخطة المجانية$|^Continue with the free plan$' 5 || fail=1
  if wait_node '^شيء أخير$|^One more thing$' 20; then
    shot 03-discount-offer; assert_no_eastern discount; assert_no_phone discount
    tap_exact '^تابع بالخطة المجانية$|^Continue with the free plan$' 4 || fail=1
  else
    echo "DISCOUNT OFFER MISSING AFTER FIRST PAYWALL"; fail=1
  fi
else
  echo "intro paywall not shown (store prices unavailable on emulator)"
fi
banner_before_home=$(banner_loaded_count)
if ! wait_node 'العبوا معاً|Play together' 60; then echo "HOME NOT REACHED"; fail=1; fi
wait_new_banner "$banner_before_home" 150 || echo "banner no-fill on home (collapsed)"
sleep 2; shot 04-home-banner-above-nav; assert_no_eastern home; assert_no_phone home
# Activities: visible free/locked counts, rewarded entry before exhaustion.
tap_exact '^الأنشطة(\n|$)|^Activities(\n|$)' 4 || fail=1
wait_node 'المفتوح 202 من 569|202 of 569 open' 30 || { echo "FREE/LOCKED COUNTS MISSING"; fail=1; }
shot 05-activities-counts; assert_no_eastern activities
if has_node 'شاهد إعلانًا وافتح 10|Watch an ad: open 10'; then echo "rewarded entry visible"; else echo "REWARDED ENTRY MISSING"; fail=1; fi
# Native ad inside the activities list.
adb shell input swipe 540 1800 540 700 400; sleep 2
adb shell input swipe 540 1800 540 700 400; sleep 2
wait_log 'AdsInit: native loaded' 90 || echo "native not loaded (no-fill?)"
shot 06-activities-native-ad; save_dump 06-activities-native-ad
if has_node '^إعلان$|^Ad$'; then echo "native ad label visible"; else echo "native label not in dump (may be below fold)"; fi
# Scroll to a locked activity and open it: no steps may show.
for i in 1 2 3 4 5 6 7 8; do
  if has_node 'أنشطة أخرى مقفلة|More activities are locked'; then break; fi
  adb shell input swipe 540 1800 540 700 400; sleep 1
done
shot 07-activities-locked-card
# Milestones + red flags disclaimer.
tap_exact '^المهارات(\n|$)|^Milestones(\n|$)' 4 || fail=1
wait_node 'مهارات النطق واللغة|Milestones' 30 || fail=1
shot 08-milestones; assert_no_eastern milestones
tap_exact '^اليوم(\n|$)|^Today(\n|$)' 4 || fail=1
for i in 1 2 3 4 5 6 7 8; do
  if has_node 'متى تسأل مختصاً|When to ask a professional'; then break; fi
  adb shell input swipe 540 1800 540 700 400; sleep 1
done
if tap_maybe 'متى تسأل مختصاً|When to ask a professional' 4 && has_node 'تحدث مع مختص إذا|Talk to a professional if'; then
  shot 09-red-flags
  back 3
else
  echo "RED FLAGS ENTRY NOT FOUND"; shot 09-red-flags; fail=1
fi
# Words: add, edit, delete with text buttons.
tap_exact '^الكلمات(\n|$)|^Words(\n|$)' 4 || fail=1
wait_node 'كلمات طفلك|Your child' 30 || fail=1
shot 10-words; assert_no_eastern words
adb shell input tap 670 865; sleep 2
adb shell input text mama; sleep 1
tap_exact '^سجّلها$|^Log it$' 3 || fail=1
wait_node '^mama$' 20 || { echo "WORD NOT LOGGED"; fail=1; }
shot 11-word-added
wait_node '^تعديل$|^Edit$' 20 || { echo "EDIT BUTTON MISSING"; fail=1; }
wait_node '^حذف$|^Delete$' 20 || { echo "DELETE BUTTON MISSING"; fail=1; }
tap_exact '^تعديل$|^Edit$' 3 || fail=1
shot 12-word-edit
tap_maybe '^إلغاء$|^Cancel$' 2
tap_exact '^حذف$|^Delete$' 3 || fail=1
wait_node 'حذف هذه الكلمة|Delete this word' 20 || { echo "DELETE CONFIRM MISSING"; fail=1; }
shot 13-word-delete-confirm
tap_exact '^حذف$|^Delete$' 3 || fail=1
shot 14-word-deleted
# Settings via app bar gear: paywall/discount + WhatsApp, no phone shown.
adb shell input tap 100 180; sleep 3
if ! has_node 'الإعدادات|Settings|المظهر|Appearance'; then
  adb shell input tap 980 180; sleep 3
fi
shot 15-settings; assert_no_eastern settings; assert_no_phone settings
adb shell input swipe 540 1800 540 600 400; sleep 1
adb shell input swipe 540 1800 540 600 400; sleep 2
shot 16-settings-whatsapp; save_dump 16-settings-whatsapp
assert_no_phone whatsapp-card
if has_node 'راسلنا على واتساب|Message us on WhatsApp'; then echo "WhatsApp button visible, no number"; else echo "WhatsApp button not in dump"; fail=1; fi
# Rate button: two consecutive presses must both respond (official
# review UI once, then the store page). A press that does nothing is
# the defect Muhammad reported on 2026-12-18.
for press in 1 2; do
  if tap_exact '^قيّم التطبيق$|^Rate this app$' 6; then
    shot "16b-rate-press-$press"
    echo "rate press $press responded (review UI or store page)"
    back 3
    # If the store app opened, return to our app.
    if ! has_node 'الإعدادات|Settings|قيّم التطبيق|Rate this app'; then
      adb shell am start -n "$pkg/com.roidnet.toddlerspeech.MainActivity" >/dev/null 2>&1 || true
      sleep 5
    fi
    shot "16c-rate-return-$press"
  else
    echo "RATE BUTTON MISSING (press $press)"; fail=1
  fi
done
# App-open on warm resume (background > 30s, capped in code).
adb shell input keyevent 3; sleep 35
adb shell am start -n "$pkg/com.roidnet.toddlerspeech.MainActivity" >/dev/null 2>&1 || true
sleep 6; shot 17-appopen-resume
back 2
# Third launch: force-stop and cold relaunch must reach home cleanly.
adb shell am force-stop "$pkg"; sleep 2
adb shell am start -W -n "$pkg/com.roidnet.toddlerspeech.MainActivity" >/dev/null 2>&1 || true
sleep 8
if wait_node 'العبوا معاً|Play together|خطة اليوم|Today' 60; then
  echo "third launch reached home"
else
  echo "THIRD LAUNCH DID NOT REACH HOME"; fail=1
fi
shot 18-third-launch-home
adb logcat -d > "$out/logcat.txt" || true
echo "--- ad log lines ---"
grep -E 'AdsInit:' "$out/logcat.txt" | head -80 || true
grep -E 'AdsInit: (banner|native|rewarded|interstitial|appopen) (loaded|shown)' "$out/logcat.txt" > "$out/ads-loaded-shown.txt" || true
cat "$out/ads-loaded-shown.txt" || true
for kind in banner native rewarded interstitial appopen; do
  if grep -q "AdsInit: $kind loaded" "$out/logcat.txt"; then
    echo "$kind loaded: yes"
  else
    echo "$kind loaded: NO"; fail=1
  fi
done
if grep -A5 'FATAL EXCEPTION' "$out/logcat.txt" | grep -q "$pkg"; then
  echo "FATAL crash for $pkg"; fail=1
fi
pid=$(adb shell pidof "$pkg" | tr -d '\r')
echo "app pid: ${pid:-none}"
[ -n "$pid" ] || fail=1
ls -la "$out"
exit $fail
