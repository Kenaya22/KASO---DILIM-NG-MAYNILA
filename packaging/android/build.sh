#!/usr/bin/env bash
# Builds the Android APK of Kaso: Dilim ng Maynila with Capacitor.
# Needs: Node 20+, Java 17, Android SDK (ANDROID_HOME). GitHub's ubuntu runners have all of these.
# Usage: bash packaging/android/build.sh [version]   -> dist/kaso-dilim-ng-maynila.apk
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
VERSION="${1:-1.0.0}"
APP="$ROOT/build/android-app"
rm -rf "$APP" && mkdir -p "$APP/www" "$APP/assets" "$ROOT/dist"

# 1. Web files (same set as GitHub Pages)
cp -r "$ROOT"/index.html "$ROOT"/manifest.json "$ROOT"/css "$ROOT"/js "$ROOT"/assets "$APP/www/"
cp "$ROOT/packaging/android/package.json" "$ROOT/packaging/android/capacitor.config.json" "$APP/"
cp "$ROOT/assets/icon-512.png" "$APP/assets/logo.png"

cd "$APP"
npm install --no-audit --no-fund
npx cap add android

# 2. Landscape only, fullscreen (hide status + navigation bars)
MAN=android/app/src/main/AndroidManifest.xml
sed -i 's|<activity|<activity android:screenOrientation="sensorLandscape"|' "$MAN"
MAIN=$(find android/app/src/main/java -name MainActivity.java)
cat > "$MAIN" <<'JAVA'
package com.kastudios.kaso;

import android.os.Bundle;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        hideBars();
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) hideBars();
    }

    private void hideBars() {
        WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
        WindowInsetsControllerCompat c = WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
        c.hide(WindowInsetsCompat.Type.systemBars());
        c.setSystemBarsBehavior(WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
    }
}
JAVA

# 3. Version number shown in Android settings
CODE=$(echo "$VERSION" | awk -F. '{ printf "%d", $1*10000 + $2*100 + $3 }')
sed -i "s/versionCode 1/versionCode $CODE/; s/versionName \"1.0\"/versionName \"$VERSION\"/" android/app/build.gradle

# 4. App icon + splash from assets/icon-512.png on the noir background
npx capacitor-assets generate --android --iconBackgroundColor '#0e0c14' --iconBackgroundColorDark '#0e0c14' --splashBackgroundColor '#0e0c14' --splashBackgroundColorDark '#0e0c14'
npx cap sync android

# 5. Build. Signs with the release keystore when ANDROID_KEYSTORE_BASE64 is set, otherwise a debug-signed APK (installs fine from a download).
cd android
chmod +x gradlew
if [ -n "${ANDROID_KEYSTORE_BASE64:-}" ]; then
  echo "$ANDROID_KEYSTORE_BASE64" | base64 -d > "$APP/release.jks"
  ./gradlew --no-daemon assembleRelease
  UNSIGNED=app/build/outputs/apk/release/app-release-unsigned.apk
  BT=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
  "$BT/zipalign" -f 4 "$UNSIGNED" "$APP/aligned.apk"
  "$BT/apksigner" sign --ks "$APP/release.jks" --ks-pass env:ANDROID_KEYSTORE_PASSWORD \
    --ks-key-alias "${ANDROID_KEY_ALIAS:-kaso}" --key-pass env:ANDROID_KEYSTORE_PASSWORD \
    --out "$ROOT/dist/kaso-dilim-ng-maynila.apk" "$APP/aligned.apk"
  rm -f "$APP/release.jks"
else
  ./gradlew --no-daemon assembleDebug
  cp app/build/outputs/apk/debug/app-debug.apk "$ROOT/dist/kaso-dilim-ng-maynila.apk"
fi
echo "APK: $ROOT/dist/kaso-dilim-ng-maynila.apk"
