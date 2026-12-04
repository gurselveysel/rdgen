#!/bin/bash
# GO Baglan macOS tiklama testi. Her tiklama oncesi uygulama yeniden acilir.
set -a; source go-baglan/ekran/surumler.env; set +a
mkdir -p out
brew install cliclick >/dev/null 2>&1 || true
curl -sSL -o go.dmg "$MACOS_ARM_DMG"
shasum -a 256 go.dmg > out/macos-sha256.txt
hdiutil attach go.dmg -nobrowse -mountpoint /Volumes/go
APP=$(find /Volumes/go -maxdepth 1 -name "*.app" | head -1)
echo "Uygulama: $APP" | tee out/macos-uygulama.txt
cp -R "$APP" /Applications/
NAME=$(basename "$APP" .app)
xattr -cr "/Applications/$NAME.app" || true
ac() { pkill -x "$NAME"; sleep 2; open "/Applications/$NAME.app"; sleep "${1:-25}"; }
ac 60
screencapture -x out/macos-calisan.png || echo "screencapture basarisiz" >> out/macos-uygulama.txt
osascript -e 'tell application "System Events" to get name of every process whose background only is false' >> out/macos-uygulama.txt 2>&1 || true
tikla() { ac; echo BOS | pbcopy; cliclick "c:$2,$3"; sleep 4; screencapture -x "out/macos-$1.png"; echo "$1 -> ($2,$3) pano: $(pbpaste)" >> out/macos-tiklamalar.txt; }
tikla 01-kimlik-kopyala 850 502
tikla 02-parola-yenile 771 561
tikla 03-parola-kopyala 810 561
tikla 04-parola-degistir 851 561
tikla 05-uc-nokta 855 434
tikla 06-ray-cihazlar 144 238
tikla 07-ray-favoriler 144 299
tikla 08-ray-ayarlar 144 650
echo bitti >> out/macos-tiklamalar.txt
