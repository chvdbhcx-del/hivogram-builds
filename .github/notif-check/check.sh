#!/usr/bin/env bash
# Background notifications check of native Android Hivogram on an emulator (no account needed):
# service in the foreground, keep-alive alarm armed, restart after an update without opening the app, no crashes.
set -u
OUT=${OUT:-out}; mkdir -p "$OUT"
adb install -r -g "$APK" >/dev/null 2>&1 || adb install -r "$APK"
PKG=$(adb shell pm list packages | tr -d '\r' | sed -n 's/^package://p' | grep -i hivogram | head -n1)
echo "package: $PKG" | tee "$OUT/report.txt"
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 25
adb shell screencap -p /sdcard/s.png && adb pull /sdcard/s.png "$OUT/1-launched.png" >/dev/null
r() { echo "== $1" | tee -a "$OUT/report.txt"; shift; "$@" 2>&1 | tr -d '\r' | tee -a "$OUT/report.txt"; }
r "service after launch" sh -c "adb shell dumpsys activity services $PKG | grep -E 'ServiceRecord|isForeground|foregroundServiceType' | head -20"
r "keep-alive alarm" sh -c "adb shell dumpsys alarm | grep -B2 -A4 -i 'KEEP_ALIVE' | head -30"
r "notification channels" sh -c "adb shell dumpsys notification | grep -i -A2 'hivogramKeepAlive' | head -10"
r "POST_NOTIFICATIONS" sh -c "adb shell dumpsys package $PKG | grep POST_NOTIFICATIONS | head -3"
# Update the app while it is in the background: the old process dies, the service must come back by itself
adb shell input keyevent KEYCODE_HOME; sleep 3
adb shell am kill "$PKG"; sleep 2
adb install -r "$APK" >/dev/null 2>&1
sleep 25
r "process after update (not opened)" sh -c "adb shell pidof $PKG || echo 'no process'"
r "service after update (not opened)" sh -c "adb shell dumpsys activity services $PKG | grep -E 'ServiceRecord|isForeground' | head -10"
r "alarm after update" sh -c "adb shell dumpsys alarm | grep -c -i 'KEEP_ALIVE'"
# Deep sleep: force Doze and step it, the service must stay
adb shell dumpsys battery unplug; adb shell dumpsys deviceidle force-idle >/dev/null; sleep 20
r "service in Doze" sh -c "adb shell dumpsys activity services $PKG | grep -E 'ServiceRecord|isForeground' | head -10"
adb shell dumpsys deviceidle unforce >/dev/null; adb shell dumpsys battery reset
r "crashes" sh -c "adb logcat -d | grep -E 'FATAL EXCEPTION|AndroidRuntime|ForegroundService|Hivogram|keepalive' | head -60"
adb logcat -d > "$OUT/logcat.txt"
