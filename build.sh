#!/bin/bash
# 日清 APP 一键出 APK 脚本
# 环境要求:JDK 17 + Android SDK (build-tools 34.0.0, platforms;android-34)

set -e

# 配环境(按你电脑实际路径改)
export JAVA_HOME=${JAVA_HOME:-/opt/jdk-17}
export ANDROID_HOME=${ANDROID_HOME:-/opt/android-sdk}
export ANDROID_SDK_ROOT=$ANDROID_HOME
BUILD_TOOLS="$ANDROID_HOME/build-tools/34.0.0"
ANDROID_JAR="$ANDROID_HOME/platforms/android-34/android.jar"

AAPT2="$BUILD_TOOLS/aapt2"
D8="$BUILD_TOOLS/d8"
APKSIGNER="$BUILD_TOOLS/apksigner"
ZIPALIGN="$BUILD_TOOLS/zipalign"

# 准备目录
mkdir -p android/app/src/main/java/com/riqing/app
mkdir -p android/app/src/main/res/{values,mipmap-hdpi,mipmap-mdpi,mipmap-xhdpi,mipmap-xxhdpi,mipmap-xxxhdpi,assets}
mkdir -p android/app/src/main/res/values

# AndroidManifest.xml
cat > android/app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.riqing.app"
    android:versionCode="1"
    android:versionName="1.0.0">

    <uses-sdk android:minSdkVersion="23" android:targetSdkVersion="34" />

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.VIBRATE" />

    <application
        android:label="@string/app_name"
        android:icon="@mipmap/ic_launcher"
        android:allowBackup="true"
        android:supportsRtl="true"
        android:usesCleartextTraffic="false"
        android:theme="@style/AppTheme">

        <activity
            android:name=".MainActivity"
            android:label="@string/app_name"
            android:exported="true"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|locale|smallestScreenSize|screenLayout|uiMode"
            android:theme="@style/AppTheme.NoActionBar">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

# MainActivity.java
cat > android/app/src/main/java/com/riqing/app/MainActivity.java << 'EOF'
package com.riqing.app;

import android.app.Activity;
import android.os.Bundle;
import android.view.WindowManager;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

public class MainActivity extends Activity {
    private WebView webView;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setFlags(
            WindowManager.LayoutParams.FLAG_FULLSCREEN,
            WindowManager.LayoutParams.FLAG_FULLSCREEN
        );

        webView = new WebView(this);
        WebSettings ws = webView.getSettings();
        ws.setJavaScriptEnabled(true);
        ws.setDomStorageEnabled(true);
        ws.setDatabaseEnabled(true);
        ws.setCacheMode(WebSettings.LOAD_DEFAULT);
        ws.setUseWideViewPort(true);
        ws.setLoadWithOverviewMode(true);
        ws.setAllowFileAccess(true);
        ws.setBuiltInZoomControls(false);

        webView.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, String url) {
                view.loadUrl(url);
                return true;
            }
        });

        setContentView(webView);
        webView.loadUrl("file:///android_asset/index.html");
    }

    @Override
    public void onBackPressed() {
        if (webView.canGoBack()) {
            webView.goBack();
        } else {
            super.onBackPressed();
        }
    }
}
EOF

# 资源
cat > android/app/src/main/res/values/strings.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">日清</string>
</resources>
EOF

cat > android/app/src/main/res/values/styles.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="AppTheme" parent="android:Theme.Material.Light.NoActionBar">
        <item name="android:windowBackground">@android:color/white</item>
    </style>
    <style name="AppTheme.NoActionBar" parent="AppTheme"/>
</resources>
EOF

# 复制图标
for dpi in hdpi mdpi xhdpi xxhdpi xxxhdpi; do
    cp icon-192.png "android/app/src/main/res/mipmap-${dpi}/ic_launcher.png"
done

# 复制网页资源到 assets
cp index.html manifest.webmanifest sw.js icon.svg icon-*.png android/app/src/main/res/assets/ 2>/dev/null || true
cd android/app/src/main/res/assets && ls
cd ../../../../../

# 构建
cd android/app/src/main
echo "==> 1. 编译资源"
"$AAPT2" compile --dir res -o res/resources.zip

echo "==> 2. 链接 APK"
"$AAPT2" link \
  -I "$ANDROID_JAR" \
  --manifest AndroidManifest.xml \
  -R res/resources.zip \
  --auto-add-overlay \
  --java res/src-gen \
  -o res/app.unsigned.apk

echo "==> 3. 编译 Java"
mkdir -p res/obj
javac -source 1.8 -target 1.8 -d res/obj -classpath "$ANDROID_JAR" \
  java/com/riqing/app/MainActivity.java

echo "==> 4. 转 dex"
"$D8" --output res/ res/obj/com/riqing/app/*.class --lib "$ANDROID_JAR"

echo "==> 5. 加 dex + assets"
cd res
zip app.unsigned.apk classes.dex > /dev/null
zip -r app.unsigned.apk assets/ > /dev/null

echo "==> 6. zipalign"
"$ZIPALIGN" -f 4 app.unsigned.apk app.aligned.apk

echo "==> 7. 生成 keystore(若不存在)"
if [ ! -f debug.keystore ]; then
    keytool -genkey -v -keystore debug.keystore -alias androiddebugkey \
        -keyalg RSA -keysize 2048 -validity 10000 \
        -dname "CN=Android Debug,O=Android,C=US" \
        -storepass android -keypass android
fi

echo "==> 8. 签名"
"$APKSIGNER" sign --ks debug.keystore --ks-pass pass:android --key-pass pass:android \
    --out riqing.apk app.aligned.apk

echo "==> 9. 验证"
"$APKSIGNER" verify riqing.apk && echo "✓ 签名通过"

cd ../../../../..
echo ""
echo "✅ 出包成功!"
ls -la android/app/src/main/res/riqing.apk
