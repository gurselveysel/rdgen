#!/bin/bash
# GO Baglan Android dokunma testi (emulator, 1080x2400). Her dokunus oncesi uygulama yeniden acilir.
mkdir -p out
PKG=$(adb shell pm list packages | tr -d '\r' | sed 's/package://' | grep -E 'flutter_hbb|rustdesk|baglan' | head -1)
echo "paket: $PKG" | tee out/android-paket.txt
ac() { adb shell am force-stop "$PKG"; adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep "${1:-25}"; }
shot() { adb exec-out screencap -p > "out/android-$1.png"; }
ac 45; shot calisan
dokun() { ac; adb shell input tap "$2" "$3"; sleep 4; shot "$1"; echo "$1 -> ($2,$3)" >> out/android-dokunuslar.txt; }
dokun 01-kimlik-kopyala 949 1021
dokun 02-parola-yenile 835 1230
dokun 03-parola-kopyala 949 1230
dokun 04-mesajlas 404 2262
dokun 05-ekrani-paylas 674 2262
dokun 06-ayarlar 944 2262
# Baglan dugmesi: klavye kapaninca sayfa kaydigi icin konumu ekran goruntusunden okunur
ac; adb shell input tap 360 1718; sleep 2; adb shell input text 123456789; sleep 1; adb shell input keyevent KEYCODE_BACK; sleep 3; shot 07-kimlik-yazildi
adb shell input tap 540 1548; sleep 10; shot 08-baglan-dugmesi
adb shell input keyevent KEYCODE_BACK; sleep 3; shot 09-geri
ac; adb shell input tap 360 1718; sleep 2; adb shell input text 123456789; sleep 1; adb shell input keyevent 66; sleep 10; shot 10-baglan-enter
echo bitti >> out/android-dokunuslar.txt
