#!/usr/bin/env bash
# UX loop: demo screenshots of native Android Hivogram (invented accounts, offline), one theme per run.
set -x
PKG=app.hivogram.android
ACT=$PKG/org.telegram.ui.LaunchActivity
OUT=${OUT:-shots}; THEME=${THEME:-dark}
mkdir -p "$OUT"
adb wait-for-device
adb root; sleep 3; adb wait-for-device
adb install -r -g "$APK" || exit 1
[ "$THEME" = light ] && adb shell cmd uimode night no || adb shell cmd uimode night yes
adb shell settings put system time_12_24 24
if [ "$SMALL" = 1 ]; then adb shell wm density 540; adb shell settings put system font_scale 1.3; fi
adb shell settings put global sysui_demo_allowed 1
adb shell am broadcast -a com.android.systemui.demo -e command enter
adb shell am broadcast -a com.android.systemui.demo -e command clock -e hhmm 1200
adb shell am broadcast -a com.android.systemui.demo -e command battery -e level 100 -e plugged false
adb shell am broadcast -a com.android.systemui.demo -e command network -e wifi show -e level 4
adb shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false
adb shell am start -W -n $ACT
sleep 10
adb shell am force-stop $PKG
if [ -s ru.xml ]; then
  APPUID=$(adb shell stat -c %u /data/data/$PKG | tr -d '\r')
  adb shell mkdir -p /data/data/$PKG/files
  adb push ru.xml /data/data/$PKG/files/hivogram_ru.xml
  adb shell chown -R $APPUID:$APPUID /data/data/$PKG/files
  adb shell restorecon -R /data/data/$PKG/files || true
fi
adb shell svc wifi disable
adb shell svc data disable
adb shell cmd connectivity airplane-mode enable || adb shell settings put global airplane_mode_on 1
# warm-up start: demo accounts + theme get saved, so the first screen is already in the right theme
adb shell am start -W -n $ACT --ez hivogram_demo true --es hivogram_screen chats --es hivogram_theme $THEME
sleep 20
adb shell am force-stop $PKG
n=0
for screen in chats inbox features queue inbox_sort crm group account account_switch account_actions calls settings prefs tabs accounts search broadcasts broadcast_new broadcast_edit broadcast_recipients broadcast_history broadcast_log broadcast_log_open templates template_edit chat_templates groups lock lock_revealed ghost history history_settings quiet ai business chat chat_menu; do
  n=$((n+1))
  adb shell am force-stop $PKG
  adb shell am start -W -n $ACT --ez hivogram_demo true --es hivogram_screen $screen --es hivogram_theme $THEME
  [ $n = 1 ] && sleep 12
  sleep 9
  adb exec-out screencap -p > "$OUT/$(printf %02d $n)-$screen.png"
  case $screen in settings|prefs|tabs|accounts|broadcast_new|broadcast_edit|broadcast_history|broadcast_log_open|template_edit|groups|lock|ghost|history_settings|quiet|ai|business|crm)
    adb shell input swipe 540 1800 540 500 400; sleep 2
    adb exec-out screencap -p > "$OUT/$(printf %02d $n)-$screen-2.png";;
  esac
done
adb logcat -d -b crash > "$OUT/crash.txt" 2>&1 || true
ls "$OUT" | wc -l
