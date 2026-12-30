#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# 自动查找 Android SDK 里最新的工具和 android.jar
if [ -n "${ANDROID_HOME:-}" ]; then
  BT=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
  export PATH="$BT:$PATH"
  ANDROID_JAR=${ANDROID_JAR:-$(ls -d "$ANDROID_HOME"/platforms/android-*/android.jar | sort -V | tail -1)}
fi
: "${ANDROID_JAR:?请设置 ANDROID_HOME 或 ANDROID_JAR}"

VER=$(sed -n 's/^version=//p' module/module.prop)
CODE=$(sed -n 's/^versionCode=//p' module/module.prop)
OUT=build/module/system/product/overlay
rm -rf build dist && mkdir -p "$OUT" dist
cp module/module.prop build/module/

aapt2 compile --dir overlay/res -o build/res.zip
aapt2 link -o build/unsigned.apk -I "$ANDROID_JAR" --manifest overlay/AndroidManifest.xml \
  --version-code "$CODE" --version-name "${VER#v}" build/res.zip
zipalign -f 4 build/unsigned.apk build/aligned.apk

# 有固定密钥就用固定的，否则临时生成
KS=${KEYSTORE:-build/temp.jks}
export KS_PASS=${KS_PASS:-android}
[ -f "$KS" ] || keytool -genkeypair -keystore "$KS" -storepass "$KS_PASS" -keypass "$KS_PASS" \
  -alias key -keyalg RSA -keysize 2048 -validity 10000 -dname CN=sakurasnow
apksigner sign --ks "$KS" --ks-pass env:KS_PASS --v4-signing-enabled false \
  --out "$OUT/CutoutOverlay.apk" build/aligned.apk
apksigner verify "$OUT/CutoutOverlay.apk"

(cd build/module && zip -qr "../../dist/K80_NoCutout_${VER}.zip" .)
echo "完成: dist/K80_NoCutout_${VER}.zip"
