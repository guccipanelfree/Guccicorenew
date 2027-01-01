#!/bin/bash

# ==========================================
# GUCCI LOADER - FULL COMPLETE BUILD SCRIPT
# ==========================================

wget -q https://services.gradle.org/distributions/gradle-8.2-bin.zip; unzip -q gradle-8.2-bin.zip; export PATH="$PWD/gradle-8.2/bin:$PATH"
rm -rf app *.gradle *.properties; mkdir -p app/src/main/java/com/example/shtile app/src/main/res/drawable app/src/main/res/layout app/src/main/res/values app/src/main/assets

# ==========================================
# CRITICAL ASSETS — Core & Brutal only
# ==========================================
echo "Copying Core & Brutal to assets..."
mkdir -p app/src/main/assets

# Direct Gucci_core / Gucci_brutal
for file in Gucci_core Gucci_brutal; do
    if [ -f "$file" ]; then
        cp "$file" app/src/main/assets/
        echo "✅ Copied: $file"
    fi
done

# Fallback: agar pehle se sys_1.bin / sys_2.bin naam se hain
[ -f "sys_1.bin" ] && cp sys_1.bin app/src/main/assets/sys_1.bin && echo "✅ Copied fallback: sys_1.bin"
[ -f "sys_2.bin" ] && cp sys_2.bin app/src/main/assets/sys_2.bin && echo "✅ Copied fallback: sys_2.bin"
[ -d "drivers" ] && cp -r drivers app/src/main/assets/ && echo "✅ Copied: drivers/"

# Rename agar Gucci_core/Gucci_brutal copied hain
mv app/src/main/assets/Gucci_core   app/src/main/assets/sys_1.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_brutal app/src/main/assets/sys_2.bin 2>/dev/null || true

echo "Core & Brutal ready in assets as sys_1.bin / sys_2.bin"
cat > settings.gradle << 'EOF'
pluginManagement { 
    repositories { 
        google()
        maven { url 'https://maven.aliyun.com/repository/gradle-plugin' }
        maven { url 'https://maven.aliyun.com/repository/public' }
        mavenCentral()
        gradlePluginPortal() 
    } 
}
dependencyResolutionManagement { 
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { 
        google()
        maven { url 'https://maven.aliyun.com/repository/public' }
        maven { url 'https://maven.aliyun.com/repository/google' }
        mavenCentral() 
        maven { url 'https://jitpack.io' } // StringFog ke liye
    } 
}
rootProject.name = "GucciLoader"
include ':app'
EOF
cat > build.gradle << 'EOF'
buildscript {
    repositories {
        google()
        mavenCentral()
        maven { url 'https://jitpack.io' }
    }
    dependencies {
        classpath 'com.github.megatronking.stringfog:gradle-plugin:5.2.0'
        classpath 'com.github.megatronking.stringfog:xor:5.0.0'
    }
}
plugins {
    id 'com.android.application' version '8.2.2' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.22' apply false
}
EOF
cat > gradle.properties << 'EOF'
android.useAndroidX=true
android.nonTransitiveRClass=true
org.gradle.jvmargs=-Xmx2048m
android.enableR8.fullMode=true

# 🚀 RESOURCE OBFUSCATION: Hides image names and resource IDs
android.enableResourceOptimizations=true
EOF
# ==========================================
# 1. GENERATE KEYSTORE
# ==========================================
if [ ! -f "my-release-key.jks" ]; then
    keytool -genkey -v -keystore my-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias my-alias -storepass password123 -keypass password123 -dname "CN=Gucci, OU=Dev, O=Gucci, L=City, S=State, C=US"
fi
# ==========================================
# 2. APP BUILD GRADLE
# ==========================================
cat > app/build.gradle << 'EOF'
plugins { 
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android' 
}
apply plugin: 'stringfog'
import com.github.megatronking.stringfog.plugin.kg.RandomKeyGenerator
import com.github.megatronking.stringfog.plugin.StringFogMode

stringfog {
    implementation 'com.github.megatronking.stringfog.xor.StringFogImpl'
    enable true
    kg new RandomKeyGenerator()
    mode StringFogMode.base64
}

android {
    namespace 'com.example.shtile'
    compileSdk 34
    defaultConfig { 
        applicationId "com.example.shtile"
        minSdk 24
        targetSdk 34
        versionCode 76
        versionName "76.0"

        // 🚀 FIX: Sirf ARM ABIs rakho — x86/x86_64 hata do
        // (XProtector ke shell libs sirf ARM ke liye hain, aur real phones ARM64 hote hain)
        ndk {
            abiFilters 'arm64-v8a', 'armeabi-v7a'
        }
    }
    compileOptions { sourceCompatibility JavaVersion.VERSION_17; targetCompatibility JavaVersion.VERSION_17 }
    kotlinOptions { jvmTarget = '17' }
    
    signingConfigs {
        release {
            storeFile rootProject.file('my-release-key.jks')
            storePassword "password123"
            keyAlias "my-alias"
            keyPassword "password123"
        }
    }
    buildTypes {
        release {
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
            signingConfig signingConfigs.release
        }
        debug {
            minifyEnabled false
            shrinkResources false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
            signingConfig signingConfigs.release
        }
    }
    androidResources {
        noCompress 'so', 'dex'
    }
    packagingOptions {
        jniLibs {
            useLegacyPackaging = true
        }
    }
}
dependencies {
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'androidx.core:core-ktx:1.12.0'
    implementation 'androidx.constraintlayout:constraintlayout:2.1.4'
    implementation 'androidx.lifecycle:lifecycle-runtime-ktx:2.7.0'
    implementation 'com.google.android.material:material:1.11.0'
    implementation 'org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.3'
    implementation 'dev.rikka.shizuku:api:13.1.5'
    implementation 'dev.rikka.shizuku:provider:13.1.5'
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation 'com.github.megatronking.stringfog:xor:5.0.0'

    // 🚀 Termux TerminalView (real PTY + ANSI terminal emulator)
    implementation 'com.github.termux.termux-app:terminal-view:v0.118.1'
    implementation 'com.github.termux.termux-app:terminal-emulator:v0.118.1'
}
EOF
cat > app/proguard-rules.pro << 'EOF'
# 🚨 Keep critical classes
-keep class com.example.shtile.ShellInjector { *; }
-keep class com.example.shtile.AudioRouter { *; }
-keep class com.example.shtile.SecurityUtils { *; }
-keep class com.example.shtile.MainActivity { *; }
-keep class com.example.shtile.LoginActivity { *; }
-keep class com.example.shtile.CoreTerminalActivity { *; }
-keep class com.example.shtile.PasteEngine { *; }
-keep class com.example.shtile.RemoteAssetHelper { *; }

# Shizuku
-keep class rikka.shizuku.** { *; }
-dontwarn rikka.shizuku.**

# 🚀 Termux TerminalView + TerminalSession (essential — native JNI + reflection)
-keep class com.termux.terminal.** { *; }
-keep class com.termux.view.** { *; }
-keep class com.termux.shared.** { *; }
-dontwarn com.termux.**

# Standard Android
-keepattributes *Annotation*
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
EOF
cat > app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MICROPHONE" />
<uses-permission android:name="android.permission.QUERY_ALL_PACKAGES" />
<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
<uses-permission android:name="moe.shizuku.manager.permission.API_V23" />
<queries><intent><action android:name="android.intent.action.TTS_SERVICE" /></intent></queries>
<application android:allowBackup="false" android:fullBackupContent="false" android:usesCleartextTraffic="false" android:requestLegacyExternalStorage="true" android:label="@string/app_name" android:icon="@drawable/ic_app_icon" android:theme="@style/AppTheme" android:networkSecurityConfig="@xml/network_security_config">
<activity android:name=".LoginActivity" android:exported="true" android:launchMode="singleTop"/>
<activity android:name=".MainActivity" android:exported="false"/>
<activity android:name=".HideAppsActivity" android:exported="false"/>
<activity android:name=".TerminalActivity" android:exported="false"/>
<activity android:name=".CoreTerminalActivity" android:exported="false"/>
<activity android:name=".DriverLoaderActivity" android:exported="false"/>
<activity android:name=".ClearReportActivity" android:exported="false"/>
<activity android:name=".GucciVoiceActivity" android:exported="false"/>
<activity android:name=".TransparentActivity" android:exported="false" android:theme="@android:style/Theme.Translucent.NoTitleBar" android:excludeFromRecents="true" android:taskAffinity="" android:noHistory="true"/>
<activity android:name=".TransparentModsActivity" android:exported="false" android:theme="@android:style/Theme.Translucent.NoTitleBar" android:excludeFromRecents="true" android:taskAffinity="" android:noHistory="true"/>
<activity android:name=".TransparentVoiceActivity" android:exported="false" android:theme="@android:style/Theme.Translucent.NoTitleBar" android:excludeFromRecents="true" android:taskAffinity="" android:noHistory="true"/>
<activity-alias android:name=".MainActivityAlias" android:targetActivity=".LoginActivity" android:exported="true" android:enabled="true" android:label="Settings" android:icon="@drawable/ic_app_icon"><intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter></activity-alias>
<service android:name=".RunnerService" android:exported="false" android:foregroundServiceType="dataSync"/>
<service android:name=".RebootService" android:exported="false" android:foregroundServiceType="dataSync"/>
<service android:name=".TimerService" android:exported="false" android:foregroundServiceType="dataSync"/>
<service android:name=".FloaterOverlayService" android:exported="false" android:foregroundServiceType="specialUse"><property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE" android:value="Overlay for Game Mods" /></service>
<service android:name=".GucciModsOverlayService" android:exported="false" android:foregroundServiceType="specialUse"><property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE" android:value="Overlay for Gucci Mods" /></service>
<service android:name=".GucciVoiceService" android:exported="false" android:foregroundServiceType="mediaPlayback|microphone" />
<service android:name=".SafeTileService" android:exported="true" android:icon="@drawable/ic_tile_normal" android:label="Boost" android:permission="android.permission.BIND_QUICK_SETTINGS_TILE"><intent-filter><action android:name="android.service.quicksettings.action.QS_TILE"/></intent-filter></service>
<service android:name=".BrutalTileService" android:exported="true" android:icon="@drawable/ic_tile_brutal" android:label="Turbo Mode" android:permission="android.permission.BIND_QUICK_SETTINGS_TILE"><intent-filter><action android:name="android.service.quicksettings.action.QS_TILE"/></intent-filter></service>
<service android:name=".FocusTileService" android:exported="true" android:icon="@drawable/ic_tile_focus" android:label="Focus Mode" android:permission="android.permission.BIND_QUICK_SETTINGS_TILE"><intent-filter><action android:name="android.service.quicksettings.action.QS_TILE"/></intent-filter></service>
<service android:name=".PayTileService" android:exported="true" android:icon="@drawable/ic_tile_pay" android:label="Payment Protection" android:permission="android.permission.BIND_QUICK_SETTINGS_TILE"><intent-filter><action android:name="android.service.quicksettings.action.QS_TILE"/></intent-filter></service>
<service android:name=".FloaterTileService" android:exported="true" android:icon="@drawable/ic_tile_floater" android:label="Floater" android:permission="android.permission.BIND_QUICK_SETTINGS_TILE"><intent-filter><action android:name="android.service.quicksettings.action.QS_TILE"/></intent-filter></service>
<service android:name=".GucciModsTileService" android:exported="true" android:icon="@drawable/ic_gucci_mods" android:label="GUCCI MODS" android:permission="android.permission.BIND_QUICK_SETTINGS_TILE"><intent-filter><action android:name="android.service.quicksettings.action.QS_TILE"/></intent-filter></service>
<service android:name=".GucciVoicesTileService" android:exported="true" android:icon="@drawable/ic_voice" android:label="Gucci Voices" android:permission="android.permission.BIND_QUICK_SETTINGS_TILE"><intent-filter><action android:name="android.service.quicksettings.action.QS_TILE"/></intent-filter></service>
<receiver android:name=".PackageReceiver" android:exported="true"><intent-filter><action android:name="android.intent.action.PACKAGE_ADDED"/><action android:name="android.intent.action.PACKAGE_REPLACED"/><data android:scheme="package"/></intent-filter></receiver>
<provider android:name="rikka.shizuku.ShizukuProvider" android:authorities="${applicationId}.shizuku" android:enabled="true" android:exported="true" android:multiprocess="false" android:permission="android.permission.INTERACT_ACROSS_USERS_FULL" />
</application>
</manifest>
EOF
# ==========================================
# XML RESOURCES
# ==========================================

mkdir -p app/src/main/res/xml
cat > app/src/main/res/xml/network_security_config.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="false">
        <trust-anchors>
            <certificates src="system" />
        </trust-anchors>
    </base-config>
</network-security-config>
EOF
cat > app/src/main/res/values/styles.xml << 'EOF'
<resources><style name="AppTheme" parent="Theme.Material3.Dark.NoActionBar"></style></resources>
EOF

cat > app/src/main/res/values/colors.xml << 'EOF'
<resources>
<color name="bg_main">#07090C</color><color name="accent_green">#00E5A0</color><color name="accent_red">#FF4D4D</color><color name="text_primary">#FFFFFF</color><color name="text_secondary">#8B949E</color><color name="card_bg">#12161F</color><color name="card_stroke">#1F2633</color><color name="switch_track">#33FFFFFF</color>
</resources>
EOF

cat > app/src/main/res/values/strings.xml << 'EOF'
<resources><string name="app_name">GUCCI LOADER</string></resources>
EOF

# Delete old vector icon
rm -f app/src/main/res/drawable/ic_app_icon.xml

# Download new photo icon
echo "Downloading new App Icon..."
curl -L -o app/src/main/res/drawable/ic_app_icon.jpg "https://cdn.phototourl.com/anon/2026-11-22-795d5e6c-929e-4ccc-a0b4-3a465e8bc638.jpg"
echo "App Icon set successfully!"
cat > app/src/main/res/drawable/ic_voice.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#00E5A0"
        android:pathData="M12,14c1.66,0 3,-1.34 3,-3V5c0,-1.66 -1.34,-3 -3,-3S9,3.34 9,5v6c0,1.66 1.34,3 3,3zM17,11c0,2.76 -2.24,5 -5,5s-5,-2.24 -5,-5H5c0,3.53 2.61,6.43 6,6.92V21h2v-3.08c3.39,-0.49 6,-3.39 6,-6.92h-2z"/>
</vector>
EOF

cat > app/src/main/res/drawable/bg_box_dark.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android"><solid android:color="#151B23"/><corners android:radius="12dp"/><stroke android:width="1dp" android:color="#232A35"/></shape>
EOF

cat > app/src/main/res/drawable/bg_circle_grey.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval"><solid android:color="#1F2633"/></shape>
EOF

cat > app/src/main/res/drawable/ic_minimize.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M5,11h14v2H5z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_close.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M18.3,5.71L12.41,11.6 6.53,5.71 5.12,7.12 11,13 5.12,18.88 6.53,20.29 12.41,14.41 18.3,20.29 19.71,18.88 13.83,13 19.71,7.12z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_tile_floater.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM12,20c-4.41,0 -8,-3.59 -8,-8s3.59,-8 8,-8 8,3.59 8,8 -3.59,8 -8,8zM11,7h2v5.41l3.29,3.29 -1.41,1.41 -3.88,-3.88V7z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_terminal.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M20,4H4C2.89,4 2.01,4.89 2.01,6L2,18c0,1.11 0.89,2 2,2h16c1.11,0 2,-0.89 2,-2V6C22,4.89 21.11,4 20,4zM20,18H4v-6h16V18zM20,8H4V6h16V8zM6.5,13.5l2.5,2.5l-2.5,2.5L5,17l1.5,-1.5L5,14L6.5,13.5zM11,18h6v-1.5h-6V18z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_tile_normal.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:fillType="evenOdd" android:pathData="M12,1.5 C14.5,4.5 16,6.5 16,7 L8,7 C8,6.5 9.5,4.5 12,1.5 Z M7.5,8 L16.5,8 L16.5,15.5 L7.5,15.5 Z M12,9 A1.8,1.8 0 1,0 12,12.6 A1.8,1.8 0 1,0 12,9 Z M7.5,12 C4.5,13 3,15.5 3,19.5 L3,21 L7.5,16.5 Z M16.5,12 C19.5,13 21,15.5 21,19.5 L21,21 L16.5,16.5 Z M8,16 L16,16 L16,18 L8,18 Z M9.5,18.5 C9.5,18.5 10.5,21 12,23.5 C13.5,21 14.5,18.5 14.5,18.5 L13,20.5 L12,19 L11,20.5 Z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_tile_brutal.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M7,2v11h3v9l7,-12h-4l4,-8z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_tile_focus.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M12,7c2.76,0 5,2.24 5,5 0,0.65 -0.13,1.26 -0.36,1.83l2.92,2.92c1.51,-1.26 2.7,-2.89 3.43,-4.75 -1.73,-4.39 -6,-7.5 -11,-7.5 -1.4,0 -2.74,0.25 -3.98,0.7l2.16,2.16C10.74,7.13 11.35,7 12,7zM2,4.27l2.28,2.28 0.46,0.46C3.08,8.3 1.78,10.02 1,12c1.73,4.39 6,7.5 11,7.5 1.55,0 3.03,-0.3 4.38,-0.84l0.42,0.42L19.73,22 21,20.73 3.27,3 2,4.27z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_hide.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M12,7c2.76,0 5,2.24 5,5 0,0.65 -0.13,1.26 -0.36,1.83l2.92,2.92c1.51,-1.26 2.7,-2.89 3.43,-4.75 -1.73,-4.39 -6,-7.5 -11,-7.5 -1.4,0 -2.74,0.25 -3.98,0.7l2.16,2.16C10.74,7.13 11.35,7 12,7zM2,4.27l2.28,2.28 0.46,0.46C3.08,8.3 1.78,10.02 1,12c1.73,4.39 6,7.5 11,7.5 1.55,0 3.03,-0.3 4.38,-0.84l0.42,0.42L19.73,22 21,20.73 3.27,3 2,4.27z"/></vector>
EOF

cat > app/src/main/res/drawable/ic_tile_pay.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24"><path android:fillColor="#FFFFFFFF" android:pathData="M12,1L3,5v6c0,5.55 3.84,10.74 9,12 5.16,-1.26 9,-6.45 9,-12V5l-9,-4zm-2,16l-4,-4 1.41,-1.41L10,14.17l6.59,-6.59L18,9l-8,8z"/></vector>
EOF
cat > app/src/main/res/drawable/ic_gucci_gang.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="100dp"
    android:height="100dp"
    android:viewportWidth="100"
    android:viewportHeight="100">
    
    <!-- Yellow Face Background -->
    <path
        android:fillColor="#FFD700"
        android:pathData="M50,5 C74.85,5 95,25.15 95,50 C95,74.85 74.85,95 50,95 C25.15,95 5,74.85 5,50 C5,25.15 25.15,5 50,5 Z" />
        
    <!-- Left Eye -->
    <path
        android:fillColor="#000000"
        android:pathData="M35,35 C38.31,35 41,37.69 41,41 C41,44.31 38.31,47 35,47 C31.69,47 29,44.31 29,41 C29,37.69 31.69,35 35,35 Z" />
        
    <!-- Right Eye -->
    <path
        android:fillColor="#000000"
        android:pathData="M65,35 C68.31,35 71,37.69 71,41 C71,44.31 68.31,47 65,47 C61.69,47 59,44.31 59,41 C59,37.69 61.69,35 65,35 Z" />
        
    <!-- Smile (Happy Face Curve) -->
    <path
        android:strokeColor="#000000"
        android:strokeWidth="6"
        android:strokeLineCap="round"
        android:fillColor="#00000000"
        android:pathData="M 30,60 Q 50,85 70,60" />
</vector>
EOF

# LAYOUTS
cat > app/src/main/res/layout/dialog_root.xml << 'EOF'
<com.google.android.material.card.MaterialCardView xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="24dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="32dp" android:gravity="center">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="ROOT / ADB REQUIRED" android:textColor="@color/text_primary" android:textSize="22sp" android:textStyle="bold" android:layout_marginBottom="12dp"/>
<TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:text="GUCCI LOADER requires Root Permission or Shizuku (ADB) to function properly." android:textColor="@color/text_secondary" android:textSize="15sp" android:gravity="center" android:layout_marginBottom="24dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnGrant" android:layout_width="match_parent" android:layout_height="56dp" android:text="GRANT ROOT" android:textColor="#000000" app:backgroundTint="@color/accent_green" app:cornerRadius="16dp" android:layout_marginBottom="12dp" android:textStyle="bold"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnShizuku" style="@style/Widget.MaterialComponents.Button.OutlinedButton" android:layout_width="match_parent" android:layout_height="56dp" android:text="USE SHIZUKU (ADB)" app:strokeColor="@color/accent_green" app:cornerRadius="16dp" android:textColor="@color/accent_green" android:textStyle="bold" android:layout_marginBottom="12dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnNoRoot" style="@style/Widget.MaterialComponents.Button.OutlinedButton" android:layout_width="match_parent" android:layout_height="56dp" android:text="CONTINUE WITHOUT ROOT" app:strokeColor="#F59E0B" app:cornerRadius="16dp" android:textColor="#F59E0B" android:textStyle="bold" android:layout_marginBottom="12dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnExit" style="@style/Widget.MaterialComponents.Button.OutlinedButton" android:layout_width="match_parent" android:layout_height="56dp" android:text="EXIT" app:strokeColor="@color/accent_red" app:cornerRadius="16dp" android:textColor="@color/accent_red" android:textStyle="bold"/>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
EOF
cat > app/src/main/res/layout/activity_login.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:background="@drawable/bg_cyber_screen"
    android:gravity="center"
    android:padding="24dp">

    <ImageView
        android:layout_width="110dp"
        android:layout_height="110dp"
        android:src="@drawable/ic_gg_crown_logo"
        android:layout_marginBottom="8dp"/>

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="GUCCI"
        android:textColor="#E6EDF3"
        android:textSize="34sp"
        android:textStyle="bold"
        android:fontFamily="sans-serif-black"
        android:letterSpacing="0.1"
        android:shadowColor="#00E5A0"
        android:shadowDx="0"
        android:shadowDy="0"
        android:shadowRadius="12"/>

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="LOADER"
        android:textColor="#00FF88"
        android:textSize="28sp"
        android:textStyle="bold|italic"
        android:fontFamily="sans-serif-black"
        android:letterSpacing="0.15"
        android:layout_marginTop="-10dp"
        android:shadowColor="#00E5A0"
        android:shadowDx="0"
        android:shadowDy="0"
        android:shadowRadius="10"/>

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="──  Premium Panel  ──"
        android:textColor="#8B949E"
        android:textSize="13sp"
        android:layout_marginTop="4dp"
        android:layout_marginBottom="32dp"/>

    <!-- Glowing Neon Login Card -->
    <com.google.android.material.card.MaterialCardView
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        app:cardBackgroundColor="#080E14"
        app:cardCornerRadius="18dp"
        app:strokeColor="#00E5A0"
        app:strokeWidth="1.5dp"
        app:cardElevation="12dp">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:padding="18dp">

            <!-- Input Box -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="52dp"
                android:orientation="horizontal"
                android:gravity="center_vertical"
                android:background="@drawable/bg_neon_input"
                android:paddingStart="14dp"
                android:paddingEnd="14dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="👤"
                    android:textSize="18sp"
                    android:layout_marginEnd="10dp"/>

                <EditText
                    android:id="@+id/keyInput"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="match_parent"
                    android:hint="Enter License Key..."
                    android:textColor="#FFFFFF"
                    android:textColorHint="#6E7681"
                    android:background="#00000000"
                    android:textSize="15sp"
                    android:inputType="textNoSuggestions"
                    android:singleLine="true"/>
            </LinearLayout>

            <!-- LOGIN BUTTON -->
            <com.google.android.material.button.MaterialButton
                android:id="@+id/loginBtn"
                android:layout_width="match_parent"
                android:layout_height="56dp"
                android:layout_marginTop="16dp"
                android:text="🛡️  LOGIN  »"
                android:textColor="#000000"
                android:textSize="17sp"
                android:textStyle="bold"
                android:letterSpacing="0.08"
                app:backgroundTint="#00E5A0"
                app:cornerRadius="14dp"/>

            <TextView
                android:id="@+id/deviceIdText"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_gravity="center_horizontal"
                android:layout_marginTop="14dp"
                android:text="Device ID: Loading..."
                android:textColor="#8B949E"
                android:textSize="12sp"/>
        </LinearLayout>
    </com.google.android.material.card.MaterialCardView>

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="POWERED BY GUCCI"
        android:textColor="#4A5568"
        android:textSize="11sp"
        android:letterSpacing="0.2"
        android:layout_marginTop="40dp"/>
</LinearLayout>
EOF

cat > app/src/main/res/layout/list_item_app.xml << 'EOF'
<com.google.android.material.card.MaterialCardView xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="wrap_content" android:layout_marginBottom="8dp" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:padding="12dp" android:gravity="center_vertical">
<ImageView android:id="@+id/appIcon" android:layout_width="44dp" android:layout_height="44dp"/>
<LinearLayout android:layout_width="0dp" android:layout_weight="1" android:layout_height="wrap_content" android:orientation="vertical" android:paddingStart="12dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:gravity="center_vertical">
<View android:id="@+id/safetyDot" android:layout_width="10dp" android:layout_height="10dp" android:background="@drawable/bg_circle_grey" android:layout_marginEnd="6dp"/>
<TextView android:id="@+id/appName" android:layout_width="wrap_content" android:layout_height="wrap_content" android:textColor="@color/text_primary" android:textSize="15sp" android:textStyle="bold"/>
</LinearLayout>
<TextView android:id="@+id/appPkg" android:layout_width="wrap_content" android:layout_height="wrap_content" android:textColor="@color/text_secondary" android:textSize="11sp"/>
</LinearLayout>
<com.google.android.material.checkbox.MaterialCheckBox android:id="@+id/appCheck" android:layout_width="wrap_content" android:layout_height="wrap_content" app:buttonTint="@color/accent_green" android:layout_marginEnd="8dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnOptions" style="@style/Widget.MaterialComponents.Button.TextButton" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="⚙️" android:textSize="20sp" android:minWidth="0dp" android:padding="8dp"/>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
EOF

cat > app/src/main/res/layout/activity_main.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/bg_cyber_screen"
    android:fillViewport="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="16dp"
        android:gravity="center_horizontal">

        <!-- BIG GG Crown Logo -->
        <ImageView
            android:layout_width="110dp"
            android:layout_height="110dp"
            android:src="@drawable/ic_gg_crown_logo"
            android:layout_marginTop="6dp"/>

        <!-- HUGE Title -->
        <TextView
            android:id="@+id/titleText"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="GUCCI"
            android:textColor="#F5FAFF"
            android:textSize="44sp"
            android:textStyle="bold"
            android:fontFamily="sans-serif-black"
            android:letterSpacing="0.05"
            android:shadowColor="#00E5A0"
            android:shadowDx="0"
            android:shadowDy="0"
            android:shadowRadius="18"/>

        <TextView
            android:id="@+id/subtitleText"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="—  Premium Panel By GUCCI  —"
            android:textColor="#00FF88"
            android:textSize="14sp"
            android:textStyle="bold"
            android:letterSpacing="0.08"
            android:layout_marginTop="-6dp"/>

        <!-- Expiry Pill -->
        <TextView
            android:id="@+id/licenseTimerText"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="12dp"
            android:layout_marginBottom="18dp"
            android:background="@drawable/bg_pill_expiry"
            android:paddingStart="22dp"
            android:paddingEnd="22dp"
            android:paddingTop="7dp"
            android:paddingBottom="7dp"
            android:text="🕒 Expires in: Loading..."
            android:textColor="#00E5A0"
            android:textSize="13sp"
            android:textStyle="bold"/>

        <!-- LICENSE CARD -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:background="@drawable/bg_license_card"
            android:padding="16dp"
            android:layout_marginBottom="18dp">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="🔑  LICENSE KEY"
                android:textColor="#00D4FF"
                android:textSize="13sp"
                android:textStyle="bold"
                android:letterSpacing="0.06"
                android:layout_marginBottom="10dp"/>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="54dp"
                android:orientation="horizontal"
                android:gravity="center_vertical"
                android:background="@drawable/bg_neon_input"
                android:paddingStart="14dp"
                android:paddingEnd="12dp">

                <EditText
                    android:id="@+id/keyInput"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="match_parent"
                    android:hint="Enter license key..."
                    android:textColor="#FFFFFF"
                    android:textColorHint="#5A6B7C"
                    android:background="#00000000"
                    android:textSize="15sp"
                    android:singleLine="true"/>

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="🔍"
                    android:textSize="18sp"/>
            </LinearLayout>

            <!-- Two side buttons -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="horizontal"
                android:layout_marginTop="14dp">

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/coreTerminalBtn"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="52dp"
                    android:text=">_  CORE TERMINAL"
                    android:textColor="#00E5A0"
                    android:textSize="12sp"
                    android:textStyle="bold"
                    app:backgroundTint="#06140F"
                    app:strokeColor="#00E5A0"
                    app:strokeWidth="1.4dp"
                    app:cornerRadius="12dp"
                    android:layout_marginEnd="7dp"/>

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/saveKeyBtn"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="52dp"
                    android:text="💾  SAVE CONFIG"
                    android:textColor="#00C8FF"
                    android:textSize="12sp"
                    android:textStyle="bold"
                    app:backgroundTint="#06111A"
                    app:strokeColor="#00C8FF"
                    app:strokeWidth="1.4dp"
                    app:cornerRadius="12dp"/>
            </LinearLayout>
        </LinearLayout>

        <!-- LOAD INX -->
        <com.google.android.material.button.MaterialButton
            android:id="@+id/loadFilesBtn"
            android:layout_width="match_parent"
            android:layout_height="58dp"
            android:layout_marginBottom="14dp"
            android:text="🚀  LOAD INX  »"
            android:textColor="#00E5A0"
            android:textSize="16sp"
            android:textStyle="bold"
            app:backgroundTint="#06140E"
            app:strokeColor="#00E5A0"
            app:strokeWidth="1.6dp"
            app:cornerRadius="14dp"/>

        <!-- LAUNCH FLOATER -->
        <com.google.android.material.button.MaterialButton
            android:id="@+id/launchFloaterBtn"
            android:layout_width="match_parent"
            android:layout_height="58dp"
            android:layout_marginBottom="14dp"
            android:text="🛸  LAUNCH FLOATER  »"
            android:textColor="#00FF88"
            android:textSize="15sp"
            android:textStyle="bold"
            app:backgroundTint="#06140E"
            app:strokeColor="#00E5A0"
            app:strokeWidth="1.4dp"
            app:cornerRadius="14dp"/>

        <!-- LAUNCH GUCCI MODS (GOLD) -->
        <com.google.android.material.button.MaterialButton
            android:id="@+id/launchGucciModsBtn"
            android:layout_width="match_parent"
            android:layout_height="58dp"
            android:layout_marginBottom="14dp"
            android:text="👑  LAUNCH GUCCI MODS  »"
            android:textColor="#FFB800"
            android:textSize="15sp"
            android:textStyle="bold"
            app:backgroundTint="#141006"
            app:strokeColor="#FFB800"
            app:strokeWidth="1.6dp"
            app:cornerRadius="14dp"/>

        <!-- KERNEL DRIVER LOADER (CYAN) -->
        <com.google.android.material.button.MaterialButton
            android:id="@+id/loadDriverBtn"
            android:layout_width="match_parent"
            android:layout_height="58dp"
            android:layout_marginBottom="14dp"
            android:text="⚡  KERNEL DRIVER LOADER  »"
            android:textColor="#00C8FF"
            android:textSize="15sp"
            android:textStyle="bold"
            app:backgroundTint="#06121A"
            app:strokeColor="#00C8FF"
            app:strokeWidth="1.6dp"
            app:cornerRadius="14dp"/>

        <!-- CLEAR REPORTS (PURPLE) -->
        <com.google.android.material.button.MaterialButton
            android:id="@+id/clearReportBtn"
            android:layout_width="match_parent"
            android:layout_height="58dp"
            android:layout_marginBottom="20dp"
            android:text="📊  CLEAR REPORTS  »"
            android:textColor="#A855F7"
            android:textSize="15sp"
            android:textStyle="bold"
            app:backgroundTint="#0C0714"
            app:strokeColor="#A855F7"
            app:strokeWidth="1.6dp"
            app:cornerRadius="14dp"/>

        <!-- Contact Admin Pill -->
        <TextView
            android:id="@+id/contactAdminText"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:background="@drawable/bg_pill_contact"
            android:paddingStart="26dp"
            android:paddingEnd="26dp"
            android:paddingTop="11dp"
            android:paddingBottom="11dp"
            android:text="🎧  Contact Admin for Help"
            android:textColor="#D5E3F0"
            android:textSize="13sp"
            android:textStyle="bold"
            android:layout_marginBottom="26dp"/>

        <!-- BOTTOM 3 ICONS (VISIBLE & FIXED) -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center"
            android:layout_marginBottom="20dp">

            <ImageButton
                android:id="@+id/hideAppsIcon"
                android:layout_width="60dp"
                android:layout_height="60dp"
                android:padding="14dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_hide"
                app:tint="#00E5A0"
                android:layout_marginEnd="18dp"/>

            <ImageButton
                android:id="@+id/terminalIcon"
                android:layout_width="60dp"
                android:layout_height="60dp"
                android:padding="14dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_terminal"
                app:tint="#00C8FF"
                android:layout_marginEnd="18dp"/>

            <ImageButton
                android:id="@+id/voiceIcon"
                android:layout_width="60dp"
                android:layout_height="60dp"
                android:padding="14dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_voice"
                app:tint="#C84DFF"/>
        </LinearLayout>
    </LinearLayout>
</ScrollView>
EOF
cat > app/src/main/res/layout/activity_driver_loader.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:background="@color/bg_main" android:padding="16dp">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="DRIVER LOADER" android:textColor="@color/text_primary" android:textSize="24sp" android:textStyle="bold" android:layout_marginBottom="16dp"/>
<com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp" android:layout_marginBottom="16dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="16dp">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="SELECT DRIVER TYPE (BEST: PARADISE)" android:textColor="@color/accent_green" android:textStyle="bold" android:textSize="12sp" android:layout_marginBottom="8dp"/>
<Spinner android:id="@+id/spinnerDriver" android:layout_width="match_parent" android:layout_height="40dp" android:backgroundTint="@color/accent_green"/>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
<com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp" android:layout_marginBottom="16dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="16dp">
<TextView android:id="@+id/tvKernel" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="Kernel: Detecting..." android:textColor="@color/accent_green" android:textStyle="bold" android:textSize="16sp"/>
<TextView android:id="@+id/tvArch" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="Arch: Detecting..." android:textColor="@color/text_secondary" android:textSize="14sp" android:layout_marginTop="4dp"/>
<TextView android:id="@+id/tvHwid" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="HWID: Loading..." android:textColor="@color/accent_green" android:textSize="14sp" android:layout_marginTop="4dp"/>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
<com.google.android.material.button.MaterialButton android:id="@+id/btnLoadDriver" android:layout_width="match_parent" android:layout_height="56dp" android:text="⚡ LOAD SELECTED DRIVER" android:textColor="#000000" app:backgroundTint="@color/accent_green" app:cornerRadius="16dp" android:textStyle="bold" android:layout_marginBottom="16dp"/>
<com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp">
<ScrollView android:layout_width="match_parent" android:layout_height="match_parent" android:padding="12dp" android:background="@drawable/bg_box_dark">
<TextView android:id="@+id/tvLogs" android:layout_width="match_parent" android:layout_height="wrap_content" android:textColor="#00FF00" android:fontFamily="monospace" android:textSize="12sp" android:text="System ready. Waiting to load driver...\n\n"/>
</ScrollView>
</com.google.android.material.card.MaterialCardView>
</LinearLayout>
EOF

cat > app/src/main/res/layout/dialog_select_driver.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:background="@color/card_bg" android:padding="20dp">
<TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Select Driver Variant" android:textColor="@color/accent_green" android:textSize="20sp" android:textStyle="bold" android:layout_marginBottom="8dp" />
<TextView android:id="@+id/tvDialogMessage" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Multiple drivers found. Please choose one:" android:textColor="@color/text_primary" android:textSize="14sp" android:layout_marginBottom="16dp" />
<ScrollView android:layout_width="match_parent" android:layout_height="wrap_content" android:maxHeight="300dp">
<LinearLayout android:id="@+id/driverListContainer" android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" />
</ScrollView>
<com.google.android.material.button.MaterialButton android:id="@+id/btnCancelDialog" style="@style/Widget.MaterialComponents.Button.OutlinedButton" android:layout_width="match_parent" android:layout_height="50dp" android:layout_marginTop="16dp" android:text="CANCEL" app:strokeColor="@color/accent_red" android:textColor="@color/accent_red" />
</LinearLayout>
EOF

cat > app/src/main/res/layout/activity_terminal.xml << 'EOF'
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:background="@color/bg_main" android:padding="16dp">
<com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp" android:layout_marginBottom="16dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="16dp">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="Execution Mode" android:textColor="@color/accent_green" android:textStyle="bold" android:layout_marginBottom="8dp"/>
<RadioGroup android:id="@+id/modeGroup" android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginBottom="16dp">
<RadioButton android:id="@+id/radioRoot" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="Root Mode" android:textColor="@color/text_primary" android:checked="true"/>
<RadioButton android:id="@+id/radioShizuku" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="ADB (Shizuku)" android:textColor="@color/text_primary" android:layout_marginStart="16dp"/>
</RadioGroup>
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="App Control" android:textColor="@color/accent_green" android:textStyle="bold" android:layout_marginBottom="8dp"/>
<EditText android:id="@+id/pkgInput" android:layout_width="match_parent" android:layout_height="48dp" android:hint="Enter Package Name..." android:background="@drawable/bg_box_dark" android:padding="12dp" android:textColor="@color/text_primary" android:textColorHint="@color/text_secondary" android:layout_marginBottom="12dp"/>
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginBottom="8dp">
<com.google.android.material.button.MaterialButton android:id="@+id/btnHide" android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp" android:text="HIDE" app:backgroundTint="@color/accent_red" android:textColor="#FFFFFF" android:textStyle="bold" android:layout_marginEnd="8dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnUnhide" android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp" android:text="UNHIDE" app:backgroundTint="@color/accent_green" android:textColor="#000000" android:textStyle="bold"/>
</LinearLayout>
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginBottom="8dp">
<com.google.android.material.button.MaterialButton android:id="@+id/btnFreeze" android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp" android:text="FREEZE" app:backgroundTint="#F39C12" android:textColor="#FFFFFF" android:textStyle="bold" android:layout_marginEnd="8dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnDeepFreeze" android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp" android:text="DEEP FREEZE" app:backgroundTint="#8E44AD" android:textColor="#FFFFFF" android:textStyle="bold"/>
</LinearLayout>
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal">
<com.google.android.material.button.MaterialButton android:id="@+id/btnUnfreeze" android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp" android:text="UNFREEZE" app:backgroundTint="#2ECC71" android:textColor="#FFFFFF" android:textStyle="bold" android:layout_marginEnd="8dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnDelete" android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp" android:text="DELETE" app:backgroundTint="#E74C3C" android:textColor="#FFFFFF" android:textStyle="bold"/>
</LinearLayout>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
<com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp" android:layout_marginBottom="16dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:padding="16dp">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="Raw Terminal" android:textColor="@color/accent_green" android:textStyle="bold" android:layout_marginBottom="8dp"/>
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginBottom="8dp">
<EditText android:id="@+id/terminalInput" android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp" android:hint="Enter command..." android:background="@drawable/bg_box_dark" android:padding="12dp" android:textColor="@color/text_primary" android:textColorHint="@color/text_secondary" android:layout_marginEnd="8dp" android:inputType="textNoSuggestions"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnRunCmd" android:layout_width="wrap_content" android:layout_height="48dp" android:text="RUN" app:backgroundTint="@color/accent_green" android:textColor="#000000" android:textStyle="bold"/>
</LinearLayout>
<ScrollView android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:background="@drawable/bg_box_dark" android:padding="12dp">
<TextView android:id="@+id/terminalOutput" android:layout_width="match_parent" android:layout_height="wrap_content" android:textColor="#00FF00" android:fontFamily="monospace" android:textSize="12sp" android:text="Terminal Ready...\n"/>
</ScrollView>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
</LinearLayout>
EOF

cat > app/src/main/res/layout/activity_hide_apps.xml << 'EOF'
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:background="@color/bg_main" android:padding="16dp">
<com.google.android.material.tabs.TabLayout android:id="@+id/tabLayout" android:layout_width="match_parent" android:layout_height="wrap_content" app:tabIndicatorColor="@color/accent_green" app:tabTextColor="@color/text_secondary" app:tabSelectedTextColor="@color/text_primary" app:tabIndicatorFullWidth="true" android:layout_marginBottom="16dp">
<com.google.android.material.tabs.TabItem android:text="Manage Apps" /><com.google.android.material.tabs.TabItem android:text="Hidden &amp; Emergency" />
</com.google.android.material.tabs.TabLayout>
<FrameLayout android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1">
<LinearLayout android:id="@+id/pageAllApps" android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:visibility="visible">
<com.google.android.material.textfield.TextInputLayout style="@style/Widget.MaterialComponents.TextInputLayout.OutlinedBox" android:layout_width="match_parent" android:layout_height="wrap_content" app:boxStrokeColor="@color/accent_green" app:hintTextColor="@color/accent_green" android:layout_marginBottom="12dp">
<com.google.android.material.textfield.TextInputEditText android:id="@+id/searchInput" android:layout_width="match_parent" android:layout_height="wrap_content" android:hint="Search all apps..." android:textColor="@color/text_primary" android:textColorHint="@color/text_secondary" android:inputType="text"/>
</com.google.android.material.textfield.TextInputLayout>
<ListView android:id="@+id/appsList" android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:divider="@null" android:dividerHeight="0dp"/>
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginTop="12dp" android:gravity="center_vertical" android:background="@drawable/bg_box_dark" android:padding="12dp">
<TextView android:layout_width="0dp" android:layout_weight="1" android:layout_height="wrap_content" android:text="Show System Apps" android:textColor="@color/accent_green" android:textSize="14sp" android:textStyle="bold"/>
<com.google.android.material.materialswitch.MaterialSwitch android:id="@+id/showSystemSwitch" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
</LinearLayout>
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginTop="8dp" android:gravity="center_vertical" android:background="@drawable/bg_box_dark" android:padding="12dp">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="Auto-Unhide Timer: " android:textColor="@color/accent_green" android:textSize="14sp" android:textStyle="bold"/>
<Spinner android:id="@+id/timerSpinner" android:layout_width="match_parent" android:layout_height="40dp" android:backgroundTint="@color/accent_green"/>
</LinearLayout>
</LinearLayout>
<LinearLayout android:id="@+id/pageHiddenApps" android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:visibility="gone">
<com.google.android.material.button.MaterialButton android:id="@+id/emergencyBtn" style="@style/Widget.MaterialComponents.Button.OutlinedButton" android:layout_width="match_parent" android:layout_height="56dp" android:text="🚨 EMERGENCY UNHIDE ALL" app:strokeColor="@color/accent_red" android:textColor="@color/accent_red" android:textSize="14sp" app:cornerRadius="16dp" android:layout_marginBottom="16dp" android:textStyle="bold"/>
<ListView android:id="@+id/hiddenAppsList" android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:divider="@null" android:dividerHeight="0dp"/>
</LinearLayout>
</FrameLayout>
<com.google.android.material.button.MaterialButton android:id="@+id/applyBtn" android:layout_width="match_parent" android:layout_height="60dp" android:layout_marginTop="16dp" android:text="APPLY FOR TILE" android:textColor="#000000" app:backgroundTint="@color/accent_green" app:cornerRadius="16dp" android:textStyle="bold"/>
</LinearLayout>
EOF

cat > app/src/main/res/layout/activity_clear_report.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="match_parent" android:orientation="vertical" android:background="@color/bg_main" android:padding="24dp" android:gravity="center_vertical">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="REPORT MANAGER" android:textColor="@color/text_primary" android:textSize="28sp" android:textStyle="bold" android:layout_gravity="center_horizontal" android:layout_marginBottom="8dp"/>
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="Clean up game files and reports" android:textColor="@color/text_secondary" android:textSize="14sp" android:layout_gravity="center_horizontal" android:layout_marginBottom="32dp"/>
<com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp" android:layout_marginBottom="24dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="20dp">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="CLEAR REPORT" android:textColor="#2ECC71" android:textSize="20sp" android:textStyle="bold"/>
<TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:text="✅ Safe: Only deletes cache and logs.\nIt is safe and no data wipe of your game settings or accounts." android:textColor="@color/text_secondary" android:textSize="13sp" android:layout_marginTop="4dp" android:layout_marginBottom="16dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnSafeClear" android:layout_width="match_parent" android:layout_height="56dp" android:text="CLEAR REPORT SAFELY" android:textColor="#000000" app:backgroundTint="#2ECC71" app:cornerRadius="12dp" android:textStyle="bold"/>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
<com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="@color/card_bg" app:cardCornerRadius="16dp">
<LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="20dp">
<TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="CLEAR REPORT DEEPLY" android:textColor="#FF4D4D" android:textSize="20sp" android:textStyle="bold"/>
<TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:text="⚠️ RISKY: Deletes the entire files folder.\nWarning: It may delete your settings or game data permanently." android:textColor="#FF4D4D" android:textSize="13sp" android:layout_marginTop="4dp" android:layout_marginBottom="16dp"/>
<com.google.android.material.button.MaterialButton android:id="@+id/btnDeepClear" android:layout_width="match_parent" android:layout_height="64dp" android:text="⚠️ CLEAR REPORT DEEPLY" android:textColor="#FFFFFF" app:backgroundTint="#FF4D4D" app:cornerRadius="12dp" android:textStyle="bold" android:textSize="16sp"/>
</LinearLayout>
</com.google.android.material.card.MaterialCardView>
</LinearLayout>
EOF

cat > app/src/main/res/layout/overlay_floater.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="wrap_content"
    android:layout_height="wrap_content"
    android:padding="4dp">

    <LinearLayout
        android:layout_width="280dp"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:background="@drawable/bg_floater_panel"
        android:padding="12dp">

        <!-- HEADER -->
        <LinearLayout
            android:id="@+id/dragHandleTop"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="10dp">

            <ImageView
                android:layout_width="26dp"
                android:layout_height="26dp"
                android:src="@drawable/ic_floater_crown"
                android:layout_marginEnd="6dp"/>

            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="GUCCI FLOATER"
                android:textColor="#FFFFFF"
                android:textSize="15sp"
                android:textStyle="bold"
                android:fontFamily="sans-serif-black"
                android:letterSpacing="0.05"/>

            <ImageButton
                android:id="@+id/btnMinimize"
                android:layout_width="26dp"
                android:layout_height="26dp"
                android:padding="5dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_minimize"
                app:tint="#FFFFFF"
                android:layout_marginEnd="6dp"/>

            <ImageButton
                android:id="@+id/btnClose"
                android:layout_width="26dp"
                android:layout_height="26dp"
                android:padding="5dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_close"
                app:tint="#FFFFFF"/>
        </LinearLayout>

        <!-- STATUS ROW -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="8dp">

            <View
                android:layout_width="8dp"
                android:layout_height="8dp"
                android:background="@drawable/bg_circle_purple"
                android:backgroundTint="#C84DFF"
                android:layout_marginEnd="6dp"/>

            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="STATUS"
                android:textColor="#C9B8E0"
                android:textSize="10sp"
                android:textStyle="bold"
                android:letterSpacing="0.08"/>

            <LinearLayout
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:orientation="horizontal"
                android:gravity="center_vertical"
                android:background="@drawable/bg_status_ready"
                android:paddingStart="10dp"
                android:paddingEnd="8dp"
                android:paddingTop="2dp"
                android:paddingBottom="2dp">
                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="READY"
                    android:textColor="#00E5A0"
                    android:textSize="9sp"
                    android:textStyle="bold"
                    android:letterSpacing="0.08"
                    android:layout_marginEnd="5dp"/>
                <View
                    android:layout_width="7dp"
                    android:layout_height="7dp"
                    android:background="@drawable/bg_circle_purple"
                    android:backgroundTint="#00E5A0"/>
            </LinearLayout>
        </LinearLayout>

        <View
            android:layout_width="match_parent"
            android:layout_height="1dp"
            android:background="#2A1442"
            android:layout_marginBottom="8dp"/>

        <!-- SCROLLABLE ROWS -->
        <ScrollView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:maxHeight="240dp"
            android:scrollbars="none">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical">

                <!-- 1: GUCCI DETECTOR -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="42dp"
                    android:orientation="horizontal"
                    android:gravity="center_vertical"
                    android:layout_marginBottom="6dp"
                    android:background="@drawable/bg_floater_row"
                    android:paddingStart="10dp"
                    android:paddingEnd="6dp">
                    <ImageView android:layout_width="20dp" android:layout_height="20dp"
                        android:src="@drawable/ic_floater_detector" android:layout_marginEnd="8dp"/>
                    <TextView android:layout_width="0dp" android:layout_weight="1"
                        android:layout_height="wrap_content" android:text="GUCCI DETECTOR"
                        android:textColor="#FFFFFF" android:textSize="11sp" android:textStyle="bold"
                        android:letterSpacing="0.04"/>
                    <com.google.android.material.materialswitch.MaterialSwitch
                        android:id="@+id/switchFloater1"
                        android:layout_width="wrap_content" android:layout_height="wrap_content"
                        android:scaleX="0.75" android:scaleY="0.75"
                        app:thumbTint="#E6E6E6" app:trackTint="#382552"/>
                </LinearLayout>

                <!-- 2: GUCCI HS -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="42dp"
                    android:orientation="horizontal"
                    android:gravity="center_vertical"
                    android:layout_marginBottom="6dp"
                    android:background="@drawable/bg_floater_row"
                    android:paddingStart="10dp"
                    android:paddingEnd="6dp">
                    <ImageView android:layout_width="20dp" android:layout_height="20dp"
                        android:src="@drawable/ic_floater_hs" android:layout_marginEnd="8dp"/>
                    <TextView android:layout_width="0dp" android:layout_weight="1"
                        android:layout_height="wrap_content" android:text="GUCCI HS"
                        android:textColor="#FFFFFF" android:textSize="11sp" android:textStyle="bold"
                        android:letterSpacing="0.04"/>
                    <com.google.android.material.materialswitch.MaterialSwitch
                        android:id="@+id/switchFloater2"
                        android:layout_width="wrap_content" android:layout_height="wrap_content"
                        android:scaleX="0.75" android:scaleY="0.75"
                        app:thumbTint="#E6E6E6" app:trackTint="#382552"/>
                </LinearLayout>

                <!-- 3: DRAG HS (uses switchFloater4 id as before) -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="42dp"
                    android:orientation="horizontal"
                    android:gravity="center_vertical"
                    android:layout_marginBottom="6dp"
                    android:background="@drawable/bg_floater_row"
                    android:paddingStart="10dp"
                    android:paddingEnd="6dp">
                    <ImageView android:layout_width="20dp" android:layout_height="20dp"
                        android:src="@drawable/ic_floater_drag" android:layout_marginEnd="8dp"/>
                    <TextView android:layout_width="0dp" android:layout_weight="1"
                        android:layout_height="wrap_content" android:text="DRAG HS"
                        android:textColor="#FFFFFF" android:textSize="11sp" android:textStyle="bold"
                        android:letterSpacing="0.04"/>
                    <com.google.android.material.materialswitch.MaterialSwitch
                        android:id="@+id/switchFloater4"
                        android:layout_width="wrap_content" android:layout_height="wrap_content"
                        android:scaleX="0.75" android:scaleY="0.75"
                        app:thumbTint="#E6E6E6" app:trackTint="#382552"/>
                </LinearLayout>

                <!-- 4: BODY HS -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="42dp"
                    android:orientation="horizontal"
                    android:gravity="center_vertical"
                    android:layout_marginBottom="6dp"
                    android:background="@drawable/bg_floater_row"
                    android:paddingStart="10dp"
                    android:paddingEnd="6dp">
                    <ImageView android:layout_width="20dp" android:layout_height="20dp"
                        android:src="@drawable/ic_floater_body" android:layout_marginEnd="8dp"/>
                    <TextView android:layout_width="0dp" android:layout_weight="1"
                        android:layout_height="wrap_content" android:text="BODY HS"
                        android:textColor="#FFFFFF" android:textSize="11sp" android:textStyle="bold"
                        android:letterSpacing="0.04"/>
                    <com.google.android.material.materialswitch.MaterialSwitch
                        android:id="@+id/switchFloater5"
                        android:layout_width="wrap_content" android:layout_height="wrap_content"
                        android:scaleX="0.75" android:scaleY="0.75"
                        app:thumbTint="#E6E6E6" app:trackTint="#382552"/>
                </LinearLayout>

                <!-- 5: MAGIC -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="42dp"
                    android:orientation="horizontal"
                    android:gravity="center_vertical"
                    android:layout_marginBottom="6dp"
                    android:background="@drawable/bg_floater_row"
                    android:paddingStart="10dp"
                    android:paddingEnd="6dp">
                    <ImageView android:layout_width="20dp" android:layout_height="20dp"
                        android:src="@drawable/ic_floater_magic" android:layout_marginEnd="8dp"/>
                    <TextView android:layout_width="0dp" android:layout_weight="1"
                        android:layout_height="wrap_content" android:text="MAGIC"
                        android:textColor="#FFFFFF" android:textSize="11sp" android:textStyle="bold"
                        android:letterSpacing="0.04"/>
                    <com.google.android.material.materialswitch.MaterialSwitch
                        android:id="@+id/switchFloater6"
                        android:layout_width="wrap_content" android:layout_height="wrap_content"
                        android:scaleX="0.75" android:scaleY="0.75"
                        app:thumbTint="#E6E6E6" app:trackTint="#382552"/>
                </LinearLayout>

                <!-- 6: LOCATION -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="42dp"
                    android:orientation="horizontal"
                    android:gravity="center_vertical"
                    android:layout_marginBottom="4dp"
                    android:background="@drawable/bg_floater_row"
                    android:paddingStart="10dp"
                    android:paddingEnd="6dp">
                    <ImageView android:layout_width="20dp" android:layout_height="20dp"
                        android:src="@drawable/ic_floater_location" android:layout_marginEnd="8dp"/>
                    <TextView android:layout_width="0dp" android:layout_weight="1"
                        android:layout_height="wrap_content" android:text="LOCATION"
                        android:textColor="#FFFFFF" android:textSize="11sp" android:textStyle="bold"
                        android:letterSpacing="0.04"/>
                    <com.google.android.material.materialswitch.MaterialSwitch
                        android:id="@+id/switchFloater7"
                        android:layout_width="wrap_content" android:layout_height="wrap_content"
                        android:scaleX="0.75" android:scaleY="0.75"
                        app:thumbTint="#E6E6E6" app:trackTint="#382552"/>
                </LinearLayout>
            </LinearLayout>
        </ScrollView>

        <!-- FOOTER -->
        <View
            android:layout_width="match_parent"
            android:layout_height="1dp"
            android:background="#2A1442"
            android:layout_marginTop="4dp"
            android:layout_marginBottom="6dp"/>

        <LinearLayout
            android:id="@+id/dragHandleBottom"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical">
            <View android:layout_width="0dp" android:layout_weight="1" android:layout_height="1dp" android:background="#5A268F"/>
            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:src="@drawable/ic_floater_footer"
                android:layout_marginStart="8dp"
                android:layout_marginEnd="8dp"/>
            <View android:layout_width="0dp" android:layout_weight="1" android:layout_height="1dp" android:background="#5A268F"/>
        </LinearLayout>
    </LinearLayout>
</FrameLayout>
EOF
cat > app/src/main/res/layout/overlay_bubble.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="80dp"
    android:layout_height="80dp"
    android:background="@android:color/transparent">
    
    <ImageView
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:src="@drawable/ic_gucci_gang"
        android:scaleType="fitCenter"
        android:padding="6dp"/>
        
</FrameLayout>
EOF
cat > app/src/main/res/layout/activity_gucci_voice.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/bg_cyber_screen"
    android:fillViewport="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="14dp">

        <!-- HEADER -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="14dp">

            <ImageView
                android:layout_width="56dp"
                android:layout_height="56dp"
                android:src="@drawable/ic_voice"
                app:tint="#00E5A0"
                android:background="@drawable/bg_neon_input"
                android:padding="10dp"/>

            <LinearLayout
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:layout_marginStart="12dp">
                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="👑 GUCCI VOICES"
                    android:textColor="#00FF88"
                    android:textSize="22sp"
                    android:textStyle="bold"
                    android:fontFamily="sans-serif-black"/>
                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="— Gaming Voice Soundboard —"
                    android:textColor="#8B949E"
                    android:textSize="11sp"/>
            </LinearLayout>
        </LinearLayout>

        <!-- Turn overlay on -->
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnTurnOverlayOn"
            android:layout_width="match_parent"
            android:layout_height="56dp"
            android:text="🎮  Turn overlay on"
            android:textColor="#FFFFFF"
            android:textSize="15sp"
            android:textStyle="bold"
            app:backgroundTint="#081812"
            app:strokeColor="#00E5A0"
            app:strokeWidth="1.5dp"
            app:cornerRadius="14dp"
            android:layout_marginBottom="10dp"/>

        <!-- Max Vol + Stop All -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:layout_marginBottom="12dp">

            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnMaxVolume"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="50dp"
                android:text="🚀 Max volume (200%)"
                android:textColor="#FFFFFF"
                android:textSize="12sp"
                app:backgroundTint="#1A1038"
                app:strokeColor="#8B5CF6"
                app:strokeWidth="1.2dp"
                app:cornerRadius="12dp"
                android:layout_marginEnd="8dp"/>

            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnStopAll"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="50dp"
                android:text="⏹️ Stop all"
                android:textColor="#FFFFFF"
                android:textSize="12sp"
                app:backgroundTint="#20080A"
                app:strokeColor="#EF4444"
                app:strokeWidth="1.2dp"
                app:cornerRadius="12dp"/>
        </LinearLayout>

        <!-- Volume Boost Card -->
        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            app:cardBackgroundColor="#081018"
            app:cardCornerRadius="14dp"
            app:strokeColor="#00E5A0"
            app:strokeWidth="1dp"
            android:layout_marginBottom="12dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="12dp">
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal"
                    android:gravity="center_vertical">
                    <TextView
                        android:layout_width="0dp"
                        android:layout_weight="1"
                        android:layout_height="wrap_content"
                        android:text="🔊 Volume Boost"
                        android:textColor="#FFFFFF"
                        android:textSize="13sp"
                        android:textStyle="bold"/>
                    <TextView
                        android:id="@+id/tvMainVolume"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="100%"
                        android:textColor="#00FF88"
                        android:textSize="14sp"
                        android:textStyle="bold"/>
                </LinearLayout>
                <SeekBar
                    android:id="@+id/sbMainVolume"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:max="200"
                    android:progress="100"
                    android:progressTint="#00E5A0"
                    android:thumbTint="#00E5A0"
                    android:layout_marginTop="4dp"/>
                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:text="0% • 100% (Normal) • 200% (Max Boost)"
                    android:textColor="#8B949E"
                    android:textSize="10sp"
                    android:gravity="center"/>
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>

        <!-- Text -> Voice Card -->
        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            app:cardBackgroundColor="#081018"
            app:cardCornerRadius="14dp"
            app:strokeColor="#00D4FF"
            app:strokeWidth="1dp"
            android:layout_marginBottom="14dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="12dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="💬 Text → Voice"
                    android:textColor="#FFFFFF"
                    android:textStyle="bold"
                    android:layout_marginBottom="8dp"/>

                <Spinner
                    android:id="@+id/spinnerVoiceSelect"
                    android:layout_width="match_parent"
                    android:layout_height="40dp"
                    android:background="@drawable/bg_neon_input"
                    android:layout_marginBottom="8dp"/>

                <EditText
                    android:id="@+id/etVoiceText"
                    android:layout_width="match_parent"
                    android:layout_height="70dp"
                    android:gravity="top|start"
                    android:hint="Type here..."
                    android:textColor="#FFFFFF"
                    android:textColorHint="#6E7681"
                    android:background="@drawable/bg_neon_input"
                    android:padding="10dp"
                    android:layout_marginBottom="10dp"/>

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal">
                    <com.google.android.material.button.MaterialButton
                        android:id="@+id/btnPlayText"
                        android:layout_width="0dp"
                        android:layout_weight="1"
                        android:layout_height="44dp"
                        android:text="▶️ Play"
                        android:textColor="#000000"
                        app:backgroundTint="#00E5A0"
                        app:cornerRadius="10dp"
                        android:textStyle="bold"
                        android:layout_marginEnd="6dp"/>
                    <com.google.android.material.button.MaterialButton
                        android:id="@+id/btnSaveText"
                        android:layout_width="0dp"
                        android:layout_weight="1"
                        android:layout_height="44dp"
                        android:text="💾 Save to Cards"
                        android:textColor="#FFFFFF"
                        app:backgroundTint="#6D28D9"
                        app:cornerRadius="10dp"
                        android:textStyle="bold"/>
                </LinearLayout>
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>

        <!-- My voices count -->
        <TextView
            android:id="@+id/tvVoiceCount"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="🎧 My voices (0)"
            android:textColor="#FFFFFF"
            android:textSize="16sp"
            android:textStyle="bold"
            android:layout_marginBottom="8dp"/>

        <!-- Add / Video / Record -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:layout_marginBottom="8dp">
            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnAddVoice"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="42dp"
                android:text="+ Add"
                android:textColor="#FFFFFF"
                app:backgroundTint="#1A1038"
                app:strokeColor="#8B5CF6"
                app:strokeWidth="1dp"
                app:cornerRadius="10dp"
                android:textSize="12sp"
                android:layout_marginEnd="6dp"/>
            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnExtractVideo"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="42dp"
                android:text="🎬 Video"
                android:textColor="#FFFFFF"
                app:backgroundTint="#0A1A2E"
                app:strokeColor="#3B82F6"
                app:strokeWidth="1dp"
                app:cornerRadius="10dp"
                android:textSize="12sp"
                android:layout_marginEnd="6dp"/>
            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnRecordVoice"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="42dp"
                android:text="🎤 Record"
                android:textColor="#FFFFFF"
                app:backgroundTint="#2A0A0E"
                app:strokeColor="#EF4444"
                app:strokeWidth="1dp"
                app:cornerRadius="10dp"
                android:textSize="12sp"/>
        </LinearLayout>

        <!-- Export / Import -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:layout_marginBottom="12dp">
            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnExportPack"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="42dp"
                android:text="⬆️ Export Pack"
                android:textColor="#FFB800"
                app:backgroundTint="#141006"
                app:strokeColor="#F59E0B"
                app:strokeWidth="1dp"
                app:cornerRadius="10dp"
                android:textSize="12sp"
                android:layout_marginEnd="6dp"/>
            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnImportPack"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="42dp"
                android:text="⬇️ Import Pack"
                android:textColor="#00FF88"
                app:backgroundTint="#06140E"
                app:strokeColor="#10B981"
                app:strokeWidth="1dp"
                app:cornerRadius="10dp"
                android:textSize="12sp"/>
        </LinearLayout>

        <com.example.shtile.NonScrollGridView
            android:id="@+id/gridVoices"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:numColumns="2"
            android:verticalSpacing="12dp"
            android:horizontalSpacing="12dp"/>
    </LinearLayout>
</ScrollView>
EOF
cat > app/src/main/res/layout/item_voice_card.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<com.google.android.material.card.MaterialCardView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/cardMain"
    android:layout_width="match_parent"
    android:layout_height="130dp"
    app:cardBackgroundColor="#0A1219"
    app:cardCornerRadius="14dp"
    app:strokeColor="#1F4E79"
    app:strokeWidth="1.5dp">

    <RelativeLayout
        android:layout_width="match_parent"
        android:layout_height="match_parent">

        <ImageView
            android:id="@+id/ivCardPhoto"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:scaleType="centerCrop"
            android:visibility="gone"/>

        <TextView
            android:id="@+id/tvLetter"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="A"
            android:textColor="#4FC3F7"
            android:textSize="40sp"
            android:textStyle="bold"
            android:layout_centerInParent="true"/>

        <TextView
            android:id="@+id/tvStar"
            android:layout_width="28dp"
            android:layout_height="28dp"
            android:text="☆"
            android:textColor="#FFD700"
            android:textSize="22sp"
            android:gravity="center"
            android:layout_alignParentTop="true"
            android:layout_alignParentStart="true"
            android:padding="3dp"/>

        <LinearLayout
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_alignParentTop="true"
            android:layout_alignParentEnd="true"
            android:orientation="horizontal"
            android:padding="5dp">
            <ImageView
                android:id="@+id/btnAddPhoto"
                android:layout_width="26dp"
                android:layout_height="26dp"
                android:src="@drawable/ic_floater_detector"
                app:tint="#00E5FF"
                android:layout_marginEnd="8dp"/>
            <ImageView
                android:id="@+id/btnDelete"
                android:layout_width="26dp"
                android:layout_height="26dp"
                android:src="@drawable/ic_close"
                app:tint="#FFFFFF"/>
        </LinearLayout>

        <TextView
            android:id="@+id/tvPlayTime"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="0:00 / 0:00"
            android:textColor="#00E5A0"
            android:textSize="10sp"
            android:textStyle="bold"
            android:layout_above="@+id/pbCardProgress"
            android:layout_alignParentStart="true"
            android:layout_marginStart="8dp"
            android:layout_marginBottom="4dp"
            android:visibility="gone"/>

        <ProgressBar
            android:id="@+id/pbCardProgress"
            style="?android:attr/progressBarStyleHorizontal"
            android:layout_width="match_parent"
            android:layout_height="4dp"
            android:progressTint="#00E5A0"
            android:progressBackgroundTint="#44FFFFFF"
            android:layout_alignParentBottom="true"
            android:visibility="gone"
            android:layout_marginBottom="2dp"/>

        <TextView
            android:id="@+id/tvName"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="Name"
            android:textColor="#FFFFFF"
            android:textSize="12sp"
            android:textStyle="bold"
            android:maxLines="1"
            android:ellipsize="end"
            android:layout_alignParentBottom="true"
            android:layout_toStartOf="@+id/btnPlay"
            android:layout_toEndOf="@+id/tvStar"
            android:layout_marginStart="6dp"
            android:layout_marginBottom="10dp"
            android:shadowColor="#000000"
            android:shadowDx="1"
            android:shadowDy="1"
            android:shadowRadius="3"/>

        <ImageView
            android:id="@+id/btnPlay"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:src="@android:drawable/ic_media_play"
            app:tint="#00E5A0"
            android:layout_alignParentBottom="true"
            android:layout_alignParentEnd="true"
            android:layout_marginEnd="8dp"
            android:layout_marginBottom="6dp"/>
    </RelativeLayout>
</com.google.android.material.card.MaterialCardView>
EOF

cat > app/src/main/res/layout/item_voice_card_mini.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<com.google.android.material.card.MaterialCardView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/cardMini"
    android:layout_width="match_parent"
    android:layout_height="78dp"
    app:cardBackgroundColor="#0A1219"
    app:cardCornerRadius="10dp"
    app:strokeColor="#1F4E79"
    app:strokeWidth="1dp">

    <RelativeLayout
        android:layout_width="match_parent"
        android:layout_height="match_parent">

        <ImageView
            android:id="@+id/ivCardPhotoMini"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:scaleType="centerCrop"
            android:visibility="gone"/>

        <TextView
            android:id="@+id/tvStarMini"
            android:layout_width="22dp"
            android:layout_height="22dp"
            android:text="☆"
            android:textColor="#FFD700"
            android:textSize="16sp"
            android:gravity="center"
            android:layout_alignParentTop="true"
            android:layout_alignParentEnd="true"/>

        <TextView
            android:id="@+id/tvLetterMini"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="A"
            android:textColor="#4FC3F7"
            android:textSize="24sp"
            android:textStyle="bold"
            android:layout_centerInParent="true"/>

        <TextView
            android:id="@+id/tvNameMini"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="Name"
            android:textColor="#FFFFFF"
            android:textSize="9sp"
            android:textStyle="bold"
            android:maxLines="1"
            android:ellipsize="end"
            android:gravity="center|start"
            android:layout_alignParentBottom="true"
            android:layout_marginBottom="5dp"
            android:layout_toEndOf="@+id/btnPlayMini"
            android:layout_toStartOf="@+id/tvStarMini"
            android:paddingStart="4dp"
            android:paddingEnd="4dp"
            android:shadowColor="#000000"
            android:shadowDx="1"
            android:shadowDy="1"
            android:shadowRadius="2"/>

        <ImageView
            android:id="@+id/btnPlayMini"
            android:layout_width="24dp"
            android:layout_height="24dp"
            android:src="@android:drawable/ic_media_play"
            app:tint="#00E5A0"
            android:background="@drawable/bg_circle_purple"
            android:layout_alignParentBottom="true"
            android:layout_alignParentStart="true"
            android:layout_margin="4dp"
            android:padding="4dp"/>

        <TextView
            android:id="@+id/tvTimeMini"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="0:00 / 0:00"
            android:textColor="#00E5A0"
            android:textSize="8sp"
            android:textStyle="bold"
            android:gravity="center"
            android:visibility="gone"
            android:layout_alignParentBottom="true"
            android:layout_alignParentEnd="true"
            android:layout_marginEnd="6dp"
            android:layout_marginBottom="5dp"/>

        <ProgressBar
            android:id="@+id/pbMiniProgress"
            style="?android:attr/progressBarStyleHorizontal"
            android:layout_width="match_parent"
            android:layout_height="3dp"
            android:progressTint="#00E5A0"
            android:progressBackgroundTint="#44FFFFFF"
            android:layout_alignParentBottom="true"
            android:visibility="gone"/>
    </RelativeLayout>
</com.google.android.material.card.MaterialCardView>
EOF
cat > app/src/main/res/layout/item_voice_card_mini.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<com.google.android.material.card.MaterialCardView xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:id="@+id/cardMini" android:layout_width="match_parent" android:layout_height="80dp" app:cardBackgroundColor="#12161F" app:cardCornerRadius="10dp" app:strokeColor="#1F4E79" app:strokeWidth="1dp">
    <RelativeLayout android:layout_width="match_parent" android:layout_height="match_parent">
        
        <ImageView android:id="@+id/ivCardPhotoMini" android:layout_width="match_parent" android:layout_height="match_parent" android:scaleType="centerCrop" android:visibility="gone"/>

        <TextView android:id="@+id/tvStarMini" android:layout_width="24dp" android:layout_height="24dp" android:text="☆" android:textColor="#FFD700" android:textSize="18sp" android:gravity="center" android:layout_alignParentTop="true" android:layout_alignParentEnd="true" android:padding="2dp"/>
        
        <TextView android:id="@+id/tvLetterMini" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="A" android:textColor="#4FC3F7" android:textSize="26sp" android:textStyle="bold" android:layout_centerInParent="true"/>
        
        <TextView android:id="@+id/tvNameMini" 
            android:layout_width="match_parent" 
            android:layout_height="wrap_content" 
            android:text="Name" 
            android:textColor="#FFFFFF" 
            android:textSize="10sp" 
            android:textStyle="bold" 
            android:maxLines="1" 
            android:ellipsize="end"
            android:gravity="center|start" 
            android:layout_alignParentBottom="true" 
            android:layout_marginBottom="6dp" 
            android:layout_toEndOf="@+id/btnPlayMini" 
            android:layout_toStartOf="@+id/tvStarMini"
            android:paddingStart="4dp"
            android:paddingEnd="4dp"/>
        
        <ImageView android:id="@+id/btnPlayMini" 
            android:layout_width="24dp" 
            android:layout_height="24dp" 
            android:src="@android:drawable/ic_media_play" 
            app:tint="#00E5A0" 
            android:background="@drawable/bg_circle_grey"
            android:layout_alignParentBottom="true" 
            android:layout_alignParentStart="true" 
            android:layout_margin="4dp"
            android:padding="4dp"/>
        
        <TextView android:id="@+id/tvTimeMini" 
            android:layout_width="wrap_content" 
            android:layout_height="wrap_content" 
            android:text="0:00 / 0:00" 
            android:textColor="#00E5A0" 
            android:textSize="9sp" 
            android:textStyle="bold" 
            android:gravity="center" 
            android:visibility="gone" 
            android:layout_alignParentBottom="true" 
            android:layout_alignParentEnd="true" 
            android:layout_marginEnd="6dp" 
            android:layout_marginBottom="6dp"/>

        <ProgressBar android:id="@+id/pbMiniProgress" style="?android:attr/progressBarStyleHorizontal" android:layout_width="match_parent" android:layout_height="3dp" android:progressTint="#00E5A0" android:progressBackgroundTint="#44FFFFFF" android:layout_alignParentBottom="true" android:visibility="gone"/>
    </RelativeLayout>
</com.google.android.material.card.MaterialCardView>
EOF
cat > app/src/main/res/layout/activity_core_terminal.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:background="@color/bg_main"
    android:padding="8dp">

    <!-- HEADER -->
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content"
        android:orientation="horizontal" android:gravity="center_vertical"
        android:layout_marginBottom="6dp">
        <TextView android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="wrap_content"
            android:text="GUCCI CORE TERMINAL"
            android:textColor="@color/accent_green"
            android:textSize="16sp" android:textStyle="bold"
            android:fontFamily="sans-serif-black"/>
        <TextView android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:text="Auto-License " android:textColor="@color/text_secondary"
            android:textSize="11sp"/>
        <com.google.android.material.materialswitch.MaterialSwitch
            android:id="@+id/swAutoLicense"
            android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:checked="true"/>
    </LinearLayout>

    <!-- TERMINAL VIEW -->
    <com.google.android.material.card.MaterialCardView
        android:layout_width="match_parent" android:layout_height="0dp"
        android:layout_weight="1"
        app:cardBackgroundColor="#000000"
        app:cardCornerRadius="12dp"
        app:strokeColor="#1F2633"
        app:strokeWidth="1dp"
        android:layout_marginBottom="6dp">
        <com.termux.view.TerminalView
            android:id="@+id/terminalView"
            android:layout_width="match_parent"
            android:layout_height="match_parent"/>
    </com.google.android.material.card.MaterialCardView>

    <!-- EXTRA KEYS ROW 1: Esc Tab PgUp Home End Im -->
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content"
        android:orientation="horizontal" android:layout_marginBottom="4dp">
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnEsc" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="36dp" android:text="Esc" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnTab" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="36dp" android:text="Tab" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnPgUp" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="36dp" android:text="PgUp" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnHome" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="36dp" android:text="Home" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnEnd" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="36dp" android:text="End" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnIm" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="36dp" android:text="Im" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp"/>
    </LinearLayout>

    <!-- EXTRA KEYS ROW 2: Ctrl Alt PgDn + Arrows -->
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content"
        android:orientation="horizontal" android:layout_marginBottom="6dp">
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnCtrl" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="40dp" android:text="Ctrl" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnAlt" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="40dp" android:text="Alt" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnPgDn" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="40dp" android:text="PgDn" android:textColor="#FFFFFF"
            android:textSize="11sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnArrowUp" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="40dp" android:text="▲" android:textColor="#FFFFFF"
            android:textSize="15sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnArrowDown" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="40dp" android:text="▼" android:textColor="#FFFFFF"
            android:textSize="15sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnArrowLeft" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="40dp" android:text="◀" android:textColor="#FFFFFF"
            android:textSize="15sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp" android:layout_marginEnd="3dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnArrowRight" android:layout_width="0dp" android:layout_weight="1"
            android:layout_height="40dp" android:text="▶" android:textColor="#FFFFFF"
            android:textSize="15sp" app:backgroundTint="#151A22" app:cornerRadius="6dp"
            android:insetTop="0dp" android:insetBottom="0dp" android:padding="0dp"/>
    </LinearLayout>

    <!-- INPUT ROW -->
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content"
        android:orientation="horizontal" android:gravity="center_vertical"
        android:layout_marginBottom="6dp">
        <EditText android:id="@+id/etTerminalInput"
            android:layout_width="0dp" android:layout_weight="1" android:layout_height="46dp"
            android:hint="Type response here…"
            android:textColor="@color/text_primary" android:textColorHint="@color/text_secondary"
            android:background="@drawable/bg_box_dark"
            android:paddingStart="10dp" android:paddingEnd="10dp"
            android:inputType="textNoSuggestions" android:imeOptions="actionSend"
            android:layout_marginEnd="6dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnTerminalSend"
            android:layout_width="wrap_content" android:layout_height="46dp"
            android:text="SEND" android:textColor="#000000"
            app:backgroundTint="@color/accent_green" app:cornerRadius="10dp"
            android:textStyle="bold" android:minWidth="70dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnEnter"
            android:layout_width="wrap_content" android:layout_height="46dp"
            android:text="⏎" android:textColor="#000000" android:textSize="18sp"
            app:backgroundTint="@color/accent_green" app:cornerRadius="10dp"
            android:minWidth="50dp" android:layout_marginStart="6dp"/>
    </LinearLayout>

    <!-- SAVE / STOP -->
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content"
        android:orientation="horizontal">
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnTerminalSaveConfig"
            android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp"
            android:text="💾 SAVE CONFIG" android:textColor="#000000"
            app:backgroundTint="#00E5A0" app:cornerRadius="12dp"
            android:textStyle="bold" android:layout_marginEnd="8dp"/>
        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnTerminalStop"
            style="@style/Widget.MaterialComponents.Button.OutlinedButton"
            android:layout_width="0dp" android:layout_weight="1" android:layout_height="48dp"
            android:text="⏹ STOP" android:textColor="#FF4D4D"
            app:strokeColor="#FF4D4D" app:cornerRadius="12dp" android:textStyle="bold"/>
    </LinearLayout>
</LinearLayout>
EOF
# ==========================================
# KOTLIN SOURCE CODE
# ==========================================
cat > app/src/main/java/com/example/shtile/AssetDecryptor.kt << 'EOF'
package com.example.shtile

import android.content.Context
import java.io.File

object AssetDecryptor {
    // 🔐 XOR key — StringFog obfuscates this automatically
    private val KEY get() = "Gx7!kq9#mP2\$wL8nZ5@vR3%cY6^bN1&".toByteArray()

    fun decryptAssetToBytes(context: Context, assetPath: String): ByteArray {
        val enc = context.assets.open(assetPath).use { it.readBytes() }
        val key = KEY
        val dec = ByteArray(enc.size)
        for (i in enc.indices) {
            dec[i] = (enc[i].toInt() xor key[i % key.size].toInt()).toByte()
        }
        return dec
    }

    fun decryptAssetToFile(context: Context, assetPath: String, outFile: File): File {
        val dec = decryptAssetToBytes(context, assetPath)
        outFile.parentFile?.mkdirs()
        outFile.outputStream().use { it.write(dec) }
        return outFile
    }
}
EOF
cat > app/src/main/java/com/example/shtile/Installer.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.os.Handler
import android.os.Looper
import java.io.File

object Installer {
    fun installAll(context: Context, onDone: ((Boolean) -> Unit)? = null) {
        Thread {
            var ok = true
            for (toggleKey in listOf("core", "brutal")) {
                try {
                    val cfg = ToggleConfigManager.getToggle(context, toggleKey)
                    if (!cfg.optBoolean("enabled", true)) { ok = false; continue }
                    val source = cfg.optString("source")
                    val execName = cfg.optString("exec_name")
                    val version = cfg.optInt("version", 0)
                    if (source.isEmpty()) { ok = false; continue }

                    // 🚀 Download from server (cached after first time)
                    val b = RemoteAssetHelper.getBytes(context, source, version)
                        ?: throw Exception("Download failed: $source")
                    val t = File(context.cacheDir, source)
                    t.writeBytes(b)

                    val cmd = "cp ${t.absolutePath} /data/local/tmp/.$execName && chmod 777 /data/local/tmp/.$execName && rm -f ${t.absolutePath}"
                    val p = ProcessBuilder("su", "-c", cmd).redirectErrorStream(true).start()
                    p.inputStream.bufferedReader().readText()
                    if (p.waitFor() != 0) { ok = false }
                    t.delete()
                } catch (e: Exception) { ok = false }
            }
            Handler(Looper.getMainLooper()).post { onDone?.invoke(ok) }
        }.start()
    }
}
EOF
cat > app/src/main/java/com/example/shtile/RemoteAssetHelper.kt << 'EOF'
package com.example.shtile

import android.content.Context
import java.io.File

object RemoteAssetHelper {
    private const val BASE_URL = "https://raw.githubusercontent.com/guccipanelfree/Guccicorenew/main/"
    private const val XOR_KEY = "Gx7!kq9#mP2\$wL8nZ5@vR3%cY6^bN1&"

    // 🚀 APK-only files (XOR encrypted in APK, never remote)
    private val APK_ONLY = setOf("sys_3.bin")

    // Legacy name → server source name (backward compatibility)
    private val LEGACY_MAP: Map<String, String> by lazy {
        mapOf(
            "ui_1.bin" to "Gucci_Ch", "ui_2.bin" to "Gucci_h", "ui_3.bin" to "Gucci_O",
            "ui_4.bin" to "Gucci_G", "ui_5.bin" to "Gucci_GO", "ui_6.bin" to "Gucci_CHS",
            "ui_7.bin" to "Gucci_B", "ui_8.bin" to "Gucci_M", "ui_9.bin" to "Gucci_L",
            "ui_10.bin" to "Gucci_OF", "ui_11.bin" to "Gucci_90", "ui_12.bin" to "Gucci_90G",
            "ui_13.bin" to "Gucci_100", "ui_14.bin" to "Gucci_100G", "ui_15.bin" to "Gucci_shade",
            "sys_1.bin" to "Gucci_core", "sys_2.bin" to "Gucci_brutal"
        )
    }

    // 🚀 PRIMARY API: pass source name directly (from toggle config)
    fun getBytes(context: Context, source: String, version: Int = 0): ByteArray? {
        if (source.isEmpty()) return null

        if (source in APK_ONLY) {
            return try {
                val enc = context.assets.open(source).use { it.readBytes() }
                if (enc.isNotEmpty()) xorDecrypt(enc) else null
            } catch (_: Exception) { null }
        }

        val realName = LEGACY_MAP[source] ?: source
        val cacheKey = buildCacheKey(realName, version)
        val cacheFile = File(context.cacheDir, "remote_$cacheKey")
        if (cacheFile.exists() && cacheFile.length() > 0) return cacheFile.readBytes()
        return downloadRaw(context, realName, cacheFile)
    }

    // Legacy signature (existing callers) — defaults version=0
    @JvmOverloads
    fun getBytesLegacy(context: Context, assetName: String): ByteArray? = getBytes(context, assetName, 0)

    private fun buildCacheKey(name: String, version: Int): String {
        val safe = name.replace(Regex("[^a-zA-Z0-9._-]"), "_")
        return "${safe}_v$version"
    }

    private fun resolveUrl(source: String): String {
        return if (source.startsWith("http://") || source.startsWith("https://")) source
        else BASE_URL + source
    }

    private fun downloadRaw(context: Context, source: String, cacheFile: File): ByteArray? {
        return try {
            val base = resolveUrl(source)
            val url = base + (if (source.contains("?")) "&" else "?") + "t=" + System.currentTimeMillis()
            val bytes = SecureHttp.downloadBytes(context, url) ?: return null
            if (bytes.isNotEmpty()) {
                cacheFile.writeBytes(bytes)
                return bytes
            }
            null
        } catch (_: Exception) { null }
    }

    private fun xorDecrypt(enc: ByteArray): ByteArray {
        val key = XOR_KEY.toByteArray()
        val dec = ByteArray(enc.size)
        for (i in enc.indices) dec[i] = (enc[i].toInt() xor key[i % key.size].toInt()).toByte()
        return dec
    }

    // Helper: get source name + version from toggle config
    fun getToggleSource(context: Context, key: String, on: Boolean): String? {
        val cfg = ToggleConfigManager.getToggle(context, key)
        if (!cfg.optBoolean("enabled", true)) return null
        val s = if (on) cfg.optString("on_source") else cfg.optString("off_source")
        return s.takeIf { it.isNotEmpty() }
    }

    fun getToggleVersion(context: Context, key: String): Int {
        return ToggleConfigManager.getToggle(context, key).optInt("version", 0)
    }

    fun clearCache(context: Context) {
        try {
            context.cacheDir.listFiles()?.forEach { f ->
                if (f.name.startsWith("remote_")) f.delete()
            }
        } catch (_: Exception) {}
    }
}
EOF
cat > app/src/main/java/com/example/shtile/SecureHttp.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.util.Base64
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import java.io.IOException
import java.net.Proxy
import java.net.ProxySelector
import java.net.SocketAddress
import java.net.URI
import java.security.KeyStore
import java.security.cert.CertificateException
import java.security.cert.X509Certificate
import java.util.concurrent.TimeUnit
import javax.net.ssl.HostnameVerifier
import javax.net.ssl.SSLContext
import javax.net.ssl.TrustManagerFactory
import javax.net.ssl.X509TrustManager

object SecureHttp {

    private val t1 = "Z2hwX2pIVDVjZkllMEcyMXRoUGRVeVY2SzZlOU1vSGlpSTRLUHhGYg"
    private val t2 = ""
    private val t3 = ""

    fun getToken(): String = String(Base64.decode(t1 + t2 + t3, Base64.DEFAULT)).trim()

    private val ALLOWED_HOSTS = setOf(
        "api.github.com",
        "raw.githubusercontent.com",
        "github.com",                    // 🚀 NEW: GitHub Release asset URLs
        "objects.githubusercontent.com"  // 🚀 NEW: GitHub Release CDN redirect
    )

    private val FORBIDDEN_CA_WORDS = listOf(
        "REQABLE", "HTTPCANARY", "CHARLES", "FIDDLER", "MITM", "BURP",
        "PORTSWIGGER", "PROXYMAN", "ANYPROXY", "WHISTLE", "PCAPDROID"
    )

    private val client: OkHttpClient by lazy { buildClient() }

    private fun buildClient(): OkHttpClient {
        val defaultTmf = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm())
        defaultTmf.init(null as KeyStore?)
        val defaultTm = defaultTmf.trustManagers.filterIsInstance<X509TrustManager>().first()

        val strictTm = object : X509TrustManager {
            override fun checkClientTrusted(chain: Array<out X509Certificate>?, authType: String?) {
                defaultTm.checkClientTrusted(chain, authType)
            }
            override fun checkServerTrusted(chain: Array<out X509Certificate>?, authType: String?) {
                if (chain == null || chain.isEmpty()) throw CertificateException("Empty cert chain")
                defaultTm.checkServerTrusted(chain, authType)
                val leaf = chain[0]
                val subject = leaf.subjectDN.name.uppercase()
                val issuer = leaf.issuerDN.name.uppercase()
                if (FORBIDDEN_CA_WORDS.any { subject.contains(it) || issuer.contains(it) }) {
                    throw CertificateException("Capture proxy CA blocked")
                }
            }
            override fun getAcceptedIssuers(): Array<X509Certificate> = defaultTm.acceptedIssuers
        }

        val sslCtx = SSLContext.getInstance("TLS")
        sslCtx.init(null, arrayOf(strictTm), null)

        val hostnameVerifier = HostnameVerifier { hostname, session ->
            if (hostname !in ALLOWED_HOSTS) return@HostnameVerifier false
            javax.net.ssl.HttpsURLConnection.getDefaultHostnameVerifier().verify(hostname, session)
        }

        val noProxySelector = object : ProxySelector() {
            override fun select(uri: URI?): MutableList<Proxy> = mutableListOf(Proxy.NO_PROXY)
            override fun connectFailed(uri: URI?, sa: SocketAddress?, ioe: IOException?) {}
        }

        return OkHttpClient.Builder()
            .proxy(Proxy.NO_PROXY)
            .proxySelector(noProxySelector)
            .sslSocketFactory(sslCtx.socketFactory, strictTm)
            .hostnameVerifier(hostnameVerifier)
            .retryOnConnectionFailure(false)
            .connectTimeout(15, TimeUnit.SECONDS)
            .readTimeout(30, TimeUnit.SECONDS)
            .writeTimeout(30, TimeUnit.SECONDS)
            .callTimeout(45, TimeUnit.SECONDS)
            .build()
    }

    private fun preflight(context: Context, url: String) {
        val host = try { URI(url).host ?: "" } catch (_: Exception) { "" }
        if (host !in ALLOWED_HOSTS) throw IOException("Blocked host: $host")
    }

    fun getString(context: Context, url: String): String {
        preflight(context, url)
        val req = Request.Builder()
            .url(url)
            .header("Authorization", "Bearer ${getToken()}")
            .header("Accept", "application/vnd.github+json")
            .header("X-GitHub-Api-Version", "2022-11-28")
            .header("User-Agent", "Gucci-Loader-App")
            .build()
        client.newCall(req).execute().use { resp ->
            if (!resp.isSuccessful) throw IOException("HTTP ${resp.code}")
            return resp.body?.string() ?: throw IOException("Empty body")
        }
    }

    fun putJson(context: Context, url: String, body: String): Boolean {
        preflight(context, url)
        val mediaType = "application/json; charset=utf-8".toMediaType()
        val req = Request.Builder()
            .url(url)
            .put(body.toRequestBody(mediaType))
            .header("Authorization", "Bearer ${getToken()}")
            .header("Accept", "application/vnd.github+json")
            .header("X-GitHub-Api-Version", "2022-11-28")
            .header("User-Agent", "Gucci-Loader-App")
            .build()
        client.newCall(req).execute().use { resp -> return resp.isSuccessful }
    }

    fun downloadBytes(context: Context, url: String): ByteArray? {
        return try {
            preflight(context, url)
            val req = Request.Builder().url(url).header("User-Agent", "Gucci-Loader-App").build()
            client.newCall(req).execute().use { resp ->
                if (!resp.isSuccessful) return null
                resp.body?.bytes()
            }
        } catch (_: Exception) { null }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/ShellInjector.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.media.*
import android.os.Looper
import android.os.Process
import java.io.DataInputStream
import java.io.File
import java.io.FileInputStream

object ShellInjector {
    private var outRate = 48000
    private var outCh   = 1
    @Volatile private var playThread: Thread? = null
    @Volatile private var isPaused = false

    @JvmStatic private var policyKeepAlive: Any? = null

    @JvmStatic
    fun main(args: Array<String>) {
        try {
            Looper.prepareMainLooper()
            val activityThreadClass = Class.forName("android.app.ActivityThread")
            val activityThread = activityThreadClass.getMethod("systemMain").invoke(null)
            val context = activityThreadClass.getMethod("getSystemContext").invoke(activityThread) as Context
            fakeShellIdentity(context)

            var trackSetup = setupAudioPolicy(context)
            if (trackSetup == null) {
                System.out.println("POLICY_FAILED_TRYING_FALLBACK")
                trackSetup = setupDirectTrack()
            }

            if (trackSetup == null) {
                System.out.println("ERROR: no_audio_track")
                System.exit(1)
            }
            val finalTrack: AudioTrack = trackSetup!!

            System.out.println("READY")

            val input = DataInputStream(System.`in`)
            while (true) {
                val cmd = try { input.readLine() } catch (_: Throwable) { null } ?: break
                when (cmd) {
                    "PLAY_FILE" -> {
                        val pathLen = try { input.readInt() } catch (_: Throwable) { 0 }
                        if (pathLen > 0 && pathLen < 4096) {
                            val pathBytes = ByteArray(pathLen)
                            try { input.readFully(pathBytes) } catch (_: Throwable) { continue }
                            val path = String(pathBytes)
                            isPaused = false

                            // 🚀 FIX: Stop old thread cleanly BEFORE starting new one
                            // Prevents overlap/glitch when switching songs
                            playThread?.let { old ->
                                old.interrupt()
                                try { old.join(500) } catch (_: Throwable) {}
                            }

                            try { finalTrack.pause(); finalTrack.flush(); finalTrack.play() } catch (_: Throwable) {}
                            val t = Thread { playFile(finalTrack, path) }
                            playThread = t
                            t.start()
                        }
                    }
                    "PAUSE" -> { isPaused = true; try { finalTrack.pause() } catch (_: Throwable) {} }
                    "RESUME" -> { isPaused = false; try { finalTrack.play() } catch (_: Throwable) {} }
                    "STOP" -> {
                        isPaused = false
                        playThread?.let { old ->
                            old.interrupt()
                            try { old.join(300) } catch (_: Throwable) {}
                        }
                        try { finalTrack.pause(); finalTrack.flush(); finalTrack.play() } catch (_: Throwable) {}
                    }
                    "QUIT" -> {
                        isPaused = false
                        playThread?.interrupt()
                        System.exit(0)
                    }
                }
            }
        } catch (t: Throwable) {
            System.out.println("ERROR: ${t.message}")
            System.exit(1)
        }
    }

    private fun setupAudioPolicy(context: Context): AudioTrack? {
        return try {
            val mixRuleClass = Class.forName("android.media.audiopolicy.AudioMixingRule")
            val mixRuleBuilderClass = Class.forName("android.media.audiopolicy.AudioMixingRule\$Builder")
            val ruleBuilder = mixRuleBuilderClass.getConstructor().newInstance()
            try {
                val setRole = mixRuleBuilderClass.getMethod("setTargetMixRole", Int::class.java)
                setRole.invoke(ruleBuilder, 1)
            } catch (_: Throwable) {}

            val capturePresetRule = mixRuleClass.getField("RULE_MATCH_ATTRIBUTE_CAPTURE_PRESET").getInt(null)
            val addRuleMethod = mixRuleBuilderClass.getMethod("addRule", AudioAttributes::class.java, Int::class.java)
            val presets = intArrayOf(1, 5, 6, 7, 9)
            val attrBuilderClass = Class.forName("android.media.AudioAttributes\$Builder")
            val setCapturePreset = attrBuilderClass.getMethod("setCapturePreset", Int::class.java)
            for (p in presets) {
                try {
                    val b = attrBuilderClass.getConstructor().newInstance()
                    setCapturePreset.invoke(b, p)
                    val aa = attrBuilderClass.getMethod("build").invoke(b) as AudioAttributes
                    addRuleMethod.invoke(ruleBuilder, aa, capturePresetRule)
                } catch (_: Throwable) {}
            }
            val mixRule = mixRuleBuilderClass.getMethod("build").invoke(ruleBuilder)

            val audioMixClass = Class.forName("android.media.audiopolicy.AudioMix")
            val audioMixBuilderClass = Class.forName("android.media.audiopolicy.AudioMix\$Builder")
            val audioPolicyClass = Class.forName("android.media.audiopolicy.AudioPolicy")
            val audioPolicyBuilderClass = Class.forName("android.media.audiopolicy.AudioPolicy\$Builder")
            val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

            var flagRender = 1
            var flagLoopBack = 2
            try { flagLoopBack = audioMixClass.getField("ROUTE_FLAG_LOOP_BACK").getInt(null) } catch (_: Throwable) {}
            try { flagRender = audioMixClass.getField("ROUTE_FLAG_RENDER").getInt(null) } catch (_: Throwable) {}

            val combos = listOf(
                intArrayOf(48000, AudioFormat.CHANNEL_OUT_MONO,   flagLoopBack),
                intArrayOf(48000, AudioFormat.CHANNEL_OUT_STEREO, flagLoopBack),
                intArrayOf(44100, AudioFormat.CHANNEL_OUT_MONO,   flagLoopBack),
                intArrayOf(44100, AudioFormat.CHANNEL_OUT_STEREO, flagLoopBack),
                intArrayOf(16000, AudioFormat.CHANNEL_OUT_MONO,   flagLoopBack),
                intArrayOf(48000, AudioFormat.CHANNEL_OUT_MONO,   flagLoopBack or flagRender),
                intArrayOf(48000, AudioFormat.CHANNEL_OUT_STEREO, flagLoopBack or flagRender)
            )

            for (combo in combos) {
                val rate = combo[0]; val ch = combo[1]; val flags = combo[2]
                try {
                    val mixBuilder = audioMixBuilderClass.getConstructor(mixRuleClass).newInstance(mixRule)
                    val fmt = AudioFormat.Builder().setSampleRate(rate).setEncoding(AudioFormat.ENCODING_PCM_16BIT).setChannelMask(ch).build()
                    audioMixBuilderClass.getMethod("setFormat", AudioFormat::class.java).invoke(mixBuilder, fmt)
                    audioMixBuilderClass.getMethod("setRouteFlags", Int::class.java).invoke(mixBuilder, flags)
                    val mix = audioMixBuilderClass.getMethod("build").invoke(mixBuilder)
                    val policyBuilder = audioPolicyBuilderClass.getConstructor(Context::class.java).newInstance(context)
                    try { audioPolicyBuilderClass.getMethod("setLooper", Looper::class.java).invoke(policyBuilder, Looper.getMainLooper()) } catch (_: Throwable) {}
                    audioPolicyBuilderClass.getMethod("addMix", audioMixClass).invoke(policyBuilder, mix)
                    val policy = audioPolicyBuilderClass.getMethod("build").invoke(policyBuilder)
                    val reg = AudioManager::class.java.getMethod("registerAudioPolicy", audioPolicyClass).invoke(audioManager, policy) as Int
                    if (reg == 0) {
                        policyKeepAlive = policy
                        val newTrack = audioPolicyClass.getMethod("createAudioTrackSource", audioMixClass).invoke(policy, mix) as AudioTrack
                        if (newTrack.state != AudioTrack.STATE_UNINITIALIZED) {
                            newTrack.setVolume(1.0f); newTrack.play()
                            outRate = rate; outCh = if (ch == AudioFormat.CHANNEL_OUT_MONO) 1 else 2
                            return newTrack
                        } else {
                            newTrack.release()
                            try { AudioManager::class.java.getMethod("unregisterAudioPolicy", audioPolicyClass).invoke(audioManager, policy) } catch (_: Throwable) {}
                        }
                    }
                } catch (_: Throwable) {}
            }
            null
        } catch (_: Throwable) { null }
    }

    private fun setupDirectTrack(): AudioTrack? {
        try {
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()

            for (rate in intArrayOf(48000, 44100)) {
                for (ch in intArrayOf(AudioFormat.CHANNEL_OUT_MONO, AudioFormat.CHANNEL_OUT_STEREO)) {
                    try {
                        val bufSize = AudioTrack.getMinBufferSize(rate, ch, AudioFormat.ENCODING_PCM_16BIT) * 4
                        val track = AudioTrack.Builder()
                            .setAudioAttributes(attrs)
                            .setAudioFormat(AudioFormat.Builder()
                                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                                .setSampleRate(rate).setChannelMask(ch).build())
                            .setBufferSizeInBytes(bufSize.coerceAtLeast(16384))
                            .setTransferMode(AudioTrack.MODE_STREAM)
                            .build()
                        if (track.state == AudioTrack.STATE_INITIALIZED) {
                            track.setVolume(1.0f); track.play()
                            outRate = rate
                            outCh = if (ch == AudioFormat.CHANNEL_OUT_MONO) 1 else 2
                            System.out.println("FALLBACK_READY")
                            return track
                        } else { track.release() }
                    } catch (_: Throwable) {}
                }
            }
            return null
        } catch (_: Throwable) { return null }
    }

    private fun fakeShellIdentity(context: Context) {
        if (Process.myUid() == 0) return
        try { val f = context.javaClass.getDeclaredField("mOpPackageName"); f.isAccessible = true; f.set(context, "com.android.shell") } catch (_: Throwable) {}
        try {
            val cls = Class.forName("android.content.AttributionSource\$Builder")
            val b = cls.getConstructor(Int::class.java).newInstance(Process.myUid())
            cls.getMethod("setPackageName", String::class.java).invoke(b, "com.android.shell")
            val src = cls.getMethod("build").invoke(b)
            val f = context.javaClass.getDeclaredField("mAttributionSource"); f.isAccessible = true; f.set(context, src)
        } catch (_: Throwable) {}
    }

    private fun waitIfPaused() {
        while (isPaused && !Thread.currentThread().isInterrupted) {
            try { Thread.sleep(30) } catch (_: InterruptedException) { Thread.currentThread().interrupt(); return }
        }
    }

    private fun playFile(track: AudioTrack, path: String) {
        var f: File? = null
        try {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_AUDIO)
            f = File(path)
            if (!f.exists()) { System.out.println("ERROR: file not found"); return }
            FileInputStream(f).use { input ->
                val buf = ByteArray(8192)
                while (!Thread.currentThread().isInterrupted) {
                    waitIfPaused()
                    if (Thread.currentThread().isInterrupted) return
                    val n = try { input.read(buf) } catch (_: Throwable) { -1 }
                    if (n <= 0) break
                    val usable = n - (n % 2)
                    var written = 0; var errCount = 0
                    while (written < usable && !Thread.currentThread().isInterrupted) {
                        waitIfPaused()
                        if (Thread.currentThread().isInterrupted) return
                        val r = try { track.write(buf, written, usable - written) } catch (_: Throwable) { -1 }
                        if (r > 0) { written += r; errCount = 0 }
                        else if (r == AudioTrack.ERROR_DEAD_OBJECT) return
                        else { errCount++; if (errCount > 30) return; Thread.sleep(5) }
                    }
                }
            }
        } catch (_: Throwable) {} finally {
            try { f?.delete() } catch (_: Throwable) {}
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/PasteEngine.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.content.pm.PackageManager
import rikka.shizuku.Shizuku
import java.io.File
import java.util.UUID

object PasteEngine {
    private fun isShizukuAvailable(): Boolean = try {
        Shizuku.pingBinder() && Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
    } catch (_: Throwable) { false }

    private fun shizukuProcess(cmd: String): Process? {
        return try {
            val m = Shizuku::class.java.getDeclaredMethod(
                "newProcess", Array<String>::class.java, Array<String>::class.java, String::class.java)
            m.isAccessible = true
            m.invoke(null, arrayOf("sh", "-c", cmd), null, null) as? Process
        } catch (_: Throwable) { null }
    }

    private fun toMediaPath(path: String): String =
        if (path.startsWith("/storage/emulated/0/"))
            path.replaceFirst("/storage/emulated/0/", "/data/media/0/")
        else path

    private fun normalizeInternal(path: String): String =
        if (path.startsWith("/data/user/0/"))
            path.replaceFirst("/data/user/0/", "/data/data/")
        else path

    // 🚀 Global namespace root runner (PdcachePatcher jaisa)
    private fun runRoot(cmd: String): Triple<Int, String, String> {
        val suPaths = listOf("/system/bin/su", "/system/xbin/su", "/sbin/su", "/su/bin/su")
        val su = suPaths.firstOrNull { File(it).exists() } ?: "su"
        val attempts = listOf(
            arrayOf(su, "-mm", "-c", cmd),
            arrayOf(su, "-M", "-c", cmd),
            arrayOf(su, "-c", "nsenter --mount=/proc/1/ns/mnt sh -c \"$cmd\""),
            arrayOf(su, "-c", cmd)
        )
        var lastErr = ""
        for (cmdArr in attempts) {
            try {
                val p = ProcessBuilder(*cmdArr).redirectErrorStream(true).start()
                val out = p.inputStream.bufferedReader().readText()
                val code = p.waitFor()
                if (code == 0) return Triple(0, out, "")
                lastErr = "${cmdArr.joinToString(" ")} → exit $code: ${out.take(150)}"
            } catch (e: Exception) {
                lastErr = e.message ?: "unknown"
            }
        }
        return Triple(-1, "", lastErr)
    }

    fun pasteBytes(context: Context, dec: ByteArray, targetDir: String, targetFileName: String): String? {
        val dir = if (targetDir.endsWith("/")) targetDir else "$targetDir/"
        val fullTarget = "$dir$targetFileName"
        var lastErr: String? = null

        // 1️⃣ Direct write (Android 10 / writable paths)
        try {
            val dirFile = File(dir)
            if (dirFile.exists() || dirFile.mkdirs()) {
                val f = File(dirFile, targetFileName)
                f.writeBytes(dec)
                try { f.setReadable(true, false) } catch (_: Exception) {}
                if (f.exists() && f.length() == dec.size.toLong()) return null
            }
        } catch (e: Exception) { lastErr = "Direct: ${e.message}" }

        // 2️⃣ Shizuku (non-root, public storage only)
        if (isShizukuAvailable() && !dir.startsWith("/data/user/0/") && !dir.startsWith("/data/data/")) {
            try {
                val tmpPath = "/data/local/tmp/.g_${UUID.randomUUID().toString().replace("-", "")}"
                val p1 = shizukuProcess("cat > '$tmpPath'") ?: throw Exception("shizuku write fail")
                p1.outputStream.write(dec); p1.outputStream.flush(); p1.outputStream.close()
                p1.waitFor()

                val refDir = dir.trimEnd('/')
                val cmd = "mkdir -p '$dir' && cp -f '$tmpPath' '$fullTarget' && chmod 777 '$fullTarget' && (chcon --reference='$refDir' '$fullTarget' 2>/dev/null || true) && rm -f '$tmpPath' && echo PASTE_OK"
                val p2 = shizukuProcess(cmd) ?: throw Exception("shizuku copy fail")
                val out = p2.inputStream.bufferedReader().readText()
                p2.waitFor()
                if (out.contains("PASTE_OK")) return null
                lastErr = "Shizuku: ${out.take(80)}"
            } catch (e: Exception) { lastErr = "Shizuku: ${e.message}" }
        }

        // 3️⃣ Root — global namespace + all path variants
        try {
            val tmp = File(context.cacheDir, ".g_${UUID.randomUUID().toString().replace("-", "")}")
            tmp.writeBytes(dec)

            val dirVariants = listOf(
                dir,
                toMediaPath(dir),
                normalizeInternal(dir)
            ).distinct()

            for (tryDir in dirVariants) {
                val tryRef = tryDir.trimEnd('/')
                val tryFull = "${tryDir}${targetFileName}"

                // Copy temp to /data/local/tmp first (root always sees it)
                val tmpInTmp = "/data/local/tmp/.p_${UUID.randomUUID().toString().replace("-", "")}"
                val resTmp = runRoot("cp '${tmp.absolutePath}' '$tmpInTmp' && chmod 644 '$tmpInTmp'")
                if (resTmp.first != 0) { lastErr = "tmp copy: ${resTmp.third}"; continue }

                val script = File(context.cacheDir, ".g_paste_${UUID.randomUUID().toString().replace("-", "")}.sh")
                script.writeText("""
                    #!/system/bin/sh
                    TARGET_DIR="$tryDir"
                    mkdir -p "${'$'}TARGET_DIR" || exit 1
                    cp -f "$tmpInTmp" "$tryFull" || exit 2
                    chmod 777 "$tryFull" 2>/dev/null
                    REF=$(stat -c '%u:%g' "${'$'}TARGET_DIR" 2>/dev/null)
                    [ -n "${'$'}REF" ] && chown "${'$'}REF" "$tryFull" 2>/dev/null
                    CTX=$(ls -Zd "$tryRef" 2>/dev/null | awk '{print ${'$'}1}')
                    if [ -n "${'$'}CTX" ] && [ "${'$'}CTX" != "?" ]; then
                        chcon "${'$'}CTX" "$tryFull" 2>/dev/null
                    else
                        chcon --reference="$tryRef" "$tryFull" 2>/dev/null
                    fi
                    rm -f "$tmpInTmp"
                    [ -s "$tryFull" ] || exit 3
                    echo PASTE_SUCCESSFUL
                """.trimIndent())
                ProcessBuilder("su", "-c", "chmod 777 ${script.absolutePath}").start().waitFor()

                val res = runRoot("sh ${script.absolutePath}")
                script.delete()
                if (res.first == 0 && res.second.contains("PASTE_SUCCESSFUL")) {
                    tmp.delete()
                    return null
                } else {
                    lastErr = "Root: ${res.third} | out: ${res.second.take(80)}"
                    try { runRoot("rm -f '$tmpInTmp'") } catch (_: Exception) {}
                }
            }
            tmp.delete()
        } catch (e: Exception) {
            lastErr = "Root: ${e.message}"
        }

        return lastErr ?: "All methods failed"
    }

    fun deleteFile(context: Context, targetDir: String, targetFileName: String): String? {
        val dir = if (targetDir.endsWith("/")) targetDir else "$targetDir/"
        val fullTarget = "$dir$targetFileName"
        var lastErr: String? = null

        try {
            val f = File(dir, targetFileName)
            if (!f.exists() || f.delete()) return null
        } catch (e: Exception) { lastErr = "Direct: ${e.message}" }

        if (isShizukuAvailable() && !dir.startsWith("/data/user/0/") && !dir.startsWith("/data/data/")) {
            try {
                val p = shizukuProcess("rm -f '$fullTarget' && echo DELETE_OK")
                if (p != null) {
                    val out = p.inputStream.bufferedReader().readText()
                    if (out.contains("DELETE_OK")) return null
                    lastErr = "Shizuku: ${out.take(80)}"
                }
            } catch (e: Exception) { lastErr = "Shizuku: ${e.message}" }
        }

        try {
            for (p in listOf(fullTarget, toMediaPath(fullTarget), normalizeInternal(fullTarget)).distinct()) {
                val res = runRoot("rm -f '$p' && echo DELETE_OK")
                if (res.first == 0 && res.second.contains("DELETE_OK")) return null
                lastErr = "Root: ${res.third}"
            }
        } catch (e: Exception) { lastErr = "Root: ${e.message}" }

        return lastErr ?: "Delete failed"
    }
}
EOF
cat > app/src/main/java/com/example/shtile/PdcachePatcher.kt << 'EOF'
package com.example.shtile

import android.content.Context
import java.io.File
import java.util.UUID

object PdcachePatcher {

    private fun indexOfAscii(haystack: ByteArray, needleStr: String): Int {
        val needle = needleStr.toByteArray(Charsets.US_ASCII)
        if (needle.isEmpty() || haystack.size < needle.size) return -1
        outer@ for (i in 0..(haystack.size - needle.size)) {
            for (j in needle.indices) {
                if (haystack[i + j] != needle[j]) continue@outer
            }
            return i
        }
        return -1
    }

    private fun runRoot(cmd: String): Triple<Int, String, String> {
        val suPaths = listOf("/system/bin/su", "/system/xbin/su", "/sbin/su", "/su/bin/su")
        val su = suPaths.firstOrNull { File(it).exists() } ?: "su"
        val attempts = listOf(
            arrayOf(su, "-mm", "-c", cmd),
            arrayOf(su, "-M", "-c", cmd),
            arrayOf(su, "-c", "nsenter --mount=/proc/1/ns/mnt sh -c \"$cmd\""),
            arrayOf(su, "-c", cmd)
        )
        var lastErr = ""
        for (cmdArr in attempts) {
            try {
                val p = ProcessBuilder(*cmdArr).redirectErrorStream(true).start()
                val out = p.inputStream.bufferedReader().readText()
                val code = p.waitFor()
                if (code == 0) return Triple(0, out, "")
                lastErr = "${cmdArr.joinToString(" ")} → exit $code: ${out.take(150)}"
            } catch (e: Exception) {
                lastErr = e.message ?: "unknown"
            }
        }
        return Triple(-1, "", lastErr)
    }

    private fun normalizePath(p: String): String {
        return if (p.startsWith("/data/user/0/")) p.replaceFirst("/data/user/0/", "/data/data/") else p
    }

    // 🚀 NEW: onHex + offHex as params (from toggle config)
    // on=true  → offHex → onHex  (moves to ON state)
    // on=false → onHex → offHex  (reverts to OFF state)
    fun patch(context: Context, targetPath: String, on: Boolean, onHex: String, offHex: String): String? {
        val fromStr = if (on) offHex else onHex
        val toStr = if (on) onHex else offHex
        if (fromStr.isEmpty() || toStr.isEmpty()) return "Empty hex values"

        val fromBytes = fromStr.toByteArray(Charsets.US_ASCII)
        val toBytes = toStr.toByteArray(Charsets.US_ASCII)
        val from32 = fromStr.take(32)
        val to32 = toStr.take(32)
        val from32Bytes = from32.toByteArray(Charsets.US_ASCII)
        val to32Bytes = to32.toByteArray(Charsets.US_ASCII)

        val pathVariants = listOf(targetPath, normalizePath(targetPath)).distinct()
        val cacheIn = File(context.cacheDir, ".pdc_in_${UUID.randomUUID().toString().replace("-", "")}")
        val cacheOut = File(context.cacheDir, ".pdc_out_${UUID.randomUUID().toString().replace("-", "")}")

        try {
            var readOk = false
            var lastErr = ""
            var usedPath = targetPath
            for (p in pathVariants) {
                val cpIn = "cp '$p' '${cacheIn.absolutePath}' && chmod 644 '${cacheIn.absolutePath}'"
                val res = runRoot(cpIn)
                if (res.first == 0 && cacheIn.exists() && cacheIn.length() > 0) {
                    readOk = true; usedPath = p; break
                }
                lastErr = res.third
            }
            if (!readOk) return "Cannot read pdcache: $lastErr"

            val currentBytes = cacheIn.readBytes()
            cacheIn.delete()

            var patched = false
            var idx = indexOfAscii(currentBytes, fromStr)
            if (idx >= 0) {
                System.arraycopy(toBytes, 0, currentBytes, idx, toBytes.size)
                patched = true
            } else {
                idx = indexOfAscii(currentBytes, from32)
                if (idx >= 0) {
                    System.arraycopy(to32Bytes, 0, currentBytes, idx, to32Bytes.size)
                    patched = true
                }
            }

            if (!patched) {
                // Already in target state?
                if (indexOfAscii(currentBytes, toStr) >= 0 || indexOfAscii(currentBytes, to32) >= 0) return null
                return "Value not found in pdcache"
            }

            cacheOut.writeBytes(currentBytes)
            val parent = File(usedPath).parent ?: "/data/data/com.dts.freefiremax/files"
            val cpOut = "cp '${cacheOut.absolutePath}' '$usedPath' && chmod 666 '$usedPath' && " +
                    "REF=\$(stat -c '%u:%g' '$parent' 2>/dev/null); [ -n \"\$REF\" ] && chown \"\$REF\" '$usedPath' 2>/dev/null || true; " +
                    "chcon --reference='$parent' '$usedPath' 2>/dev/null || true"
            val resOut = runRoot(cpOut)
            cacheOut.delete()
            if (resOut.first != 0) return "Write failed: ${resOut.third}"
            return null
        } catch (e: Exception) {
            cacheIn.delete(); cacheOut.delete()
            return e.message ?: "Unknown error"
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/ToggleConfigManager.kt << 'EOF'
package com.example.shtile

import android.content.Context
import org.json.JSONObject

object ToggleConfigManager {
    private const val PREFS = "GucciPrefs"
    private const val KEY_TOGGLES_JSON = "toggles_config_json"
    private const val KEY_DRIVERS_JSON = "drivers_config_json"

    @Volatile private var cachedToggles: JSONObject? = null
    @Volatile private var cachedDrivers: JSONObject? = null

    private fun filePasteCfg(label: String, onSource: String, offSource: String, destDir: String, destName: String, mode: String = "any"): JSONObject {
        return JSONObject()
            .put("label", label).put("enabled", true).put("type", "file_paste")
            .put("on_source", onSource).put("off_source", offSource)
            .put("dest_dir", destDir).put("dest_name", destName)
            .put("mode", mode).put("version", 1)
    }

    private fun hexPatchCfg(label: String, targetFile: String, onHex: String, offHex: String, mode: String = "root"): JSONObject {
        return JSONObject()
            .put("label", label).put("enabled", true).put("type", "hex_patch")
            .put("target_file", targetFile).put("on_hex", onHex).put("off_hex", offHex)
            .put("mode", mode).put("version", 1)
    }

    private fun execCfg(label: String, source: String, execName: String, mode: String = "root"): JSONObject {
        return JSONObject()
            .put("label", label).put("enabled", true).put("type", "exec")
            .put("source", source).put("exec_name", execName)
            .put("mode", mode).put("version", 1)
    }

    private fun defaultToggles(): JSONObject {
        val j = JSONObject()
        val avatarDir = "/data/user/0/com.dts.freefiremax/files/contentcache/Compulsory/android/gameassetbundles/avatar/"
        val avatarName = "assetindexer.NrMeQaI~2FF2Y5P97PB05l~2FjVuiSw~3D"
        val optDir = "/storage/emulated/0/Android/data/com.dts.freefiremax/files/contentcache/Optional/android/"
        val gameassetDir = "/storage/emulated/0/Android/data/com.dts.freefiremax/files/contentcache/Optional/android/gameassetbundles/"
        val pdcacheFile = "/data/user/0/com.dts.freefiremax/files/split_asset_pack_install_time.apk.pdcache"

        j.put("detector", filePasteCfg("GUCCI DETECTOR", "Gucci_Ch", "Gucci_O", avatarDir, avatarName))
        j.put("hs", filePasteCfg("GUCCI HS", "Gucci_h", "Gucci_O", avatarDir, avatarName))
        j.put("drag_hs", filePasteCfg("DRAG HS", "Gucci_CHS", "Gucci_O", avatarDir, avatarName))
        j.put("body_hs", filePasteCfg("BODY HS", "Gucci_B", "Gucci_O", avatarDir, avatarName))
        j.put("magic", filePasteCfg("MAGIC", "Gucci_M", "Gucci_O", avatarDir, avatarName))
        j.put("location", hexPatchCfg("LOCATION", pdcacheFile,
            "216a7113b7f1bc74eb2289d47f2a406d4e8",
            "a556904173b3c9f4bbda0fc38d2e760a4e8"))
        j.put("gloo_cross", filePasteCfg("GLOO CROSS", "Gucci_G", "Gucci_GO", optDir, "fileinfo"))

        j.put("mods_offline", filePasteCfg("GUCCI OFFLINE", "Gucci_OF", "Gucci_OF", optDir, "fileinfo"))
        j.put("mods_90", filePasteCfg("GUCCI LOCATION (90%)", "Gucci_90", "Gucci_OF", optDir, "fileinfo"))
        j.put("mods_90g", filePasteCfg("GUCCI LOCATION (90%)+GLOO", "Gucci_90G", "Gucci_OF", optDir, "fileinfo"))
        j.put("mods_100", filePasteCfg("GUCCI LOCATION (100%)", "Gucci_100", "Gucci_OF", optDir, "fileinfo"))
        j.put("mods_100g", filePasteCfg("GUCCI LOCATION (100%)+GLOO", "Gucci_100G", "Gucci_OF", optDir, "fileinfo"))
        j.put("mods_gloo", filePasteCfg("GUCCI GLOO ONLY", "Gucci_G", "Gucci_OF", optDir, "fileinfo"))
        j.put("mods_shader", filePasteCfg("GUCCI 100% ACTIVATE", "Gucci_shade", "Gucci_OF", gameassetDir, "shaders.~2Fguccicorecolour~3D"))

        j.put("core", execCfg("Gucci Core (INX)", "Gucci_core", "sys_core"))
        j.put("brutal", execCfg("Gucci Brutal (Turbo)", "Gucci_brutal", "sys_brutal"))

        return j
    }

    private fun defaultDrivers(): JSONObject {
        return JSONObject().put("enabled", true).put("base_url", "").put("version", 1)
    }

    // 🚀 FIX: server config me empty field ho to default ko preserve karo
    fun updateFromServer(context: Context, root: JSONObject) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val toggles = root.optJSONObject("toggles")
        if (toggles != null) {
            prefs.edit().putString(KEY_TOGGLES_JSON, toggles.toString()).apply()
            cachedToggles = null
        }
        val drivers = root.optJSONObject("drivers_config")
        if (drivers != null) {
            prefs.edit().putString(KEY_DRIVERS_JSON, drivers.toString()).apply()
            cachedDrivers = null
        }
    }

    private fun loadToggles(context: Context): JSONObject {
        cachedToggles?.let { return it }
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_TOGGLES_JSON, null)
        val merged = defaultToggles()
        if (raw != null) {
            try {
                val server = JSONObject(raw)
                val it = server.keys()
                while (it.hasNext()) {
                    val k = it.next()
                    val sObj = server.optJSONObject(k) ?: continue
                    val existing = merged.optJSONObject(k) ?: JSONObject()
                    val cur = JSONObject(existing.toString())
                    val sit = sObj.keys()
                    while (sit.hasNext()) {
                        val sk = sit.next()
                        val sVal = sObj.get(sk)
                        // 🚀 FIX: empty string value → skip (preserve default)
                        if (sVal is String && sVal.trim().isEmpty()) continue
                        cur.put(sk, sVal)
                    }
                    merged.put(k, cur)
                }
            } catch (_: Exception) {}
        }
        cachedToggles = merged
        return merged
    }

    fun getToggle(context: Context, key: String): JSONObject {
        val toggles = loadToggles(context)
        return toggles.optJSONObject(key) ?: JSONObject().put("enabled", false)
    }

    fun getDriversConfig(context: Context): JSONObject {
        cachedDrivers?.let { return it }
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_DRIVERS_JSON, null)
        val cfg = if (raw != null) try { JSONObject(raw) } catch (_: Exception) { defaultDrivers() } else defaultDrivers()
        cachedDrivers = cfg
        return cfg
    }

    fun clearCache() {
        cachedToggles = null
        cachedDrivers = null
    }
}
EOF
cat > app/src/main/java/com/example/shtile/DynamicDeployManager.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.widget.Toast
import org.json.JSONArray
import rikka.shizuku.Shizuku
import java.io.File

object DynamicDeployManager {
    private const val PREFS = "GucciPrefs"

    private fun isRootAvailable(): Boolean {
        val paths = listOf("/system/bin/su", "/system/xbin/su", "/sbin/su", "/su/bin/su")
        return paths.any { File(it).exists() }
    }

    private fun isShizukuAvailable(): Boolean = try {
        Shizuku.pingBinder() && Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
    } catch (_: Throwable) { false }

    // Returns number of files deployed successfully
    fun deployAll(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val filesJsonStr = prefs.getString("dynamic_files_json", null) ?: return 0
        val arr = try { JSONArray(filesJsonStr) } catch (_: Exception) { return 0 }

        var deployed = 0
        val total = arr.length()
        for (i in 0 until total) {
            try {
                val obj = arr.getJSONObject(i)
                if (!obj.optBoolean("enabled", true)) continue

                val id = obj.optString("id", "df_$i")
                val version = obj.optInt("version", 1)
                val deployedKey = "df_deployed_${id}_v$version"
                if (prefs.getBoolean(deployedKey, false)) continue

                val url = obj.optString("url").trim()
                val destDir = obj.optString("dest_dir").trim()
                val destName = obj.optString("dest_name").trim()
                val mode = obj.optString("mode", "any")
                val displayName = obj.optString("name", destName)

                if (url.isEmpty() || destDir.isEmpty() || destName.isEmpty()) continue

                // Mode check
                val canRoot = isRootAvailable()
                val canShizuku = isShizukuAvailable()
                val allowed = when (mode.lowercase()) {
                    "root" -> canRoot
                    "shizuku" -> canShizuku
                    "direct" -> true
                    else -> canRoot || canShizuku  // for "any" on Android 11+, direct won't work for private paths
                }
                if (!allowed) {
                    postToast(context, "⚠️ Skipped $displayName — ${mode} not available")
                    continue
                }

                postToast(context, "📥 Deploying ${i + 1}/$total: $displayName")

                // Download
                val bytes = SecureHttp.downloadBytes(context, url)
                if (bytes == null || bytes.isEmpty()) {
                    postToast(context, "❌ Download failed: $displayName")
                    continue
                }

                // Paste
                val err = PasteEngine.pasteBytes(context, bytes, destDir, destName)
                if (err == null) {
                    prefs.edit().putBoolean(deployedKey, true).apply()
                    deployed++
                    postToast(context, "✅ Deployed: $displayName")
                } else {
                    postToast(context, "❌ Deploy failed: $displayName — ${err.take(80)}")
                }
            } catch (e: Exception) {
                postToast(context, "❌ Deploy error: ${e.message?.take(60)}")
            }
        }
        return deployed
    }

    private fun postToast(context: Context, msg: String) {
        Handler(Looper.getMainLooper()).post {
            Toast.makeText(context.applicationContext, msg, Toast.LENGTH_SHORT).show()
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/AudioRouter.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.os.Handler
import android.os.Looper
import rikka.shizuku.Shizuku
import java.io.DataInputStream
import java.io.DataOutputStream
import java.io.File
import java.util.UUID

object AudioRouter {
    @Volatile private var routingActive = false
    @Volatile private var injectorProcess: Process? = null
    @Volatile private var isShizukuMode = false
    private val lock = Any()
    private val writeLock = Any()

    private fun postMain(block: () -> Unit) = Handler(Looper.getMainLooper()).post(block)

    fun isRootAvailable(): Boolean = try {
        val p = ProcessBuilder("su", "-c", "id").start()
        val out = p.inputStream.bufferedReader().readText(); p.waitFor()
        out.contains("uid=0")
    } catch (_: Throwable) { false }

    fun isShizukuAvailable(): Boolean = try {
        Shizuku.pingBinder() && Shizuku.checkSelfPermission() == android.content.pm.PackageManager.PERMISSION_GRANTED
    } catch (_: Throwable) { false }

    fun isActive(): Boolean = try {
        val p = injectorProcess
        p != null && routingActive && p.isAlive
    } catch (_: Throwable) { false }

    private fun shizukuProcess(cmd: String): Process? {
        return try {
            val m = Shizuku::class.java.getDeclaredMethod(
                "newProcess", Array<String>::class.java, Array<String>::class.java, String::class.java)
            m.isAccessible = true
            m.invoke(null, arrayOf("sh", "-c", cmd), null, null) as? Process
        } catch (_: Throwable) { null }
    }

    // 🚀 Kill any zombie ShellInjector processes (holds audio policy)
    private fun killZombieInjectors(useRoot: Boolean) {
        try {
            if (useRoot) {
                val p = Runtime.getRuntime().exec(arrayOf("su", "-c", "pkill -f com.example.shtile.ShellInjector; true"))
                p.waitFor()
            } else {
                shizukuProcess("pkill -f com.example.shtile.ShellInjector 2>/dev/null; true")?.waitFor()
            }
        } catch (_: Throwable) {}
        // Give audio HAL a moment to release resources
        try { Thread.sleep(400) } catch (_: Throwable) {}
    }

    fun enable(context: Context, onResult: (Boolean, String) -> Unit) {
        if (isActive()) {
            postMain { onResult(true, "✅ Mic Injection Active") }
            return
        }
        postMain { onResult(true, "⏳ Starting injector...") }

        Thread {
            synchronized(lock) {
                try {
                    if (isActive()) { postMain { onResult(true, "✅ Mic Injection Active") }; return@synchronized }

                    val useRoot = isRootAvailable()
                    val useShizuku = isShizukuAvailable()
                    if (!useRoot && !useShizuku) {
                        postMain { onResult(false, "❌ Root or Shizuku required") }; return@synchronized
                    }
                    isShizukuMode = !useRoot

                    // 🚀 FIX: Kill previous zombie injector (frees audio policy)
                    try { injectorProcess?.destroy() } catch (_: Throwable) {}
                    injectorProcess = null
                    routingActive = false
                    killZombieInjectors(useRoot)

                    val dexBytes = AssetDecryptor.decryptAssetToBytes(context, "sys_3.bin")
                    val randomFile = ".su3_${UUID.randomUUID().toString().replace("-", "")}"
                    val tmpPath = "/data/local/tmp/$randomFile"

                    if (useRoot) {
                        val p = Runtime.getRuntime().exec("su")
                        val os = DataOutputStream(p.outputStream)
                        os.writeBytes("cat > '$tmpPath'\n"); os.write(dexBytes)
                        os.writeBytes("\nchmod 755 '$tmpPath'\nexit\n")
                        os.flush(); os.close(); p.waitFor()
                    } else {
                        val p = shizukuProcess("cat > '$tmpPath' && chmod 755 '$tmpPath'") ?: throw Exception("Shizuku write failed")
                        p.outputStream.write(dexBytes); p.outputStream.close(); p.waitFor()
                    }

                    val scriptPath = "/data/local/tmp/run_${randomFile}.sh"
                    val scriptContent = """
                        #!/system/bin/sh
                        export CLASSPATH='$tmpPath'
                        (sleep 2; rm -f '$tmpPath' '$scriptPath') &
                        exec app_process /system/bin com.example.shtile.ShellInjector
                    """.trimIndent()

                    if (useRoot) {
                        val p = Runtime.getRuntime().exec("su")
                        val os = DataOutputStream(p.outputStream)
                        os.writeBytes("cat > '$scriptPath'\n$scriptContent\nchmod 755 '$scriptPath'\nexit\n")
                        os.flush(); os.close(); p.waitFor()
                    } else {
                        val p = shizukuProcess("cat > '$scriptPath' && chmod 755 '$scriptPath'") ?: throw Exception("Shizuku script failed")
                        p.outputStream.write(scriptContent.toByteArray()); p.outputStream.close(); p.waitFor()
                    }

                    val process = if (useRoot) {
                        val p = Runtime.getRuntime().exec("su")
                        val os = DataOutputStream(p.outputStream)
                        os.writeBytes("sh '$scriptPath'\n"); os.flush()
                        p
                    } else {
                        shizukuProcess("sh '$scriptPath'")
                    }

                    if (process == null) {
                        postMain { onResult(false, "❌ Failed to start") }; return@synchronized
                    }
                    injectorProcess = process

                    // 🚀 FIX: Non-blocking poll (reader.readLine() blocking bug fixed)
                    var success = false
                    var errorMsg = ""
                    val startTime = System.currentTimeMillis()
                    val sb = StringBuilder()
                    val buf = ByteArray(1024)

                    while (System.currentTimeMillis() - startTime < 15000) {
                        try {
                            val avail = process.inputStream.available()
                            if (avail > 0) {
                                val n = process.inputStream.read(buf, 0, minOf(avail, buf.size))
                                if (n > 0) {
                                    sb.append(String(buf, 0, n))
                                    val s = sb.toString()
                                    if (s.contains("READY")) { success = true; break }
                                    if (s.contains("ERROR") || s.contains("REG_FAIL") || s.contains("FALLBACK_READY")) {
                                        if (s.contains("FALLBACK_READY")) { success = true }
                                        else errorMsg = s.lines().firstOrNull { it.contains("ERROR") || it.contains("REG_FAIL") } ?: s
                                        break
                                    }
                                }
                            }
                        } catch (_: Throwable) { break }
                        if (!process.isAlive) {
                            val s = sb.toString()
                            errorMsg = s.ifBlank { "Process died" }
                            break
                        }
                        Thread.sleep(100)
                    }

                    routingActive = success
                    postMain {
                        if (success) onResult(true, "✅ Mic Injection Active (${if (useRoot) "Root" else "Shizuku"})")
                        else {
                            try { injectorProcess?.destroy() } catch (_: Throwable) {}
                            injectorProcess = null
                            routingActive = false
                            killZombieInjectors(useRoot)
                            onResult(false, "❌ Injector failed. ${if (errorMsg.isNotBlank()) "Log: $errorMsg" else "Timeout."}")
                        }
                    }
                } catch (t: Throwable) {
                    routingActive = false
                    try { injectorProcess?.destroy() } catch (_: Throwable) {}
                    injectorProcess = null
                    postMain { onResult(false, "Enable error: ${t.message}") }
                }
            }
        }.start()
    }

    fun disable(context: Context, onResult: ((Boolean, String) -> Unit)? = null) {
        Thread {
            synchronized(lock) {
                val p = injectorProcess
                injectorProcess = null
                routingActive = false
                try { p?.outputStream?.write("QUIT\n".toByteArray()); p?.outputStream?.flush() } catch (_: Throwable) {}
                try { Thread.sleep(300) } catch (_: Throwable) {}
                try { p?.destroy() } catch (_: Throwable) {}
                // 🚀 FIX: Cleanup zombie process so audio policy is freed
                val useRoot = isRootAvailable()
                killZombieInjectors(useRoot)
                postMain { onResult?.invoke(true, "Injection OFF") }
            }
        }.start()
    }

    fun injectAudio(context: Context, samples: ShortArray) {
        if (samples.isEmpty()) return
        Thread {
            try {
                if (!isActive()) return@Thread

                val audioPath: String
                if (isShizukuMode) {
                    val path = "/data/local/tmp/.su_a_${System.currentTimeMillis()}.raw"
                    val p = shizukuProcess("cat > '$path'") ?: return@Thread
                    val os = p.outputStream
                    writeShortsToStream(os, samples)
                    os.close(); p.waitFor()
                    audioPath = path
                } else {
                    val f = File(context.cacheDir, ".su_a_${System.currentTimeMillis()}.raw")
                    val os = f.outputStream()
                    writeShortsToStream(os, samples)
                    os.close()
                    audioPath = f.absolutePath
                }

                synchronized(writeLock) {
                    val proc = injectorProcess ?: return@Thread
                    val dos = DataOutputStream(proc.outputStream)
                    dos.writeBytes("PLAY_FILE\n")
                    val pathBytes = audioPath.toByteArray()
                    dos.writeInt(pathBytes.size)
                    dos.write(pathBytes)
                    dos.flush()
                }
            } catch (_: Throwable) {}
        }.start()
    }

    private fun writeShortsToStream(os: java.io.OutputStream, samples: ShortArray) {
        val chunkShorts = 4096
        val buf = ByteArray(chunkShorts * 2)
        var offset = 0
        while (offset < samples.size) {
            val toWrite = minOf(chunkShorts, samples.size - offset)
            for (i in 0 until toWrite) {
                val s = samples[offset + i].toInt()
                buf[i * 2] = (s and 0xFF).toByte()
                buf[i * 2 + 1] = ((s shr 8) and 0xFF).toByte()
            }
            os.write(buf, 0, toWrite * 2)
            offset += toWrite
        }
    }

    fun pauseAudio(context: Context) = sendCmd("PAUSE")
    fun resumeAudio(context: Context) = sendCmd("RESUME")
    fun stopAudio(context: Context) = sendCmd("STOP")

    private fun sendCmd(cmd: String) {
        Thread {
            synchronized(writeLock) {
                try {
                    val p = injectorProcess ?: return@synchronized
                    val dos = DataOutputStream(p.outputStream)
                    dos.writeBytes("$cmd\n"); dos.flush()
                } catch (_: Throwable) {}
            }
        }.start()
    }
}
EOF
cat > app/src/main/java/com/example/shtile/DualAudioOutput.kt << 'EOF'
package com.example.shtile

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack

class DualAudioOutput(private val sampleRate: Int, private val channelMask: Int, monitorOn: Boolean = false) {
    private var injectionTrack: AudioTrack? = null
    private var monitorTrack: AudioTrack? = null
    private var monitorEnabled = monitorOn

    fun start() {
        val buf = AudioTrack.getMinBufferSize(sampleRate, channelMask, AudioFormat.ENCODING_PCM_16BIT).coerceAtLeast(4096)

        // Main injection track (Media usage so the AudioPolicy/tinymix can grab it)
        injectionTrack = build(AudioAttributes.USAGE_MEDIA, buf * 2)
        injectionTrack?.play()

        if (monitorEnabled) {
            monitorTrack = build(AudioAttributes.USAGE_MEDIA, buf * 2)
            monitorTrack?.play()
        }
    }

    private fun build(usage: Int, bufSize: Int) = AudioTrack.Builder()
        .setAudioAttributes(AudioAttributes.Builder().setUsage(usage).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
        .setAudioFormat(AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(sampleRate).setChannelMask(channelMask).build())
        .setBufferSizeInBytes(bufSize).setTransferMode(AudioTrack.MODE_STREAM).build()

    fun write(samples: ShortArray, off: Int = 0, len: Int = samples.size) {
        try { injectionTrack?.write(samples, off, len) } catch (_: Exception) {}
        if (monitorEnabled) {
            try { monitorTrack?.write(samples, off, len) } catch (_: Exception) {}
        }
    }

    fun stop() {
        try { injectionTrack?.pause(); injectionTrack?.flush(); injectionTrack?.release() } catch (_: Exception) {}
        injectionTrack = null
        try { monitorTrack?.pause(); monitorTrack?.flush(); monitorTrack?.release() } catch (_: Exception) {}
        monitorTrack = null
    }
}
EOF
cat > app/src/main/java/com/example/shtile/MediaDecoder.kt << 'EOF'
package com.example.shtile

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder

object MediaDecoder {
    data class DecodedAudio(val samples: ShortArray, val sampleRate: Int)

    fun decodeToPcm(file: File): DecodedAudio? {
        val extractor = MediaExtractor()
        try {
            extractor.setDataSource(file.absolutePath)
            var trackIdx = -1; var format: MediaFormat? = null
            for (i in 0 until extractor.trackCount) {
                val f = extractor.getTrackFormat(i)
                val mime = f.getString(MediaFormat.KEY_MIME) ?: continue
                if (mime.startsWith("audio/")) { trackIdx = i; format = f; break }
            }
            if (trackIdx < 0 || format == null) return null
            extractor.selectTrack(trackIdx)
            val mime = format.getString(MediaFormat.KEY_MIME)!!
            
            val sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            val channelCount = if (format.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) format.getInteger(MediaFormat.KEY_CHANNEL_COUNT) else 1
            
            val codec = MediaCodec.createDecoderByType(mime)
            codec.configure(format, null, null, 0); codec.start()
            val pcmOut = ByteArrayOutputStream()
            val info = MediaCodec.BufferInfo()
            var inEOS = false; var outEOS = false
            while (!outEOS) {
                if (!inEOS) {
                    val iIdx = codec.dequeueInputBuffer(10000)
                    if (iIdx >= 0) {
                        val inBuf = codec.getInputBuffer(iIdx)!!
                        val sz = extractor.readSampleData(inBuf, 0)
                        if (sz < 0) { codec.queueInputBuffer(iIdx, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM); inEOS = true }
                        else { codec.queueInputBuffer(iIdx, 0, sz, extractor.sampleTime, 0); extractor.advance() }
                    }
                }
                val oIdx = codec.dequeueOutputBuffer(info, 10000)
                if (oIdx >= 0) {
                    val outBuf = codec.getOutputBuffer(oIdx)!!
                    val chunk = ByteArray(info.size); outBuf.get(chunk); pcmOut.write(chunk)
                    codec.releaseOutputBuffer(oIdx, false)
                    if ((info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) outEOS = true
                }
            }
            codec.stop(); codec.release()
            
            val bytes = pcmOut.toByteArray()
            var shorts = ShortArray(bytes.size / 2)
            ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer().get(shorts)

            // 1. Downmix Stereo to Mono
            if (channelCount == 2) {
                val mono = ShortArray(shorts.size / 2)
                for (i in mono.indices) {
                    mono[i] = ((shorts[i * 2].toInt() + shorts[i * 2 + 1].toInt()) / 2).toShort()
                }
                shorts = mono
            }

            // 2. Perfect Resample to 48000Hz
            if (sampleRate != 48000) {
                val ratio = 48000.0 / sampleRate
                val newSize = (shorts.size * ratio).toInt()
                val resampled = ShortArray(newSize)
                for (i in resampled.indices) {
                    val srcIdx = i / ratio
                    val i0 = srcIdx.toInt().coerceIn(0, shorts.size - 1)
                    val i1 = (i0 + 1).coerceIn(0, shorts.size - 1)
                    val frac = (srcIdx - i0).toFloat()
                    resampled[i] = (shorts[i0] * (1 - frac) + shorts[i1] * frac).toInt().toShort()
                }
                return DecodedAudio(resampled, 48000)
            }
            return DecodedAudio(shorts, sampleRate)
        } catch (_: Exception) { return null } finally { extractor.release() }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/VoiceProcessor.kt << 'EOF'
package com.example.shtile

import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.pow
import kotlin.math.tanh

object VoiceProcessor {
    const val SAMPLE_RATE = 48000

    fun pitchShift(input: ShortArray, semitones: Float): ShortArray {
        if (semitones == 0f || input.isEmpty()) return input.copyOf()
        val factor = 2.0.pow(semitones / 12.0).toFloat()
        val out = ShortArray(input.size)
        val grain = 512
        val hop = 128
        val hann = FloatArray(grain) { (0.5 - 0.5 * cos(2.0 * Math.PI * it / (grain - 1))).toFloat() }
        val acc = FloatArray(input.size + grain)
        val wsum = FloatArray(input.size + grain)
        var outPos = 0
        var inPos = 0.0
        while (outPos < input.size) {
            for (j in 0 until grain) {
                val srcIdx = (inPos + j).toInt()
                val s = if (srcIdx in input.indices) input[srcIdx].toFloat() * hann[j] else 0f
                val dstIdx = outPos + j
                if (dstIdx in acc.indices) { acc[dstIdx] += s; wsum[dstIdx] += hann[j] }
            }
            outPos += hop
            inPos += hop * factor
        }
        for (i in out.indices) {
            out[i] = if (wsum[i] > 0.001f) (acc[i] / wsum[i]).toInt().coerceIn(-32768, 32767).toShort() else 0.toShort()
        }
        return out
    }

    class EchoState {
        private var delayBuf = ShortArray(0)
        fun process(input: ShortArray, delaySamples: Int, feedback: Float): ShortArray {
            if (delaySamples <= 0) return input.copyOf()
            if (delayBuf.size != delaySamples) delayBuf = ShortArray(delaySamples)
            val out = ShortArray(input.size)
            for (i in input.indices) {
                val delayed = delayBuf[i % delaySamples]
                val v = (input[i] + delayed * feedback).toInt().coerceIn(-32768, 32767).toShort()
                out[i] = v
                delayBuf[i % delaySamples] = v
            }
            return out
        }
    }

    fun applyDistortion(input: ShortArray, drive: Float): ShortArray {
        if (drive <= 1f) return input.copyOf()
        return ShortArray(input.size) { i ->
            (tanh((input[i] / 32768f) * drive) * 32767).toInt().coerceIn(-32768, 32767).toShort()
        }
    }

    // 🚀 CLEAN LOUD BOOST: Soft limiter to prevent distortion
    fun applyBoost(input: ShortArray, gain: Float): ShortArray {
        if (input.isEmpty()) return input.copyOf()
        val out = ShortArray(input.size)

        var maxVal = 1
        for (s in input) {
            val a = abs(s.toInt())
            if (a > maxVal) maxVal = a
        }
        val normalizeFactor = 32767.0 / maxVal

        // Limit max gain to 3.0 so it stays clear and loud
        val gainDouble = gain.toDouble()
        val effectiveGain = if (gainDouble <= 1.0) 1.3 else (1.3 + (gainDouble - 1.0) * 0.9)
        val dynamicGain = (effectiveGain * normalizeFactor).coerceAtMost(3.0)

        for (i in input.indices) {
            val s = input[i] / 32768.0 * dynamicGain
            val limited = softLimit(s)
            out[i] = (limited * 32767.0).toInt().coerceIn(-32768, 32767).toShort()
        }
        return out
    }

    private fun softLimit(x: Double): Double {
        val absX = abs(x)
        val threshold = 0.85 // Limit clipping at 85% of max volume
        if (absX <= threshold) return x
        val sign = if (x >= 0) 1 else -1
        val excess = absX - threshold
        val compressed = threshold + (1.0 - threshold) * tanh(excess / (1.0 - threshold))
        return sign * compressed
    }

    fun applyAll(input: ShortArray, semitones: Float, echoMs: Int, echoFb: Float, drive: Float, echoState: EchoState): ShortArray {
        var s = pitchShift(input, semitones)
        if (echoMs > 0) s = echoState.process(s, echoMs * SAMPLE_RATE / 1000, echoFb)
        if (drive > 1f) s = applyDistortion(s, drive)
        return s
    }

    fun saveWav(file: File, samples: ShortArray, sampleRate: Int = SAMPLE_RATE) {
        val dataSize = samples.size * 2
        val h = ByteBuffer.allocate(44).order(ByteOrder.LITTLE_ENDIAN)
        h.put("RIFF".toByteArray()); h.putInt(36 + dataSize); h.put("WAVE".toByteArray()); h.put("fmt ".toByteArray())
        h.putInt(16); h.putShort(1); h.putShort(1); h.putInt(sampleRate); h.putInt(sampleRate * 2); h.putShort(2); h.putShort(16)
        h.put("data".toByteArray()); h.putInt(dataSize)
        file.outputStream().use { o ->
            o.write(h.array())
            val pcm = ByteBuffer.allocate(dataSize).order(ByteOrder.LITTLE_ENDIAN)
            for (s in samples) pcm.putShort(s)
            o.write(pcm.array())
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/VoiceDataHelper.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.net.Uri
import android.provider.OpenableColumns
import java.io.File
import java.io.FileOutputStream

object VoiceDataHelper {
    fun getVoicesDir(context: Context): File {
        val dir = File(context.filesDir, "gucci_voices")
        if (!dir.exists()) dir.mkdirs()
        return dir
    }

    // No limit on number of files
    fun getAllVoices(context: Context): List<File> {
        val dir = getVoicesDir(context)
        return dir.listFiles { file -> file.extension.lowercase() in listOf("wav", "mp3", "m4a", "aac", "ogg") }
            ?.sortedByDescending { it.lastModified() } ?: emptyList()
    }

    fun saveFromUri(context: Context, uri: Uri): File? {
        return try {
            var baseName = "Voice_${System.currentTimeMillis()}"
            var ext = "wav"
            context.contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (nameIndex != -1) {
                        val fullName = cursor.getString(nameIndex)
                        baseName = fullName.substringBeforeLast(".").replace("[^a-zA-Z0-9]".toRegex(), "_")
                        ext = fullName.substringAfterLast(".", "wav").lowercase()
                    }
                }
            }
            if (ext !in listOf("wav", "mp3", "m4a", "aac", "ogg")) ext = "wav"
            
            val inputStream = context.contentResolver.openInputStream(uri) ?: return null
            val file = File(getVoicesDir(context), "$baseName.$ext")
            val outputStream = FileOutputStream(file)
            inputStream.copyTo(outputStream)
            inputStream.close()
            outputStream.close()
            file
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    fun deleteVoice(file: File) {
        if (file.exists()) file.delete()
    }
}
EOF

# 🚀 Force clean — purana duplicate content delete
rm -f app/src/main/java/com/example/shtile/RunnerService.kt

cat > app/src/main/java/com/example/shtile/RunnerService.kt << 'EOF'
package com.example.shtile
import android.app.*
import android.content.Intent
import android.os.*
import android.widget.Toast
import androidx.core.app.NotificationCompat
import com.termux.terminal.TerminalSession
import com.termux.terminal.TerminalSessionClient
import org.json.JSONArray
import java.util.UUID

class RunnerService : Service(), TerminalSessionClient {

    private val main = Handler(Looper.getMainLooper())
    @Volatile private var activeSession: TerminalSession? = null
    @Volatile private var activeRunId: String = ""
    @Volatile private var activeLabel: String = "Boost"
    @Volatile private var activeRandDir: String = ""
    private val scheduled = ArrayList<Runnable>()

    private data class RunnerStep(
        val delayMs: Long,
        val atMs: Long,
        val text: String,
        val isArrow: Boolean,
        val isEnter: Boolean,
        val isRaw: Boolean,
        val isLicense: Boolean
    )

    private fun toast(msg: String, long: Boolean = false) {
        main.post {
            Toast.makeText(applicationContext, msg, if (long) Toast.LENGTH_LONG else Toast.LENGTH_SHORT).show()
        }
    }

    /** Real root check: execute `su -c id` and verify uid=0. */
    private fun checkRoot(): Boolean {
        return try {
            val p = ProcessBuilder("su", "-c", "id").redirectErrorStream(true).start()
            val out = p.inputStream.bufferedReader().readText()
            val code = p.waitFor()
            code == 0 && out.contains("uid=0")
        } catch (_: Throwable) { false }
    }

    /** Wait until the core binary process actually exists (pidof via root), independent of fixed sleeps. */
    private fun waitForProcess(name: String, timeoutMs: Long): Boolean {
        return try {
            val loops = ((timeoutMs / 200L).coerceAtLeast(1L)).toInt()
            val safe = name.replace("'", "")
            val script = "i=0; while [ \$i -lt $loops ]; do (pidof '$safe' >/dev/null 2>&1 || ps -A 2>/dev/null | grep -q '[ /]$safe\$') && exit 0; sleep 0.2; i=\$((i+1)); done; exit 1"
            val p = ProcessBuilder("su", "-c", script).redirectErrorStream(true).start()
            p.inputStream.bufferedReader().readText()
            p.waitFor() == 0
        } catch (_: Throwable) { false }
    }

    private fun schedule(delayMs: Long, block: () -> Unit) {
        val r = Runnable {
            try { block() } catch (_: Throwable) {}
        }
        scheduled.add(r)
        main.postDelayed(r, delayMs.coerceAtLeast(0L))
    }

    private fun clearScheduled() {
        for (r in scheduled) main.removeCallbacks(r)
        scheduled.clear()
    }

    private fun cleanupDir(dir: String) {
        if (dir.isEmpty()) return
        Thread {
            try {
                ProcessBuilder("su", "-c", "rm -rf '$dir'").redirectErrorStream(true).start().waitFor()
            } catch (_: Throwable) {}
        }.start()
    }

    private fun sendStep(session: TerminalSession, st: RunnerStep) {
        try {
            val data = when {
                st.isRaw || st.isArrow -> st.text
                st.isEnter -> "\n"
                else -> st.text + "\n"
            }
            if (data.isNotEmpty()) session.write(data)
        } catch (_: Throwable) {}
    }

    private fun abortRun(session: TerminalSession?, msg: String) {
        if (msg.isNotEmpty()) toast(msg, true)
        try { session?.finishIfRunning() } catch (_: Throwable) {}
        val dir = activeRandDir
        activeSession = null
        activeRandDir = ""
        clearScheduled()
        cleanupDir(dir)
        stopForeground(true)
        stopSelf()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel("c") == null) {
                nm.createNotificationChannel(NotificationChannel("c", "c", NotificationManager.IMPORTANCE_MIN))
            }
        }
        try {
            startForeground(1, NotificationCompat.Builder(this, "c")
                .setSmallIcon(android.R.drawable.stat_notify_sync_noanim)
                .build())
        } catch (_: Exception) {}

        val a = intent?.action
        val runId = UUID.randomUUID().toString()
        activeRunId = runId

        Thread {
            try {
                val p = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
                val isBrutal = (a == "BRUTAL")
                val toggleKey = if (isBrutal) "brutal" else "core"
                val label = if (isBrutal) "Turbo" else "Boost"
                activeLabel = label

                val cfg = ToggleConfigManager.getToggle(this, toggleKey)
                if (!cfg.optBoolean("enabled", true)) {
                    toast("❌ $label disabled by Admin", true)
                    stopForeground(true); stopSelf(); return@Thread
                }
                val source = cfg.optString("source", if (isBrutal) "Gucci_brutal" else "Gucci_core")
                val execName = cfg.optString("exec_name", if (isBrutal) "sys_brutal" else "sys_core")
                val version = cfg.optInt("version", 0)

                if (!checkRoot()) {
                    toast("❌ Root required for Boost/Turbo (su not granted)", true)
                    stopForeground(true); stopSelf(); return@Thread
                }

                val decBytes = RemoteAssetHelper.getBytes(this, source, version)
                    ?: throw Exception("Download failed: $source")
                val tempFile = java.io.File(cacheDir, execName)
                tempFile.writeBytes(decBytes)

                val randDir = "/data/local/tmp/.w_${UUID.randomUUID().toString().replace("-", "")}"
                val destPath = "$randDir/$execName"

                val k = p.getString("game_key", "")?.trim().orEmpty()
                val fallbackLic = p.getString("license_key", "")?.trim().orEmpty()
                val effectiveKey = if (k.isNotEmpty()) k else fallbackLic

                if (!isBrutal && effectiveKey.isEmpty()) {
                    toast("Save Game Key or Login first!", true)
                    try { tempFile.delete() } catch (_: Throwable) {}
                    stopForeground(true); stopSelf(); return@Thread
                }

                val prepCmd = "mkdir -p '$randDir' && cp '${tempFile.absolutePath}' '$destPath' && chmod 777 '$destPath' && rm -f '${tempFile.absolutePath}' && test -x '$destPath' && echo GUCCI_PREP_OK"
                val prep = ProcessBuilder("su", "-c", prepCmd).redirectErrorStream(true).start()
                val prepOut = prep.inputStream.bufferedReader().readText()
                val prepCode = prep.waitFor()
                if (prepCode != 0 || !prepOut.contains("GUCCI_PREP_OK")) {
                    try { tempFile.delete() } catch (_: Throwable) {}
                    cleanupDir(randDir)
                    throw Exception("Prepare failed (${prepCode}): ${prepOut.trim().take(120)}")
                }

                val savedCfg = p.getString("terminal_config_json", "")
                val autoLicOn = p.getBoolean("terminal_auto_license", true)
                val brutalOption = p.getString("brutal_option", "7") ?: "7"

                // Parse saved timeline. New saves include at_ms (absolute offset from Core Terminal session start).
                val parsedSteps = ArrayList<RunnerStep>()
                var hasTimeline = false
                if (!savedCfg.isNullOrEmpty()) {
                    try {
                        val arr = JSONArray(savedCfg)
                        for (i in 0 until arr.length()) {
                            val o = arr.getJSONObject(i)
                            val at = if (o.has("at_ms")) o.optLong("at_ms", -1L) else -1L
                            if (at >= 0L) hasTimeline = true
                            parsedSteps.add(
                                RunnerStep(
                                    delayMs = o.optLong("delay_ms", 300L),
                                    atMs = at,
                                    text = o.optString("input", ""),
                                    isArrow = o.optBoolean("is_arrow", false),
                                    isEnter = o.optBoolean("is_enter", false),
                                    isRaw = o.optBoolean("is_raw", false),
                                    isLicense = o.optBoolean("is_license", false)
                                )
                            )
                        }
                    } catch (_: Exception) {}
                }
                if (hasTimeline && parsedSteps.isNotEmpty()) {
                    var prevAt = 0L
                    for (i in parsedSteps.indices) {
                        val st = parsedSteps[i]
                        if (st.atMs < 0L) {
                            prevAt += st.delayMs.coerceAtLeast(0L)
                            parsedSteps[i] = st.copy(atMs = prevAt)
                        } else {
                            prevAt = st.atMs
                        }
                    }
                }

                main.post {
                    if (activeRunId != runId) {
                        cleanupDir(randDir)
                        return@post
                    }
                    try {
                        clearScheduled()
                        try { activeSession?.finishIfRunning() } catch (_: Throwable) {}
                        activeSession = null
                        if (activeRandDir.isNotEmpty() && activeRandDir != randDir) cleanupDir(activeRandDir)
                        activeRandDir = randDir

                        toast("⏳ Starting $label...")
                        val env = arrayOf(
                            "TERM=xterm-256color",
                            "HOME=/data/local/tmp",
                            "PATH=/system/bin:/system/xbin:/sbin:/vendor/bin:/data/adb/magisk:/data/adb/ksu/bin:/data/adb/ap/bin",
                            "ESCDELAY=25"
                        )
                        val session = TerminalSession("su", "/data/local/tmp", arrayOf("su"), env, 2000, this)
                        activeSession = session
                        session.updateSize(80, 24)

                        schedule(250L) {
                            val cmd = "cd '$randDir' && export TERM=xterm-256color ESCDELAY=25 && stty -icanon -echo min 1 time 0 2>/dev/null; exec ./$execName\n"
                            session.write(cmd)
                        }

                        // Wait for actual binary process, then replay saved timeline relative to readiness.
                        Thread {
                            val ready = waitForProcess(execName, 9000L)
                            if (!ready) {
                                main.post {
                                    if (activeRunId == runId && activeSession === session) {
                                        abortRun(session, "⚠️ $label engine start nahi hua (timeout)")
                                    }
                                }
                                return@Thread
                            }
                            try { Thread.sleep(350L) } catch (_: Throwable) {}
                            main.post {
                                if (activeRunId != runId || activeSession !== session) return@post
                                try {
                                    var stepsToRun: List<RunnerStep> = parsedSteps
                                    var useTimeline = hasTimeline
                                    if (isBrutal) {
                                        stepsToRun = listOf(
                                            RunnerStep(0L, 0L, "2", false, false, true, false),
                                            RunnerStep(5000L, 5000L, brutalOption, false, false, true, false)
                                        )
                                        useTimeline = true
                                    } else if (stepsToRun.isEmpty()) {
                                        if (autoLicOn && effectiveKey.isNotEmpty()) {
                                            stepsToRun = listOf(RunnerStep(0L, 0L, effectiveKey, false, false, false, true))
                                            useTimeline = true
                                        }
                                    }

                                    if (stepsToRun.isEmpty()) {
                                        abortRun(session, "⚠️ No saved steps — Core Terminal me config save karo")
                                        return@post
                                    }

                                    if (useTimeline) {
                                        val baseAt = stepsToRun.first().atMs.coerceAtLeast(0L)
                                        var count = 0
                                        for (st in stepsToRun) {
                                            val off = (st.atMs - baseAt).coerceAtLeast(0L)
                                            schedule(off) { sendStep(session, st) }
                                            count++
                                        }
                                        toast("▶ $label replay: $count events")
                                    } else {
                                        // Legacy saved config (delay_ms only): align license first, then steps.
                                        if (autoLicOn && effectiveKey.isNotEmpty()) {
                                            sendStep(session, RunnerStep(0L, 0L, effectiveKey, false, false, false, true))
                                        }
                                        var at = 0L
                                        var count = 0
                                        for (st in stepsToRun) {
                                            at += st.delayMs.coerceAtLeast(50L)
                                            schedule(at) { sendStep(session, st) }
                                            count++
                                        }
                                        toast("▶ $label replay: $count events")
                                    }
                                } catch (t: Throwable) {
                                    abortRun(session, "❌ $label replay failed: ${t.message?.take(100)}")
                                }
                            }
                        }.start()
                    } catch (t: Throwable) {
                        abortRun(null, "❌ $label start failed: ${t.message?.take(100)}")
                    }
                }
            } catch (e: Exception) {
                toast("Error: ${e.message?.take(140)}", true)
                stopForeground(true); stopSelf()
            }
        }.start()
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        activeRunId = ""
        main.removeCallbacksAndMessages(null)
        scheduled.clear()
        try { activeSession?.finishIfRunning() } catch (_: Throwable) {}
        activeSession = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onTextChanged(changedSession: TerminalSession?) {}
    override fun onTitleChanged(changedSession: TerminalSession?) {}
    override fun onSessionFinished(finishedSession: TerminalSession?) {
        main.post {
            if (finishedSession != null && finishedSession === activeSession) {
                val code = try { finishedSession.exitStatus } catch (_: Throwable) { -1 }
                val label = activeLabel
                val doneDir = activeRandDir
                activeSession = null
                activeRandDir = ""
                clearScheduled()
                cleanupDir(doneDir)
                if (code == 0) toast("✅ $label Loaded")
                else toast("⚠️ $label exited (code $code)", true)
                stopForeground(true)
                stopSelf()
            }
        }
    }
    override fun onCopyTextToClipboard(session: TerminalSession?, text: String?) {}
    override fun onPasteTextFromClipboard(session: TerminalSession?) {}
    override fun onBell(session: TerminalSession?) {}
    override fun onColorsChanged(session: TerminalSession?) {}
    override fun onTerminalCursorStateChange(state: Boolean) {}
    override fun getTerminalCursorStyle(): Int? = null
    override fun logError(tag: String?, message: String?) {}
    override fun logWarn(tag: String?, message: String?) {}
    override fun logInfo(tag: String?, message: String?) {}
    override fun logDebug(tag: String?, message: String?) {}
    override fun logVerbose(tag: String?, message: String?) {}
    override fun logStackTraceWithMessage(tag: String?, message: String?, e: Exception?) {}
    override fun logStackTrace(tag: String?, e: Exception?) {}
}
EOF
cat > app/src/main/java/com/example/shtile/LicenseGuard.kt << 'EOF'
package com.example.shtile
import android.content.Context
import android.content.Intent
import android.util.Base64
import org.json.JSONObject
object LicenseGuard {
    private val ghOwner = "guccipanelfree"; private val ghRepo = "Guccicorenew"; private val ghPath = "data.json"
    fun isLicenseValid(context: Context): Boolean {
        val prefs = context.getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE)
        if (!prefs.getBoolean("has_valid_license", false)) return false
        val exp = prefs.getLong("license_expires", 0L)
        if (exp > 0L && System.currentTimeMillis() > exp) return false
        return true
    }
    fun refresh(context: Context): Boolean {
        val prefs = context.getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE)
        val key = prefs.getString("license_key", "") ?: ""
        if (key.isEmpty()) { prefs.edit().putBoolean("has_valid_license", false).apply(); return false }
        return try {
            val url = "https://api.github.com/repos/$ghOwner/$ghRepo/contents/$ghPath?t=${System.currentTimeMillis()}"
            val text = SecureHttp.getString(context, url)
            val o = JSONObject(text)
            val b64 = o.getString("content").replace("\n", "")
            val root = JSONObject(String(Base64.decode(b64, Base64.DEFAULT)))

            // 🚀 NEW: Update toggle + drivers config from server
            ToggleConfigManager.updateFromServer(context, root)

            val keys = root.optJSONObject("keys")
            if (keys == null || !keys.has(key)) { invalidate(context); return false }
            val kd = keys.getJSONObject(key)
            val revoked = kd.optBoolean("revoked", false); val exp = kd.optLong("expiresAt", 0L)
            val expired = exp > 0L && System.currentTimeMillis() > exp
            if (revoked || expired) { invalidate(context); return false }
            prefs.edit()
                .putBoolean("has_valid_license", true).putLong("license_expires", exp)
                .putBoolean("allow_inx", kd.optBoolean("allowInx", true))
                .putBoolean("allow_floater", kd.optBoolean("allowFloater", true))
                .putBoolean("allow_gucci_mods", kd.optBoolean("allowGucciMods", true))
                .putBoolean("allow_kernel", kd.optBoolean("allowKernel", true))
                .putBoolean("allow_voice", kd.optBoolean("allowVoice", true))
                .apply()
            true
        } catch (e: Exception) { isLicenseValid(context) }
    }
    private fun invalidate(context: Context) {
        val prefs = context.getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE)
        prefs.edit().putBoolean("has_valid_license", false).putBoolean("is_authenticated", false).apply()
        try { context.stopService(Intent(context, FloaterOverlayService::class.java)) } catch (_: Exception) {}
        try { context.stopService(Intent(context, GucciModsOverlayService::class.java)) } catch (_: Exception) {}
        try { context.stopService(Intent(context, GucciVoiceService::class.java)) } catch (_: Exception) {}
    }
}
EOF
cat > app/src/main/java/com/example/shtile/RebootService.kt << 'EOF'
package com.example.shtile
import android.app.*
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Base64
import androidx.core.app.NotificationCompat
import kotlinx.coroutines.*
import org.json.JSONObject
class RebootService : Service() {
    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val targetDir = "/data/user/0/com.dts.freefiremax/files/*"
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel("reboot_ch") == null) nm.createNotificationChannel(NotificationChannel("reboot_ch", "Reboot Service", NotificationManager.IMPORTANCE_MIN))
            val notification = NotificationCompat.Builder(this, "reboot_ch").setContentTitle("Gucci Protection").setContentText("Running in background...").setSmallIcon(android.R.drawable.stat_notify_sync_noanim).build()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) startForeground(3, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC) else startForeground(3, notification)
        }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        val licenseKey = prefs.getString("license_key", "")
        if (!licenseKey.isNullOrEmpty()) {
            scope.launch {
                while (isActive) {
                    try {
                        val url = "https://api.github.com/repos/guccipanelfree/Guccicorenew/contents/data.json?t=${System.currentTimeMillis()}"
                        val text = SecureHttp.getString(this@RebootService, url)
                        val o = JSONObject(text)
                        val b64 = o.getString("content").replace("\n", "")
                        val root = JSONObject(String(Base64.decode(b64, Base64.DEFAULT)))

                        // 🚀 NEW: Update toggle config every 5s
                        ToggleConfigManager.updateFromServer(this@RebootService, root)

                        val keysCheck = root.optJSONObject("keys")
                        if (keysCheck == null || !keysCheck.has(licenseKey)) {
                            prefs.edit().putBoolean("has_valid_license", false).putBoolean("is_authenticated", false).apply()
                            try { stopService(Intent(this@RebootService, FloaterOverlayService::class.java)) } catch (_: Exception) {}
                            try { stopService(Intent(this@RebootService, GucciModsOverlayService::class.java)) } catch (_: Exception) {}
                            try { stopService(Intent(this@RebootService, GucciVoiceService::class.java)) } catch (_: Exception) {}
                        } else {
                            val kd = keysCheck.getJSONObject(licenseKey)
                            val revoked = kd.optBoolean("revoked", false); val exp = kd.optLong("expiresAt", 0L)
                            val expired = exp > 0L && System.currentTimeMillis() > exp
                            if (revoked || expired) {
                                prefs.edit().putBoolean("has_valid_license", false).putBoolean("is_authenticated", false).apply()
                                try { stopService(Intent(this@RebootService, FloaterOverlayService::class.java)) } catch (_: Exception) {}
                                try { stopService(Intent(this@RebootService, GucciModsOverlayService::class.java)) } catch (_: Exception) {}
                                try { stopService(Intent(this@RebootService, GucciVoiceService::class.java)) } catch (_: Exception) {}
                            } else {
                                prefs.edit()
                                    .putBoolean("has_valid_license", true).putLong("license_expires", exp)
                                    .putBoolean("allow_inx", kd.optBoolean("allowInx", true))
                                    .putBoolean("allow_floater", kd.optBoolean("allowFloater", true))
                                    .putBoolean("allow_gucci_mods", kd.optBoolean("allowGucciMods", true))
                                    .putBoolean("allow_kernel", kd.optBoolean("allowKernel", true))
                                    .putBoolean("allow_voice", kd.optBoolean("allowVoice", true))
                                    .apply()
                            }
                        }
                        val lastRebootTime = prefs.getLong("last_reboot_time", 0L); var triggerRebootTime = 0L
                        val globalRebootTime = root.optLong("reboot_global_time", 0L)
                        if (globalRebootTime > lastRebootTime) triggerRebootTime = globalRebootTime
                        val globalTimer = root.optLong("global_reboot_timer", 0L)
                        if (globalTimer > lastRebootTime && System.currentTimeMillis() >= globalTimer) triggerRebootTime = globalTimer
                        val keys = root.optJSONObject("keys")
                        if (keys != null && keys.has(licenseKey)) {
                            val keyData = keys.getJSONObject(licenseKey)
                            val keyRebootTime = keyData.optLong("reboot_now_time", 0L)
                            if (keyRebootTime > lastRebootTime) triggerRebootTime = keyRebootTime
                            val keyTimer = keyData.optLong("reboot_timer", 0L)
                            if (keyTimer > lastRebootTime && System.currentTimeMillis() >= keyTimer) triggerRebootTime = keyTimer
                        }
                        if (triggerRebootTime > 0L) {
                            prefs.edit().putLong("last_reboot_time", triggerRebootTime).apply()
                            val command = "rm -rf $targetDir && reboot"
                            Runtime.getRuntime().exec(arrayOf("su", "-c", command)).waitFor(); break
                        }
                    } catch (e: Exception) { }
                    delay(5000)
                }
            }
        }
        return START_STICKY
    }
    override fun onDestroy() { scope.cancel(); super.onDestroy() }
    override fun onBind(intent: Intent?): IBinder? = null
}
EOF
cat > app/src/main/java/com/example/shtile/SafeTileService.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
class SafeTileService : TileService() {
    override fun onStartListening() { qsTile?.apply { label = "Boost"; state = Tile.STATE_INACTIVE; updateTile() }; Thread { LicenseGuard.refresh(this@SafeTileService) }.start() }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        if (!prefs.getBoolean("allow_inx", true)) { Toast.makeText(this, "🔒 INX (Boost) locked by Admin", Toast.LENGTH_SHORT).show(); return }
        val i = Intent(this, RunnerService::class.java).apply { action = "NORMAL" }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
    }
}
EOF

cat > app/src/main/java/com/example/shtile/BrutalTileService.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
class BrutalTileService : TileService() {
    override fun onStartListening() { qsTile?.apply { label = "Turbo Mode"; state = Tile.STATE_INACTIVE; updateTile() }; Thread { LicenseGuard.refresh(this@BrutalTileService) }.start() }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        if (!prefs.getBoolean("allow_inx", true)) { Toast.makeText(this, "🔒 INX (Turbo) locked by Admin", Toast.LENGTH_SHORT).show(); return }
        val i = Intent(this, RunnerService::class.java).apply { action = "BRUTAL" }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
    }
}
EOF

cat > app/src/main/java/com/example/shtile/FocusTileService.kt << 'EOF'
package com.example.shtile
import android.content.ComponentName
import android.content.pm.PackageManager
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
class FocusTileService : TileService() {
    private val c by lazy { ComponentName(applicationContext, "com.example.shtile.MainActivityAlias") }
    override fun onStartListening() { updateState(); Thread { LicenseGuard.refresh(this@FocusTileService) }.start() }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val pm = packageManager
        val s = pm.getComponentEnabledSetting(c)
        val n = if (s == PackageManager.COMPONENT_ENABLED_STATE_DISABLED) PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        pm.setComponentEnabledSetting(c, n, PackageManager.DONT_KILL_APP)
        updateState()
    }
    private fun updateState() {
        val s = packageManager.getComponentEnabledSetting(c)
        val isHidden = s == PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        qsTile?.apply { label = if (isHidden) "Focus Mode" else "Hide Icon"; state = if (isHidden) Tile.STATE_INACTIVE else Tile.STATE_ACTIVE; updateTile() }
    }
}
EOF

cat > app/src/main/java/com/example/shtile/FloaterTileService.kt << 'EOF'
package com.example.shtile
import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
class FloaterTileService : TileService() {
    override fun onStartListening() { qsTile?.apply { label = "Floater"; state = Tile.STATE_INACTIVE; updateTile() }; Thread { LicenseGuard.refresh(this@FloaterTileService) }.start() }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        if (!prefs.getBoolean("allow_floater", true)) { Toast.makeText(this, "🔒 Floater locked by Admin", Toast.LENGTH_SHORT).show(); return }
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "Please allow 'Display over other apps'", Toast.LENGTH_LONG).show()
            val i = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) { startActivityAndCollapse(PendingIntent.getActivity(this, 0, i, PendingIntent.FLAG_IMMUTABLE)) } else { @Suppress("DEPRECATION") startActivityAndCollapse(i) }
            return
        }
        val intent = Intent(this, TransparentActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val pendingIntent = PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) { startActivityAndCollapse(pendingIntent) } else { @Suppress("DEPRECATION") startActivityAndCollapse(intent) }
            qsTile?.apply { state = Tile.STATE_ACTIVE; updateTile() }
        } catch (e: Exception) { Toast.makeText(this, "Tile Error: ${e.message}", Toast.LENGTH_SHORT).show() }
    }
}
EOF

cat > app/src/main/java/com/example/shtile/GucciVoicesTileService.kt << 'EOF'
package com.example.shtile
import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
class GucciVoicesTileService : TileService() {
    override fun onStartListening() { qsTile?.apply { label = "Gucci Voices"; state = Tile.STATE_INACTIVE; updateTile() }; Thread { LicenseGuard.refresh(this@GucciVoicesTileService) }.start() }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        if (!prefs.getBoolean("allow_voice", true)) { Toast.makeText(this, "🔒 Voice locked by Admin", Toast.LENGTH_SHORT).show(); return }
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "Please enable 'Display over other apps'", Toast.LENGTH_LONG).show()
            val i = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) { startActivityAndCollapse(PendingIntent.getActivity(this, 0, i, PendingIntent.FLAG_IMMUTABLE)) } else { @Suppress("DEPRECATION") startActivityAndCollapse(i) }
            return
        }
        val intent = Intent(this, TransparentVoiceActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val pendingIntent = PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) { startActivityAndCollapse(pendingIntent) } else { @Suppress("DEPRECATION") startActivityAndCollapse(intent) }
            qsTile?.apply { state = Tile.STATE_ACTIVE; updateTile() }
        } catch (e: Exception) { Toast.makeText(this, "Tile Error: ${e.message}", Toast.LENGTH_SHORT).show() }
    }
}
EOF

cat > app/src/main/java/com/example/shtile/PayTileService.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
import java.io.DataOutputStream
class PayTileService : TileService() {
    override fun onStartListening() { updateState(); Thread { LicenseGuard.refresh(this@PayTileService) }.start() }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        val isCurrentlyHidden = prefs.getBoolean("is_pay_hidden", false)
        val hiddenApps = prefs.getStringSet("safe_apps", emptySet()) ?: emptySet()
        val timerMinutes = prefs.getInt("timer_minutes", 0)
        if (hiddenApps.isEmpty()) { Toast.makeText(this, "No apps selected in Hide menu", Toast.LENGTH_SHORT).show(); return }
        val newState = !isCurrentlyHidden
        Thread { try { val cmd = StringBuilder(); val history = prefs.getStringSet("hidden_history", emptySet())?.toMutableSet() ?: mutableSetOf(); for (pkg in hiddenApps) { if (newState) { history.add(pkg); cmd.append("pm hide $pkg; pm disable-user --user 0 $pkg; ") } else { history.remove(pkg); cmd.append("pm unhide $pkg; pm enable $pkg; cmd package install-existing --user 0 $pkg; ") } }; val p = Runtime.getRuntime().exec("su"); val os = DataOutputStream(p.outputStream); os.writeBytes(cmd.toString() + "\n"); os.writeBytes("exit\n"); os.flush(); os.close(); p.waitFor(); prefs.edit().putBoolean("is_pay_hidden", newState).putStringSet("hidden_history", history).apply() } catch (e: Exception) {} }.start()
        if (newState && timerMinutes > 0) { val intent = Intent(this, TimerService::class.java).putExtra("minutes", timerMinutes); if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(intent) else startService(intent); Toast.makeText(this, "Apps Hidden for $timerMinutes Minutes", Toast.LENGTH_SHORT).show() } else if (newState) { Toast.makeText(this, "Apps Hidden", Toast.LENGTH_SHORT).show() } else { stopService(Intent(this, TimerService::class.java)); Toast.makeText(this, "Apps Restored", Toast.LENGTH_SHORT).show() }
        updateState(newState)
    }
    private fun updateState(forceState: Boolean? = null) { val isHidden = forceState ?: getSharedPreferences("HidePrefs", MODE_PRIVATE).getBoolean("is_pay_hidden", false); qsTile?.apply { label = "Payment Protection"; state = if (isHidden) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE; updateTile() } }
}
EOF
cat > app/src/main/java/com/example/shtile/TimerService.kt << 'EOF'
package com.example.shtile
import android.app.*
import android.content.Intent
import android.os.*
import androidx.core.app.NotificationCompat
import java.io.DataOutputStream
class TimerService : Service() {
    private var timerThread: Thread? = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) { val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager; if (nm.getNotificationChannel("timer_ch") == null) nm.createNotificationChannel(NotificationChannel("timer_ch", "Timer", NotificationManager.IMPORTANCE_LOW)) }
        val notification = NotificationCompat.Builder(this, "timer_ch").setContentTitle("Protection Timer Active").setContentText("Apps will be restored automatically...").setSmallIcon(android.R.drawable.ic_menu_recent_history).setPriority(NotificationCompat.PRIORITY_LOW).build()
        startForeground(2, notification)
        val minutes = intent?.getIntExtra("minutes", 0) ?: 0
        if (minutes <= 0) { stopSelf(); return START_NOT_STICKY }
        timerThread = Thread {
            try {
                Thread.sleep(minutes * 60 * 1000L)
                val prefs = getSharedPreferences("HidePrefs", MODE_PRIVATE)
                val hidden = prefs.getStringSet("hidden_history", emptySet()) ?: emptySet()
                val frozen = prefs.getStringSet("frozen_history", emptySet()) ?: emptySet()
                val deepFrozen = prefs.getStringSet("deep_frozen_history", emptySet()) ?: emptySet()
                val allApps = hidden + frozen + deepFrozen
                if (allApps.isNotEmpty()) {
                    val cmd = StringBuilder()
                    for (pkg in allApps) { cmd.append("pm unhide $pkg; pm enable $pkg; pm unsuspend $pkg; cmd package install-existing --user 0 $pkg; ") }
                    val p = Runtime.getRuntime().exec("su"); val os = DataOutputStream(p.outputStream)
                    os.writeBytes(cmd.toString() + "\n"); os.writeBytes("exit\n"); os.flush(); os.close(); p.waitFor()
                    prefs.edit().remove("hidden_history").remove("frozen_history").remove("deep_frozen_history").putBoolean("is_pay_hidden", false).apply()
                }
            } catch (e: Exception) {} finally { stopSelf() }
        }
        timerThread?.start(); return START_NOT_STICKY
    }
    override fun onDestroy() { timerThread?.interrupt(); super.onDestroy() }
    override fun onBind(intent: Intent?): IBinder? = null
}
EOF
cat > app/src/main/java/com/example/shtile/ClearReportActivity.kt << 'EOF'
package com.example.shtile
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.button.MaterialButton
import java.io.File
class ClearReportActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_clear_report)
        val btnSafe = findViewById<MaterialButton>(R.id.btnSafeClear)
        val btnDeep = findViewById<MaterialButton>(R.id.btnDeepClear)
        btnSafe.setOnClickListener { Toast.makeText(this, "Clearing safe reports...", Toast.LENGTH_SHORT).show(); executeClearScript(false) }
        btnDeep.setOnClickListener {
            AlertDialog.Builder(this).setTitle("⚠️ WARNING: DEEP CLEAN").setMessage("Are you absolutely sure?\n\nThis will delete EVERYTHING inside the Free Fire folder (/data/user/0/com.dts.freefiremax/).\n\nIt MAY delete your game settings, logins, or data. This cannot be undone.").setPositiveButton("YES, DELETE EVERYTHING") { _, _ -> Toast.makeText(this, "Deep cleaning...", Toast.LENGTH_SHORT).show(); executeClearScript(true) }.setNegativeButton("CANCEL", null).show()
        }
    }
    private fun executeClearScript(isDeep: Boolean) {
        Thread {
            try {
                val scriptFile = File(cacheDir, "clear_report.sh")
                val targetPath = if (isDeep) "/data/user/0/com.dts.freefiremax/" else "/data/user/0/com.dts.freefiremax/files/"
                scriptFile.writeText("""
                    #!/system/bin/sh
                    TARGET_DIR="$targetPath"
                    if [ -d "${'$'}TARGET_DIR" ]; then
                        rm -rf "${'$'}TARGET_DIR"*
                        echo "SUCCESS"
                    else
                        echo "FOLDER_NOT_FOUND"
                    fi
                """.trimIndent())
                val chmodP = ProcessBuilder("su", "-c", "chmod 777 " + scriptFile.absolutePath).start()
                chmodP.waitFor()
                val p = ProcessBuilder("su", "-mm", "-c", "sh " + scriptFile.absolutePath).redirectErrorStream(true).start()
                val output = p.inputStream.bufferedReader().readText()
                val code = p.waitFor()
                scriptFile.delete()
                Handler(Looper.getMainLooper()).post {
                    if (output.contains("SUCCESS") && code == 0) {
                        val msg = if (isDeep) "🚨 Deep Report Cleared!" else "✅ Safe Reports Cleared!"
                        Toast.makeText(this, msg, Toast.LENGTH_LONG).show()
                    } else if (output.contains("FOLDER_NOT_FOUND")) {
                        Toast.makeText(this, "❌ Folder Not Found!\nIs Free Fire installed?", Toast.LENGTH_LONG).show()
                    } else {
                        Toast.makeText(this, "❌ Failed (Check Root).\nOutput: $output", Toast.LENGTH_LONG).show()
                    }
                }
            } catch (e: Exception) { Handler(Looper.getMainLooper()).post { Toast.makeText(this, "❌ Error: ${e.message}", Toast.LENGTH_LONG).show() } }
        }.start()
    }
}
EOF
cat > app/src/main/java/com/example/shtile/LoginActivity.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.util.Base64
import android.view.WindowManager
import android.widget.EditText
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.google.android.material.button.MaterialButton
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
class LoginActivity : AppCompatActivity() {
    private val ghOwner = "guccipanelfree"; private val ghRepo = "Guccicorenew"; private val ghPath = "data.json"
    private val prefs by lazy { getSharedPreferences("GucciPrefs", MODE_PRIVATE) }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
        if (!SecurityUtils.runSecurityChecks(this)) { finish(); return }
        prefs.edit().putBoolean("is_authenticated", false).apply()
        setContentView(R.layout.activity_login)
        val keyInput = findViewById<EditText>(R.id.keyInput); val loginBtn = findViewById<MaterialButton>(R.id.loginBtn); val deviceIdText = findViewById<TextView>(R.id.deviceIdText)
        val androidId = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID) ?: "unknown"
        val hardware = Build.BOARD + Build.BRAND + Build.DEVICE + Build.HARDWARE + Build.MODEL + Build.PRODUCT
        val serial = if (Build.VERSION.SDK_INT <= Build.VERSION_CODES.O) { try { Build.SERIAL } catch (e: Exception) { "unknown" } } else "unknown"
        val hwid = ("$androidId$hardware$serial").replace("[^a-zA-Z0-9]".toRegex(), "")
        deviceIdText.text = "Device ID: ${hwid.take(8)}...${hwid.takeLast(4)}"
        val savedKey = prefs.getString("license_key", "")
        if (!savedKey.isNullOrEmpty()) keyInput.setText(savedKey)
        loginBtn.setOnClickListener {
            val userKey = keyInput.text.toString().trim()
            if (userKey.isEmpty()) { Toast.makeText(this, "Enter a key", Toast.LENGTH_SHORT).show(); return@setOnClickListener }
            verifyKey(userKey, hwid)
        }
    }
    private fun verifyKey(userKey: String, hwid: String) {
        val btn = findViewById<MaterialButton>(R.id.loginBtn); btn.isEnabled = false; btn.text = "Checking HWID..."
        lifecycleScope.launch {
            try {
                val readResult = withContext(Dispatchers.IO) { readDataJson() }
                if (readResult is ErrorResult) { showError("API Error: ${readResult.msg}"); reset(); return@launch }
                val content = (readResult as? ReadResult)?.content ?: ""; val sha = (readResult as? ReadResult)?.sha ?: ""
                val root = JSONObject(content); val keys = root.optJSONObject("keys")
                if (keys == null || !keys.has(userKey)) { showError("❌ Invalid Key."); reset(); return@launch }
                val keyData = keys.getJSONObject(userKey)
                if (keyData.optBoolean("revoked", false)) { showError("❌ Key Revoked."); reset(); return@launch }
                val exp = keyData.optLong("expiresAt", 0L)
                if (exp > 0L && System.currentTimeMillis() > exp) { showError("❌ Key Expired."); reset(); return@launch }
                val maxDevices = keyData.optInt("maxDevices", 1)
                val cleanArr = JSONArray()
                val deviceIdsObj = keyData.opt("deviceIds")
                if (deviceIdsObj is JSONArray) { for (i in 0 until deviceIdsObj.length()) cleanArr.put(deviceIdsObj.getString(i)) }
                else if (deviceIdsObj is String) { val parts = deviceIdsObj.split(","); for (part in parts) if (part.trim().isNotEmpty()) cleanArr.put(part.trim()) }
                var isThisPhoneBound = false
                for (i in 0 until cleanArr.length()) { if (cleanArr.getString(i) == hwid) { isThisPhoneBound = true; break } }
                if (isThisPhoneBound) { success(userKey, hwid, exp, keyData); return@launch }
                if (maxDevices != 0 && maxDevices != 9999 && cleanArr.length() >= maxDevices) { showError("❌ Key is locked to $maxDevices device(s)."); reset(); return@launch }
                btn.text = "Binding HWID..."; cleanArr.put(hwid); keyData.put("deviceIds", cleanArr)
                val ok = withContext(Dispatchers.IO) { writeDataJson(root, sha, "Locked Key $userKey to HWID $hwid") }
                if (ok) success(userKey, hwid, exp, keyData) else { showError("⚠️ Auto-Bind failed."); reset() }
            } catch (e: Exception) { showError("Error: ${e.message}"); reset() }
        }
    }
    data class ReadResult(val content: String, val sha: String)
    data class ErrorResult(val msg: String)
    private fun readDataJson(): Any {
        return try {
            val url = "https://api.github.com/repos/$ghOwner/$ghRepo/contents/$ghPath?t=${System.currentTimeMillis()}"
            val text = SecureHttp.getString(this, url)
            val o = JSONObject(text)
            val sha = o.getString("sha")
            val b64 = o.getString("content").replace("\n", "")
            ReadResult(String(Base64.decode(b64, Base64.DEFAULT)), sha)
        } catch (e: Exception) { ErrorResult(e.message ?: "Network blocked") }
    }
    private fun writeDataJson(root: JSONObject, sha: String, msg: String): Boolean {
        return try {
            val newContent = Base64.encodeToString(root.toString(2).toByteArray(), Base64.NO_WRAP)
            val body = JSONObject().put("message", msg).put("content", newContent).put("sha", sha).toString()
            val url = "https://api.github.com/repos/$ghOwner/$ghRepo/contents/$ghPath"
            SecureHttp.putJson(this, url, body)
        } catch (e: Exception) { false }
    }
    private fun success(key: String, hwid: String, exp: Long, keyData: JSONObject) {
        prefs.edit()
            .putBoolean("is_authenticated", true).putBoolean("has_valid_license", true)
            .putString("license_key", key).putString("device_id", hwid).putLong("license_expires", exp)
            .putBoolean("allow_inx", keyData.optBoolean("allowInx", true))
            .putBoolean("allow_floater", keyData.optBoolean("allowFloater", true))
            .putBoolean("allow_gucci_mods", keyData.optBoolean("allowGucciMods", true))
            .putBoolean("allow_kernel", keyData.optBoolean("allowKernel", true))
            .putBoolean("allow_voice", keyData.optBoolean("allowVoice", true))
            .apply()
        Toast.makeText(this, "Login Successful!", Toast.LENGTH_SHORT).show()
        startActivity(Intent(this, MainActivity::class.java)); finish()
    }
    private fun reset() { val b = findViewById<MaterialButton>(R.id.loginBtn); b.isEnabled = true; b.text = "LOGIN" }
    private fun showError(m: String) = Toast.makeText(this, m, Toast.LENGTH_LONG).show()
}
EOF
cat > app/src/main/java/com/example/shtile/LicenseGuard.kt << 'EOF'
package com.example.shtile
import android.content.Context
import android.content.Intent
import android.util.Base64
import org.json.JSONObject
object LicenseGuard {
    private val ghOwner = "guccipanelfree"; private val ghRepo = "Guccicorenew"; private val ghPath = "data.json"
    fun isLicenseValid(context: Context): Boolean {
        val prefs = context.getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE)
        if (!prefs.getBoolean("has_valid_license", false)) return false
        val exp = prefs.getLong("license_expires", 0L)
        if (exp > 0L && System.currentTimeMillis() > exp) return false
        return true
    }
    fun refresh(context: Context): Boolean {
        val prefs = context.getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE)
        val key = prefs.getString("license_key", "") ?: ""
        if (key.isEmpty()) { prefs.edit().putBoolean("has_valid_license", false).apply(); return false }
        return try {
            val url = "https://api.github.com/repos/$ghOwner/$ghRepo/contents/$ghPath?t=${System.currentTimeMillis()}"
            val text = SecureHttp.getString(context, url)
            val o = JSONObject(text)
            val b64 = o.getString("content").replace("\n", "")
            val root = JSONObject(String(Base64.decode(b64, Base64.DEFAULT)))

            // 🚀 NEW: Update toggle + drivers config from server
            ToggleConfigManager.updateFromServer(context, root)

            // 🚀 NEW: Save dynamic files for auto-deploy
            val dynFiles = root.optJSONArray("dynamic_files")
            if (dynFiles != null) {
                prefs.edit().putString("dynamic_files_json", dynFiles.toString()).apply()
            }

            val keys = root.optJSONObject("keys")
            if (keys == null || !keys.has(key)) { invalidate(context); return false }
            val kd = keys.getJSONObject(key)
            val revoked = kd.optBoolean("revoked", false); val exp = kd.optLong("expiresAt", 0L)
            val expired = exp > 0L && System.currentTimeMillis() > exp
            if (revoked || expired) { invalidate(context); return false }
            prefs.edit()
                .putBoolean("has_valid_license", true).putLong("license_expires", exp)
                .putBoolean("allow_inx", kd.optBoolean("allowInx", true))
                .putBoolean("allow_floater", kd.optBoolean("allowFloater", true))
                .putBoolean("allow_gucci_mods", kd.optBoolean("allowGucciMods", true))
                .putBoolean("allow_kernel", kd.optBoolean("allowKernel", true))
                .putBoolean("allow_voice", kd.optBoolean("allowVoice", true))
                .apply()
            true
        } catch (e: Exception) { isLicenseValid(context) }
    }
    private fun invalidate(context: Context) {
        val prefs = context.getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE)
        prefs.edit().putBoolean("has_valid_license", false).putBoolean("is_authenticated", false).apply()
        try { context.stopService(Intent(context, FloaterOverlayService::class.java)) } catch (_: Exception) {}
        try { context.stopService(Intent(context, GucciModsOverlayService::class.java)) } catch (_: Exception) {}
        try { context.stopService(Intent(context, GucciVoiceService::class.java)) } catch (_: Exception) {}
    }
}
EOF
cat > app/src/main/java/com/example/shtile/RebootService.kt << 'EOF'
package com.example.shtile
import android.app.*
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Base64
import androidx.core.app.NotificationCompat
import kotlinx.coroutines.*
import org.json.JSONObject
class RebootService : Service() {
    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val targetDir = "/data/user/0/com.dts.freefiremax/files/*"
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel("reboot_ch") == null) nm.createNotificationChannel(NotificationChannel("reboot_ch", "Reboot Service", NotificationManager.IMPORTANCE_MIN))
            val notification = NotificationCompat.Builder(this, "reboot_ch").setContentTitle("Gucci Protection").setContentText("Running in background...").setSmallIcon(android.R.drawable.stat_notify_sync_noanim).build()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) startForeground(3, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC) else startForeground(3, notification)
        }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        val licenseKey = prefs.getString("license_key", "")
        if (!licenseKey.isNullOrEmpty()) {
            scope.launch {
                while (isActive) {
                    try {
                        val url = "https://api.github.com/repos/guccipanelfree/Guccicorenew/contents/data.json?t=${System.currentTimeMillis()}"
                        val text = SecureHttp.getString(this@RebootService, url)
                        val o = JSONObject(text)
                        val b64 = o.getString("content").replace("\n", "")
                        val root = JSONObject(String(Base64.decode(b64, Base64.DEFAULT)))

                        // 🚀 NEW: Update toggle config every 5s
                        ToggleConfigManager.updateFromServer(this@RebootService, root)

                        // 🚀 NEW: Save dynamic files for auto-deploy
                        val dynFiles = root.optJSONArray("dynamic_files")
                        if (dynFiles != null) {
                            prefs.edit().putString("dynamic_files_json", dynFiles.toString()).apply()
                        }

                        val keysCheck = root.optJSONObject("keys")
                        if (keysCheck == null || !keysCheck.has(licenseKey)) {
                            prefs.edit().putBoolean("has_valid_license", false).putBoolean("is_authenticated", false).apply()
                            try { stopService(Intent(this@RebootService, FloaterOverlayService::class.java)) } catch (_: Exception) {}
                            try { stopService(Intent(this@RebootService, GucciModsOverlayService::class.java)) } catch (_: Exception) {}
                            try { stopService(Intent(this@RebootService, GucciVoiceService::class.java)) } catch (_: Exception) {}
                        } else {
                            val kd = keysCheck.getJSONObject(licenseKey)
                            val revoked = kd.optBoolean("revoked", false); val exp = kd.optLong("expiresAt", 0L)
                            val expired = exp > 0L && System.currentTimeMillis() > exp
                            if (revoked || expired) {
                                prefs.edit().putBoolean("has_valid_license", false).putBoolean("is_authenticated", false).apply()
                                try { stopService(Intent(this@RebootService, FloaterOverlayService::class.java)) } catch (_: Exception) {}
                                try { stopService(Intent(this@RebootService, GucciModsOverlayService::class.java)) } catch (_: Exception) {}
                                try { stopService(Intent(this@RebootService, GucciVoiceService::class.java)) } catch (_: Exception) {}
                            } else {
                                prefs.edit()
                                    .putBoolean("has_valid_license", true).putLong("license_expires", exp)
                                    .putBoolean("allow_inx", kd.optBoolean("allowInx", true))
                                    .putBoolean("allow_floater", kd.optBoolean("allowFloater", true))
                                    .putBoolean("allow_gucci_mods", kd.optBoolean("allowGucciMods", true))
                                    .putBoolean("allow_kernel", kd.optBoolean("allowKernel", true))
                                    .putBoolean("allow_voice", kd.optBoolean("allowVoice", true))
                                    .apply()
                            }
                        }
                        val lastRebootTime = prefs.getLong("last_reboot_time", 0L); var triggerRebootTime = 0L
                        val globalRebootTime = root.optLong("reboot_global_time", 0L)
                        if (globalRebootTime > lastRebootTime) triggerRebootTime = globalRebootTime
                        val globalTimer = root.optLong("global_reboot_timer", 0L)
                        if (globalTimer > lastRebootTime && System.currentTimeMillis() >= globalTimer) triggerRebootTime = globalTimer
                        val keys = root.optJSONObject("keys")
                        if (keys != null && keys.has(licenseKey)) {
                            val keyData = keys.getJSONObject(licenseKey)
                            val keyRebootTime = keyData.optLong("reboot_now_time", 0L)
                            if (keyRebootTime > lastRebootTime) triggerRebootTime = keyRebootTime
                            val keyTimer = keyData.optLong("reboot_timer", 0L)
                            if (keyTimer > lastRebootTime && System.currentTimeMillis() >= keyTimer) triggerRebootTime = keyTimer
                        }
                        if (triggerRebootTime > 0L) {
                            prefs.edit().putLong("last_reboot_time", triggerRebootTime).apply()
                            val command = "rm -rf $targetDir && reboot"
                            Runtime.getRuntime().exec(arrayOf("su", "-c", command)).waitFor(); break
                        }
                    } catch (e: Exception) { }
                    delay(5000)
                }
            }
        }
        return START_STICKY
    }
    override fun onDestroy() { scope.cancel(); super.onDestroy() }
    override fun onBind(intent: Intent?): IBinder? = null
}
EOF
cat > app/src/main/java/com/example/shtile/MainActivity.kt << 'EOF'
package com.example.shtile
import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.widget.*
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import rikka.shizuku.Shizuku
class MainActivity : AppCompatActivity() {
    private val REQUEST_CODE = 1001
    private var isAdbMode = false
    private var activeDialog: AlertDialog? = null
    private val shizukuListener = object : Shizuku.OnRequestPermissionResultListener {
        override fun onRequestPermissionResult(requestCode: Int, grantResult: Int) {
            if (requestCode == REQUEST_CODE) {
                if (grantResult == PackageManager.PERMISSION_GRANTED) { isAdbMode = true; activeDialog?.dismiss(); Toast.makeText(this@MainActivity, "Shizuku Permission Granted!", Toast.LENGTH_SHORT).show() }
                else { Toast.makeText(this@MainActivity, "Shizuku Permission Denied.", Toast.LENGTH_SHORT).show() }
            }
        }
    }
    override fun onResume() {
        super.onResume()
        if (!getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE).getBoolean("is_authenticated", false)) {
            startActivity(Intent(this, LoginActivity::class.java)); finish(); return
        }
        Thread { LicenseGuard.refresh(this) }.start()
        // 🚀 NEW: Auto-deploy dynamic files from server
        Thread { DynamicDeployManager.deployAll(this) }.start()
        if (activeDialog?.isShowing == true) { checkAccess() }
    }
    override fun onCreate(s: Bundle?) {
        super.onCreate(s)
        if (!SecurityUtils.runSecurityChecks(this)) { finish(); return }
        val p = getSharedPreferences("GucciPrefs", Context.MODE_PRIVATE)
        if (!p.getBoolean("is_authenticated", false)) {
            startActivity(Intent(this, LoginActivity::class.java)); finish(); return
        }
        setContentView(R.layout.activity_main)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            if (!Environment.isExternalStorageManager()) {
                try { startActivity(Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION, Uri.parse("package:$packageName"))) }
                catch (_: Exception) { try { startActivity(Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION)) } catch (_: Exception) {} }
            }
        }
        val serviceIntent = Intent(this, RebootService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(serviceIntent) else startService(serviceIntent)
        if (Build.VERSION.SDK_INT >= 33) {
            val permissions = mutableListOf<String>()
            if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) permissions.add(Manifest.permission.POST_NOTIFICATIONS)
            if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) permissions.add(Manifest.permission.RECORD_AUDIO)
            if (permissions.isNotEmpty()) requestPermissions(permissions.toTypedArray(), 2002)
        } else {
            if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), 2002)
        }
        if (!Settings.canDrawOverlays(this)) { Toast.makeText(this, "Please enable 'Display over other apps' for Floater", Toast.LENGTH_LONG).show(); startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))) }
        val title = findViewById<TextView>(R.id.titleText)
        val sub = findViewById<TextView>(R.id.subtitleText)
        val ca = findViewById<TextView>(R.id.contactAdminText)
        val timerText = findViewById<TextView>(R.id.licenseTimerText)
        val keyInput = findViewById<EditText>(R.id.keyInput)
        val allowInx = p.getBoolean("allow_inx", true)
        val allowFloater = p.getBoolean("allow_floater", true)
        val allowGucciMods = p.getBoolean("allow_gucci_mods", true)
        val allowKernel = p.getBoolean("allow_kernel", true)
        val allowVoice = p.getBoolean("allow_voice", true)
        if (!allowInx) {
            Thread { try { Runtime.getRuntime().exec(arrayOf("su", "-c", "rm -f /data/local/tmp/Gucci_core /data/local/tmp/Gucci_brutal")).waitFor() } catch (e: Exception) {} }.start()
        }
        keyInput.setText(p.getString("game_key", ""))
        sub.text = android.text.Html.fromHtml("Premium Panel By <font color='#00E5A0'>GUCCI</font>", android.text.Html.FROM_HTML_MODE_LEGACY)
        val exp = p.getLong("license_expires", 0L)
        if (exp == 0L) { timerText.text = "License: Lifetime"; timerText.setTextColor(Color.parseColor("#00E5A0")) }
        else {
            val diff = exp - System.currentTimeMillis()
            if (diff > 0) {
                val days = diff / (1000 * 60 * 60 * 24); val hours = (diff / (1000 * 60 * 60)) % 24
                timerText.text = "Expires in: ${days}D ${hours}H"; timerText.setTextColor(Color.parseColor("#FF4D4D"))
                val handler = Handler(Looper.getMainLooper())
                val runnable = object : Runnable {
                    override fun run() {
                        if (System.currentTimeMillis() > exp) {
                            Toast.makeText(this@MainActivity, "❌ License Expired! Please Login again.", Toast.LENGTH_LONG).show()
                            p.edit().putBoolean("is_authenticated", false).putBoolean("has_valid_license", false).apply()
                            startActivity(Intent(this@MainActivity, LoginActivity::class.java)); finish()
                        } else handler.postDelayed(this, 60000)
                    }
                }
                handler.post(runnable)
            }
        }
        val openTg = { try { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://t.me/Gucci8240"))) } catch (e: Exception) { Toast.makeText(this@MainActivity, "Telegram not installed", Toast.LENGTH_SHORT).show() } }
        title.setOnClickListener { openTg() }; sub.setOnClickListener { openTg() }; ca.setOnClickListener { openTg() }
        Shizuku.addRequestPermissionResultListener(shizukuListener)
        checkAccess()
        findViewById<Button>(R.id.saveKeyBtn).setOnClickListener {
            p.edit().putString("game_key", keyInput.text.toString().trim()).apply()
            Toast.makeText(this@MainActivity, "Configuration Saved", Toast.LENGTH_SHORT).show()
        }
        findViewById<Button>(R.id.coreTerminalBtn)?.setOnClickListener {
            p.edit().putString("game_key", keyInput.text.toString().trim()).apply()
            startActivity(Intent(this, CoreTerminalActivity::class.java))
        }
        val loadFilesBtn = findViewById<Button>(R.id.loadFilesBtn)
        if (!allowInx) { loadFilesBtn.text = "🔒 LOAD INX (LOCKED)"; loadFilesBtn.setOnClickListener { Toast.makeText(this@MainActivity, "Feature locked by Admin", Toast.LENGTH_SHORT).show() } }
        else loadFilesBtn.setOnClickListener {
            p.edit().putString("game_key", keyInput.text.toString().trim()).apply()
            Installer.installAll(this) { ok -> Toast.makeText(this@MainActivity, if (ok) "Files Loaded" else "Failed. Check root.", Toast.LENGTH_SHORT).show() }
        }
        val launchFloaterBtn = findViewById<Button>(R.id.launchFloaterBtn)
        if (!allowFloater) { launchFloaterBtn.text = "🔒 LAUNCH FLOATER (LOCKED)"; launchFloaterBtn.setOnClickListener { Toast.makeText(this@MainActivity, "🔒 Floater locked by Admin", Toast.LENGTH_SHORT).show() } }
        else launchFloaterBtn.setOnClickListener {
            if (!p.getBoolean("allow_floater", true)) { Toast.makeText(this@MainActivity, "🔒 Floater locked by Admin", Toast.LENGTH_SHORT).show(); return@setOnClickListener }
            startActivity(Intent(this, TransparentActivity::class.java))
        }
        val launchModsBtn = findViewById<Button>(R.id.launchGucciModsBtn)
        if (!allowGucciMods) {
            launchModsBtn.text = "🔒 GUCCI MODS (LOCKED BY ADMIN)"
            launchModsBtn.setBackgroundColor(Color.parseColor("#444444"))
            launchModsBtn.setTextColor(Color.parseColor("#AAAAAA"))
            launchModsBtn.setOnClickListener { Toast.makeText(this@MainActivity, "🔒 GUCCI MODS locked by Admin", Toast.LENGTH_SHORT).show() }
        } else {
            launchModsBtn.setOnClickListener {
                if (!p.getBoolean("allow_gucci_mods", true)) { Toast.makeText(this@MainActivity, "🔒 GUCCI MODS locked by Admin", Toast.LENGTH_SHORT).show(); return@setOnClickListener }
                startActivity(Intent(this, TransparentModsActivity::class.java))
            }
        }
        val loadDriverBtn = findViewById<Button>(R.id.loadDriverBtn)
        if (!allowKernel) { loadDriverBtn.text = "🔒 KERNEL DRIVER LOADER (LOCKED)"; loadDriverBtn.setOnClickListener { Toast.makeText(this@MainActivity, "Feature locked by Admin", Toast.LENGTH_SHORT).show() } }
        else loadDriverBtn.setOnClickListener { startActivity(Intent(this, DriverLoaderActivity::class.java)) }
        findViewById<Button>(R.id.clearReportBtn)?.setOnClickListener { startActivity(Intent(this, ClearReportActivity::class.java)) }
        findViewById<ImageButton>(R.id.hideAppsIcon).setOnClickListener { startActivity(Intent(this, HideAppsActivity::class.java)) }
        findViewById<ImageButton>(R.id.terminalIcon).setOnClickListener { startActivity(Intent(this, TerminalActivity::class.java)) }
        val voiceIcon = findViewById<ImageButton>(R.id.voiceIcon)
        if (!allowVoice) {
            voiceIcon.alpha = 0.5f
            voiceIcon.setOnClickListener { Toast.makeText(this@MainActivity, "🔒 Voice feature locked by Admin", Toast.LENGTH_SHORT).show(); stopService(Intent(this@MainActivity, GucciVoiceService::class.java)) }
        } else {
            voiceIcon.alpha = 1.0f
            voiceIcon.setOnClickListener { startActivity(Intent(this@MainActivity, GucciVoiceActivity::class.java)) }
            voiceIcon.setOnLongClickListener { stopService(Intent(this@MainActivity, GucciVoiceService::class.java)); Toast.makeText(this@MainActivity, "⏹️ Voice Floater Stopped from Dashboard", Toast.LENGTH_SHORT).show(); true }
        }
    }
    private fun checkAccess() {
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        if (prefs.getBoolean("no_root_mode", false)) { activeDialog?.dismiss(); return }
        Thread {
            val hasRoot = try { val pr = ProcessBuilder("su", "-c", "id").start(); pr.inputStream.bufferedReader().readText().contains("uid=0") } catch (e: Exception) { false }
            val isShizukuRunning = try { Shizuku.pingBinder() } catch (e: Exception) { false }
            val hasShizukuPermission = try { Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED } catch (e: Exception) { false }
            Handler(Looper.getMainLooper()).post {
                if (hasRoot) { activeDialog?.dismiss(); Toast.makeText(this@MainActivity, "Root Access Granted", Toast.LENGTH_SHORT).show() }
                else if (isAdbMode && isShizukuRunning && hasShizukuPermission) { activeDialog?.dismiss(); Toast.makeText(this@MainActivity, "Shizuku Access Active", Toast.LENGTH_SHORT).show() }
                else {
                    if (activeDialog?.isShowing == true) return@post
                    val isShizukuInstalled = try { packageManager.getPackageInfo("moe.shizuku.privileged.api", 0); true } catch (e: Exception) { false }
                    val dialogView = this@MainActivity.layoutInflater.inflate(R.layout.dialog_root, null)
                    val btnShizuku = dialogView.findViewById<Button>(R.id.btnShizuku)
                    if (!isShizukuInstalled) btnShizuku.visibility = android.view.View.GONE
                    activeDialog = AlertDialog.Builder(this@MainActivity).setView(dialogView).setCancelable(false).create()
                    activeDialog?.window?.setBackgroundDrawableResource(android.R.color.transparent)
                    dialogView.findViewById<Button>(R.id.btnGrant).setOnClickListener { activeDialog?.dismiss(); checkAccess() }
                    dialogView.findViewById<Button>(R.id.btnExit).setOnClickListener { activeDialog?.dismiss(); finish() }
                    dialogView.findViewById<Button>(R.id.btnNoRoot)?.setOnClickListener { prefs.edit().putBoolean("no_root_mode", true).apply(); activeDialog?.dismiss(); Toast.makeText(this@MainActivity, "No-Root Mode Active", Toast.LENGTH_LONG).show() }
                    btnShizuku.setOnClickListener { if (Shizuku.pingBinder()) { if (Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED) { isAdbMode = true; activeDialog?.dismiss(); checkAccess() } else Shizuku.requestPermission(REQUEST_CODE) } else Toast.makeText(this@MainActivity, "Shizuku is NOT running!", Toast.LENGTH_LONG).show() }
                    activeDialog?.show()
                }
            }
        }.start()
    }
    override fun onDestroy() { Shizuku.removeRequestPermissionResultListener(shizukuListener); super.onDestroy() }
}
EOF
cat > app/src/main/java/com/example/shtile/DriverLoaderActivity.kt << 'EOF'
package com.example.shtile
import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.widget.ArrayAdapter
import android.widget.LinearLayout
import android.widget.Spinner
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.button.MaterialButton
import java.io.File

class DriverLoaderActivity : AppCompatActivity() {
    private lateinit var tvKernel: TextView
    private lateinit var tvArch: TextView
    private lateinit var tvHwid: TextView
    private lateinit var tvLogs: TextView
    private lateinit var btnLoad: MaterialButton
    private lateinit var spinnerDriver: Spinner
    private var fullKernelVersion = "Unknown"
    private var majorKernelVersion = "Unknown"
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // 🚀 Dynamic config check — Admin disable kar sakta hai
        val drvCfg = ToggleConfigManager.getDriversConfig(this)
        if (!drvCfg.optBoolean("enabled", true)) {
            Toast.makeText(this, "❌ Driver Loader disabled by Admin", Toast.LENGTH_LONG).show()
            finish()
            return
        }

        setContentView(R.layout.activity_driver_loader)
        tvKernel = findViewById(R.id.tvKernel)
        tvArch = findViewById(R.id.tvArch)
        tvHwid = findViewById(R.id.tvHwid)
        tvLogs = findViewById(R.id.tvLogs)
        btnLoad = findViewById(R.id.btnLoadDriver)
        spinnerDriver = findViewById(R.id.spinnerDriver)

        val availableDrivers = ArrayList<String>()
        try {
            val driverFolders = assets.list("drivers")
            if (driverFolders != null) {
                for (folder in driverFolders) {
                    val filesInFolder = assets.list("drivers/$folder")
                    if (filesInFolder != null && filesInFolder.isNotEmpty()) {
                        availableDrivers.add(folder)
                    }
                }
            }
        } catch (e: Exception) { e.printStackTrace() }

        if (availableDrivers.isEmpty()) { availableDrivers.add("No Drivers Found") }
        availableDrivers.sort()
        val adapter = ArrayAdapter(this, android.R.layout.simple_spinner_dropdown_item, availableDrivers)
        spinnerDriver.adapter = adapter

        val hwid = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
        tvHwid.text = "HWID: $hwid"
        detectDeviceInfo()
        
        btnLoad.setOnClickListener { 
            if (spinnerDriver.selectedItem.toString() == "No Drivers Found") {
                Toast.makeText(this, "No drivers available!", Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }
            btnLoad.isEnabled = false
            btnLoad.text = "SEARCHING..."
            findAndSelectDriver() 
        }
    }
    
    private fun appendLog(msg: String) { Handler(Looper.getMainLooper()).post { tvLogs.append("$msg\n") } }
    
    private fun detectDeviceInfo() {
        Thread {
            try {
                val kProc = ProcessBuilder("su", "-c", "uname -r").redirectErrorStream(true).start()
                val kOut = kProc.inputStream.bufferedReader().readText().trim(); kProc.waitFor()
                val aProc = ProcessBuilder("su", "-c", "uname -m").redirectErrorStream(true).start()
                val aOut = aProc.inputStream.bufferedReader().readText().trim(); aProc.waitFor()
                fullKernelVersion = kOut
                val parts = kOut.split("-")[0].split(".")
                if (parts.size >= 2) { majorKernelVersion = "${parts[0]}.${parts[1]}" } else { majorKernelVersion = kOut }
                Handler(Looper.getMainLooper()).post {
                    tvKernel.text = "Kernel: $fullKernelVersion"
                    tvArch.text = "Arch: $aOut (Match: $majorKernelVersion)"
                    appendLog("✅ Device Info Detected:")
                    appendLog("   - Full Kernel: $fullKernelVersion")
                    appendLog("   - Major Match: $majorKernelVersion")
                }
            } catch (e: Exception) { Handler(Looper.getMainLooper()).post { tvKernel.text = "Kernel: Error"; appendLog("❌ Failed to read kernel: ${e.message}") } }
        }.start()
    }
    
    private fun findAndSelectDriver() {
        Thread {
            try {
                val selectedFolder = spinnerDriver.selectedItem.toString()
                appendLog("\n[START] Scanning folder: $selectedFolder...")
                val filesInFolder = assets.list("drivers/$selectedFolder")
                
                if (filesInFolder.isNullOrEmpty()) { 
                    appendLog("❌ ERROR: Folder $selectedFolder is empty or missing."); resetButton(); return@Thread 
                }
                
                val matchingFiles = ArrayList<String>()
                for (file in filesInFolder) { 
                    if (file.endsWith(".sh") && (file.startsWith(fullKernelVersion) || file.startsWith(majorKernelVersion))) { matchingFiles.add(file) } 
                }
                
                if (matchingFiles.isEmpty()) { 
                    appendLog("❌ ERROR: No driver found for kernel $majorKernelVersion in $selectedFolder!"); resetButton(); return@Thread 
                }
                
                if (matchingFiles.size == 1) {
                    loadDriverFile(matchingFiles[0], selectedFolder)
                } else {
                    Handler(Looper.getMainLooper()).post {
                        val dialogView = layoutInflater.inflate(R.layout.dialog_select_driver, null)
                        val container = dialogView.findViewById<LinearLayout>(R.id.driverListContainer)
                        val btnCancel = dialogView.findViewById<MaterialButton>(R.id.btnCancelDialog)
                        val dialog = AlertDialog.Builder(this, R.style.AppTheme).setView(dialogView).setCancelable(false).create()
                        
                        for (file in matchingFiles) {
                            val tv = TextView(this)
                            tv.text = file; tv.textSize = 16f; tv.setTextColor(Color.WHITE); tv.gravity = Gravity.CENTER; tv.setPadding(20, 20, 20, 20); tv.background = getDrawable(R.drawable.bg_box_dark)
                            val params = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT); params.setMargins(0, 0, 0, 12); tv.layoutParams = params
                            tv.setOnClickListener { dialog.dismiss(); btnLoad.text = "LOADING $file..."; loadDriverFile(file, selectedFolder) }
                            container.addView(tv)
                        }
                        btnCancel.setOnClickListener { dialog.dismiss(); resetButton() }
                        dialog.show()
                    }
                }
            } catch (e: Exception) { appendLog("❌ CRITICAL ERROR: ${e.message}"); resetButton() }
        }.start()
    }
    
    private fun loadDriverFile(foundFile: String, folder: String) {
        Thread {
            try {
                appendLog("🎯 SELECTED: $foundFile")
                appendLog("📂 Decrypting to cache...")
                val cacheFile = File(cacheDir, foundFile)
                val dec = AssetDecryptor.decryptAssetToBytes(this, "drivers/$folder/$foundFile")
                cacheFile.writeBytes(dec)
                
                appendLog("🚀 Moving to /data/local/tmp/ with root...")
                val destPath = "/data/local/tmp/$foundFile"
                
                val cpCmd = "cp '${cacheFile.absolutePath}' '$destPath' && chmod 777 '$destPath' && (chcon --reference='/data/local/tmp' '$destPath' 2>/dev/null || true)"
                ProcessBuilder("su", "-c", cpCmd).start().waitFor()
                cacheFile.delete()
                
                appendLog("🔐 Permissions + SELinux context set")
                appendLog("🚀 Injecting Driver...")
                
                // 🚀 MT Manager style execution wrapper (works for special drivers too)
                val wrapper = File(cacheDir, ".run_${System.currentTimeMillis()}.sh")
                wrapper.writeText("""
#!/system/bin/sh
export PATH=/system/bin:/system/xbin:/sbin:/vendor/bin:/data/adb/magisk:/data/adb/ksu/bin:/data/adb/ap/bin
export LD_LIBRARY_PATH=/system/lib64:/system/lib:/vendor/lib64:/vendor/lib
export HOME=/data/local/tmp
cd /data/local/tmp
/system/bin/sh '$destPath'
exit ${'$'}?
                """.trimIndent())
                ProcessBuilder("su", "-c", "chmod 777 '${wrapper.absolutePath}'").start().waitFor()
                
                var output = ""
                var exitCode = -1
                var usedMethod = ""
                
                val attempts = listOf(
                    "su -mm" to arrayOf("su", "-mm", "-c", "sh '${wrapper.absolutePath}'"),
                    "nsenter" to arrayOf("su", "-c", "nsenter --mount=/proc/1/ns/mnt sh '${wrapper.absolutePath}'"),
                    "su -c" to arrayOf("su", "-c", "sh '${wrapper.absolutePath}'")
                )
                for ((name, cmd) in attempts) {
                    try {
                        val runProc = ProcessBuilder(*cmd).redirectErrorStream(true).start()
                        output = runProc.inputStream.bufferedReader().readText().trim()
                        exitCode = runProc.waitFor()
                        usedMethod = name
                        appendLog("📋 Tried $name → exit $exitCode")
                        if (exitCode == 0) break
                    } catch (e: Exception) {
                        appendLog("📋 $name failed: ${e.message}")
                    }
                }
                wrapper.delete()
                
                if (exitCode == 0) {
                    appendLog("✅ SUCCESS: Driver loaded successfully!")
                    if (output.isNotEmpty()) appendLog("Output:\n$output")
                    Handler(Looper.getMainLooper()).post { 
                        Toast.makeText(this@DriverLoaderActivity, "Driver Loaded Successfully!", Toast.LENGTH_LONG).show()
                        btnLoad.text = "✅ LOADED" 
                    }
                } else { 
                    appendLog("❌ FAILED: exit code $exitCode (method: $usedMethod)")
                    if (output.isNotEmpty()) appendLog("Output:\n$output")
                    resetButton() 
                }
            } catch (e: Exception) { 
                appendLog("❌ CRITICAL ERROR: ${e.message}")
                resetButton() 
            }
        }.start()
    }
    
    private fun resetButton() { Handler(Looper.getMainLooper()).post { btnLoad.isEnabled = true; btnLoad.text = "⚡ LOAD SELECTED DRIVER" } }
}
EOF
cat > app/src/main/java/com/example/shtile/TerminalActivity.kt << 'EOF'
package com.example.shtile
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.widget.EditText
import android.widget.RadioGroup
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.button.MaterialButton
import java.io.DataOutputStream
import rikka.shizuku.Shizuku
class TerminalActivity : AppCompatActivity() {
    override fun onCreate(s: Bundle?) {
        super.onCreate(s); setContentView(R.layout.activity_terminal)
        val modeGroup = findViewById<RadioGroup>(R.id.modeGroup); val pkgInput = findViewById<EditText>(R.id.pkgInput)
        val btnHide = findViewById<MaterialButton>(R.id.btnHide); val btnUnhide = findViewById<MaterialButton>(R.id.btnUnhide)
        val btnFreeze = findViewById<MaterialButton>(R.id.btnFreeze); val btnDeepFreeze = findViewById<MaterialButton>(R.id.btnDeepFreeze)
        val btnUnfreeze = findViewById<MaterialButton>(R.id.btnUnfreeze); val btnDelete = findViewById<MaterialButton>(R.id.btnDelete)
        val terminalInput = findViewById<EditText>(R.id.terminalInput); val btnRunCmd = findViewById<MaterialButton>(R.id.btnRunCmd); val terminalOutput = findViewById<TextView>(R.id.terminalOutput)
        btnHide.setOnClickListener { val pkg = pkgInput.text.toString().trim(); if (pkg.isNotEmpty()) { terminalOutput.text = "Hiding $pkg...\n"; executeCommand("pm hide $pkg; pm disable-user --user 0 $pkg", modeGroup, terminalOutput) } else { Toast.makeText(this@TerminalActivity, "Enter package name", Toast.LENGTH_SHORT).show() } }
        btnUnhide.setOnClickListener { val pkg = pkgInput.text.toString().trim(); if (pkg.isNotEmpty()) { terminalOutput.text = "Unhiding $pkg...\n"; executeCommand("pm unhide $pkg; pm enable $pkg; pm unsuspend $pkg; cmd package install-existing --user 0 $pkg", modeGroup, terminalOutput) } else { Toast.makeText(this@TerminalActivity, "Enter package name", Toast.LENGTH_SHORT).show() } }
        btnFreeze.setOnClickListener { val pkg = pkgInput.text.toString().trim(); if (pkg.isNotEmpty()) { terminalOutput.text = "Freezing $pkg...\n"; executeCommand("am force-stop $pkg; pm suspend $pkg", modeGroup, terminalOutput) } else { Toast.makeText(this@TerminalActivity, "Enter package name", Toast.LENGTH_SHORT).show() } }
        btnDeepFreeze.setOnClickListener { val pkg = pkgInput.text.toString().trim(); if (pkg.isNotEmpty()) { terminalOutput.text = "Deep Freezing $pkg...\n"; executeCommand("am force-stop $pkg; pm suspend $pkg; pm disable-user --user 0 $pkg; pm hide $pkg", modeGroup, terminalOutput) } else { Toast.makeText(this@TerminalActivity, "Enter package name", Toast.LENGTH_SHORT).show() } }
        btnUnfreeze.setOnClickListener { val pkg = pkgInput.text.toString().trim(); if (pkg.isNotEmpty()) { terminalOutput.text = "Unfreezing $pkg...\n"; executeCommand("pm unsuspend $pkg; pm enable $pkg; pm unhide $pkg", modeGroup, terminalOutput) } else { Toast.makeText(this@TerminalActivity, "Enter package name", Toast.LENGTH_SHORT).show() } }
        btnDelete.setOnClickListener { val pkg = pkgInput.text.toString().trim(); if (pkg.isNotEmpty()) { terminalOutput.text = "Deleting $pkg...\n"; executeCommand("pm uninstall --user 0 $pkg", modeGroup, terminalOutput) } else { Toast.makeText(this@TerminalActivity, "Enter package name", Toast.LENGTH_SHORT).show() } }
        btnRunCmd.setOnClickListener { val cmd = terminalInput.text.toString().trim(); if (cmd.isNotEmpty()) { terminalOutput.append("Running: $cmd\n\n"); executeCommand(cmd, modeGroup, terminalOutput); terminalInput.text.clear() } }
    }
    private fun executeCommand(cmd: String, modeGroup: RadioGroup, outputView: TextView) {
        Thread {
            try {
                val isRootMode = modeGroup.checkedRadioButtonId == R.id.radioRoot
                val process: Process? = if (isRootMode) { Runtime.getRuntime().exec("su") } else {
                    try { val method = Shizuku::class.java.getDeclaredMethod("newProcess", Array<String>::class.java, Array<String>::class.java, String::class.java); method.isAccessible = true; method.invoke(null, arrayOf("sh", "-c", cmd), null, null) as Process } catch (e: Exception) { Handler(Looper.getMainLooper()).post { outputView.append("Shizuku Error: ${e.message}\n") }; return@Thread }
                }
                if (isRootMode && process != null) { val os = DataOutputStream(process.outputStream); os.writeBytes("$cmd\n"); os.writeBytes("exit\n"); os.flush(); os.close() }
                if (process != null) {
                    val reader = process.inputStream.bufferedReader(); val output = StringBuilder(); var line: String?
                    while (reader.readLine().also { line = it } != null) { output.append(line).append("\n") }
                    val errorReader = process.errorStream.bufferedReader(); while (errorReader.readLine().also { line = it } != null) { output.append(line).append("\n") }
                    process.waitFor()
                    Handler(Looper.getMainLooper()).post { if (output.isEmpty()) outputView.append("Done (No output)\n\n") else outputView.append(output.toString() + "\n"); val scrollView = outputView.parent as ScrollView; scrollView.post { scrollView.fullScroll(ScrollView.FOCUS_DOWN) } }
                }
            } catch (e: Exception) { Handler(Looper.getMainLooper()).post { outputView.append("Error: ${e.message}\n\n") } }
        }.start()
    }
}
EOF

cat > app/src/main/java/com/example/shtile/HideAppsActivity.kt << 'EOF'
package com.example.shtile
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.drawable.Drawable
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.*
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import java.io.DataOutputStream
import com.google.android.material.materialswitch.MaterialSwitch
import com.google.android.material.checkbox.MaterialCheckBox
import com.google.android.material.button.MaterialButton
import com.google.android.material.tabs.TabLayout
data class AppItem(val name: String, val pkg: String, val icon: Drawable?, var isChecked: Boolean, var isHidden: Boolean, var isFrozen: Boolean, var isDeepFrozen: Boolean, val safetyLevel: Int)
class HideAppsActivity : AppCompatActivity() {
    private val appList = ArrayList<AppItem>(); private var adapterAll: AppAdapter? = null; private var adapterHidden: AppAdapter? = null; private val prefs by lazy { getSharedPreferences("HidePrefs", MODE_PRIVATE) }; private var showSystemApps = false
    private val criticalApps = setOf("android", "com.android.systemui", "com.android.settings", "com.android.phone", "com.android.shell", "com.android.providers.settings", "com.android.packageinstaller", "com.google.android.packageinstaller", "com.android.vending", "com.google.android.gms", "com.google.android.gsf", "com.android.launcher3", "com.google.android.apps.nexuslauncher")
    override fun onCreate(s: Bundle?) {
        super.onCreate(s); setContentView(R.layout.activity_hide_apps)
        val tabLayout = findViewById<TabLayout>(R.id.tabLayout); val pageAllApps = findViewById<View>(R.id.pageAllApps); val pageHiddenApps = findViewById<View>(R.id.pageHiddenApps); val search = findViewById<EditText>(R.id.searchInput); val applyBtn = findViewById<MaterialButton>(R.id.applyBtn); val emergencyBtn = findViewById<MaterialButton>(R.id.emergencyBtn); val timerSpinner = findViewById<Spinner>(R.id.timerSpinner); val showSystemSwitch = findViewById<MaterialSwitch>(R.id.showSystemSwitch)
        val timerOptions = arrayOf("Disabled", "5 Minutes", "15 Minutes", "30 Minutes", "1 Hour", "2 Hours"); val timerValues = arrayOf(0, 5, 15, 30, 60, 120)
        timerSpinner.adapter = ArrayAdapter(this, android.R.layout.simple_spinner_dropdown_item, timerOptions); timerSpinner.setSelection(timerValues.indexOf(prefs.getInt("timer_minutes", 0)).coerceAtLeast(0))
        showSystemSwitch.setOnCheckedChangeListener { _, isChecked -> showSystemApps = isChecked; loadApps() }
        loadApps()
        tabLayout.addOnTabSelectedListener(object : TabLayout.OnTabSelectedListener { override fun onTabSelected(tab: TabLayout.Tab?) { pageAllApps.visibility = if (tab?.position == 0) View.VISIBLE else View.GONE; pageHiddenApps.visibility = if (tab?.position == 1) View.VISIBLE else View.GONE; applyBtn.visibility = if (tab?.position == 0) View.VISIBLE else View.GONE }; override fun onTabUnselected(tab: TabLayout.Tab?) {}; override fun onTabReselected(tab: TabLayout.Tab?) {} })
        search.addTextChangedListener(object : android.text.TextWatcher { override fun beforeTextChanged(s: CharSequence?, st: Int, c: Int, a: Int) {}; override fun onTextChanged(s: CharSequence?, st: Int, b: Int, c: Int) { adapterAll?.filter(s) }; override fun afterTextChanged(s: android.text.Editable?) {} })
        applyBtn.setOnClickListener { val selectedPkgs = HashSet<String>(); for (item in appList) { if (item.isChecked) selectedPkgs.add(item.pkg) }; val selectedMinutes = timerValues[timerSpinner.selectedItemPosition]; prefs.edit().putStringSet("safe_apps", selectedPkgs).putInt("timer_minutes", selectedMinutes).apply(); Toast.makeText(this@HideAppsActivity, "Saved! Timer: ${timerOptions[timerSpinner.selectedItemPosition]}", Toast.LENGTH_SHORT).show() }
        emergencyBtn.setOnClickListener { Toast.makeText(this@HideAppsActivity, "Emergency Restoring ALL Apps...", Toast.LENGTH_SHORT).show(); Thread { try { val hidden = prefs.getStringSet("hidden_history", emptySet()) ?: emptySet(); val frozen = prefs.getStringSet("frozen_history", emptySet()) ?: emptySet(); val deepFrozen = prefs.getStringSet("deep_frozen_history", emptySet()) ?: emptySet(); val safe = prefs.getStringSet("safe_apps", emptySet()) ?: emptySet(); val allApps = hidden + frozen + deepFrozen + safe; if (allApps.isEmpty()) return@Thread; val cmd = StringBuilder(); for (pkg in allApps) { cmd.append("pm unhide $pkg; pm enable $pkg; pm unsuspend $pkg; cmd package install-existing --user 0 $pkg; ") }; val p = Runtime.getRuntime().exec("su"); val os = DataOutputStream(p.outputStream); os.writeBytes(cmd.toString() + "\n"); os.writeBytes("exit\n"); os.flush(); os.close(); p.waitFor(); prefs.edit().remove("hidden_history").remove("frozen_history").remove("deep_frozen_history").putBoolean("is_pay_hidden", false).apply(); Handler(Looper.getMainLooper()).post { Toast.makeText(this@HideAppsActivity, "All Apps Restored!", Toast.LENGTH_LONG).show(); loadApps() } } catch (e: Exception) {} }.start() }
    }
    private fun loadApps() {
        Thread {
            val pm = packageManager; appList.clear(); val safePkgs = prefs.getStringSet("safe_apps", emptySet()) ?: emptySet(); val hiddenHistory = prefs.getStringSet("hidden_history", emptySet()) ?: emptySet(); val frozenHistory = prefs.getStringSet("frozen_history", emptySet()) ?: emptySet(); val deepFrozenHistory = prefs.getStringSet("deep_frozen_history", emptySet()) ?: emptySet()
            val disabledPkgs = HashSet<String>()
            try { val p = Runtime.getRuntime().exec("su -c pm list packages -d -u"); val reader = p.inputStream.bufferedReader(); var line = reader.readLine(); while (line != null) { disabledPkgs.add(line.replace("package:", "").trim()); line = reader.readLine() } } catch (e: Exception) {}
            val apps = pm.getInstalledApplications(PackageManager.GET_META_DATA)
            for (app in apps) { if (app.packageName == packageName) continue; val isSystem = (app.flags and ApplicationInfo.FLAG_SYSTEM) != 0; val isHidden = hiddenHistory.contains(app.packageName) || disabledPkgs.contains(app.packageName); val isFrozen = frozenHistory.contains(app.packageName); val isDeepFrozen = deepFrozenHistory.contains(app.packageName); if (showSystemApps || !isSystem || isHidden || isFrozen || isDeepFrozen) { try { val name = pm.getApplicationLabel(app).toString(); val isChecked = safePkgs.contains(app.packageName); val safety = when { criticalApps.contains(app.packageName) -> 2; isSystem -> 1; else -> 0 }; appList.add(AppItem(name, app.packageName, app.loadIcon(pm), isChecked, isHidden, isFrozen, isDeepFrozen, safety)) } catch (e: Exception) {} } }
            val allHistory = hiddenHistory + frozenHistory + deepFrozenHistory
            for (pkg in allHistory) { if (appList.none { it.pkg == pkg }) { val safety = if (criticalApps.contains(pkg)) 2 else if (pkg.startsWith("com.android") || pkg.startsWith("com.google")) 1 else 0; appList.add(AppItem("Unknown App", pkg, null, safePkgs.contains(pkg), hiddenHistory.contains(pkg), frozenHistory.contains(pkg), deepFrozenHistory.contains(pkg), safety)) } }
            Handler(Looper.getMainLooper()).post { adapterAll = AppAdapter(this@HideAppsActivity, appList, false); findViewById<ListView>(R.id.appsList).adapter = adapterAll; adapterHidden = AppAdapter(this@HideAppsActivity, appList, true); findViewById<ListView>(R.id.hiddenAppsList).adapter = adapterHidden; adapterAll?.filter(""); adapterHidden?.filter("") }
        }.start()
    }
    private fun showAppOptions(item: AppItem) {
        val options = arrayOf("Hide (pm hide)", "Unhide (Restore)", "Freeze (Suspend)", "Unfreeze (Unsuspend)", "Deep Freeze (Disable)", "Delete (Uninstall)")
        AlertDialog.Builder(this).setTitle(item.name).setItems(options) { _, which ->
            if (which == 5 && item.safetyLevel == 2) {
                AlertDialog.Builder(this).setTitle("⚠️ CRITICAL SYSTEM APP").setMessage("WARNING: ${item.name} is a core system app!\n\nDeleting this WILL break your device and may cause a bootloop.\n\nAre you absolutely sure?").setPositiveButton("DELETE ANYWAY") { _, _ -> executeAction("pm uninstall --user 0 ${item.pkg}", which, item) }.setNegativeButton("CANCEL", null).show()
            } else {
                val cmd = when (which) { 0 -> "pm hide ${item.pkg}; pm disable-user --user 0 ${item.pkg}"; 1 -> "pm unhide ${item.pkg}; pm enable ${item.pkg}; pm unsuspend ${item.pkg}; cmd package install-existing --user 0 ${item.pkg}"; 2 -> "am force-stop ${item.pkg}; pm suspend ${item.pkg}"; 3 -> "pm unsuspend ${item.pkg}; pm enable ${item.pkg}"; 4 -> "am force-stop ${item.pkg}; pm suspend ${item.pkg}; pm disable-user --user 0 ${item.pkg}; pm hide ${item.pkg}"; 5 -> "pm uninstall --user 0 ${item.pkg}"; else -> "" }
                executeAction(cmd, which, item)
            }
        }.show()
    }
    private fun executeAction(cmd: String, actionType: Int, item: AppItem) {
        Thread {
            try {
                val p = Runtime.getRuntime().exec("su")
                val os = DataOutputStream(p.outputStream)
                os.writeBytes("$cmd\n"); os.writeBytes("exit\n"); os.flush(); os.close(); p.waitFor()
                val hidden = prefs.getStringSet("hidden_history", emptySet())?.toMutableSet() ?: mutableSetOf()
                val frozen = prefs.getStringSet("frozen_history", emptySet())?.toMutableSet() ?: mutableSetOf()
                val deepFrozen = prefs.getStringSet("deep_frozen_history", emptySet())?.toMutableSet() ?: mutableSetOf()
                when (actionType) { 0 -> { hidden.add(item.pkg); item.isHidden = true }; 1 -> { hidden.remove(item.pkg); item.isHidden = false }; 2 -> { frozen.add(item.pkg); item.isFrozen = true }; 3 -> { frozen.remove(item.pkg); item.isFrozen = false }; 4 -> { deepFrozen.add(item.pkg); item.isDeepFrozen = true }; 5 -> { hidden.remove(item.pkg); frozen.remove(item.pkg); deepFrozen.remove(item.pkg) } }
                prefs.edit().putStringSet("hidden_history", hidden).putStringSet("frozen_history", frozen).putStringSet("deep_frozen_history", deepFrozen).apply()
                Handler(Looper.getMainLooper()).post { Toast.makeText(this@HideAppsActivity, "Action Completed", Toast.LENGTH_SHORT).show(); loadApps() }
            } catch (e: Exception) { Handler(Looper.getMainLooper()).post { Toast.makeText(this@HideAppsActivity, "Failed: ${e.message}", Toast.LENGTH_SHORT).show() } }
        }.start()
    }
    private inner class AppAdapter(private val context: Context, private val items: List<AppItem>, private val showHiddenOnly: Boolean) : android.widget.BaseAdapter() {
        private val inflater = android.view.LayoutInflater.from(context); private var filteredItems = ArrayList<AppItem>()
        override fun getCount(): Int = filteredItems.size; override fun getItem(position: Int): Any = filteredItems[position]; override fun getItemId(position: Int): Long = position.toLong()
        override fun getView(position: Int, convertView: android.view.View?, parent: android.view.ViewGroup): android.view.View {
            val v = convertView ?: inflater.inflate(R.layout.list_item_app, parent, false); val item = filteredItems[position]
            var status = ""
            if (item.isDeepFrozen) status = " [DEEP FREEZE]" else if (item.isHidden) status = " [HIDDEN]" else if (item.isFrozen) status = " [FROZEN]"
            val textView = v.findViewById<TextView>(R.id.appName)
            textView.text = "${item.name}$status"
            if (item.isDeepFrozen) textView.setTextColor(Color.parseColor("#9B59B6")) else if (item.isHidden) textView.setTextColor(Color.parseColor("#FF4D4D")) else if (item.isFrozen) textView.setTextColor(Color.parseColor("#F39C12")) else textView.setTextColor(Color.WHITE)
            val dot = v.findViewById<View>(R.id.safetyDot)
            when (item.safetyLevel) { 2 -> dot.setBackgroundColor(Color.parseColor("#FF4D4D")); 1 -> dot.setBackgroundColor(Color.parseColor("#9B59B6")); else -> dot.setBackgroundColor(Color.parseColor("#00E5A0")) }
            v.findViewById<TextView>(R.id.appPkg).text = item.pkg
            val iconView = v.findViewById<ImageView>(R.id.appIcon)
            if (item.icon != null) iconView.setImageDrawable(item.icon) else iconView.setImageResource(android.R.drawable.ic_menu_help)
            val cb = v.findViewById<MaterialCheckBox>(R.id.appCheck)
            cb.setOnCheckedChangeListener(null); cb.isChecked = item.isChecked
            cb.setOnCheckedChangeListener { _, isChecked -> item.isChecked = isChecked; filter("") }
            val btnOptions = v.findViewById<MaterialButton>(R.id.btnOptions)
            btnOptions.setOnClickListener { showAppOptions(item) }
            return v
        }
        fun filter(charSequence: CharSequence?) { 
            val query = charSequence?.toString()?.lowercase() ?: ""
            var baseList = if (query.isEmpty()) items else items.filter { it.name.lowercase().contains(query) || it.pkg.lowercase().contains(query) }
            if (showHiddenOnly) baseList = baseList.filter { it.isHidden || it.isFrozen || it.isDeepFrozen }
            filteredItems = ArrayList(baseList.sortedWith(compareByDescending<AppItem> { it.isHidden || it.isFrozen || it.isDeepFrozen }.thenBy { it.name }))
            notifyDataSetChanged() 
        }
    }
}
EOF

cat > app/src/main/java/com/example/shtile/FloaterOverlayService.kt << 'EOF'
package com.example.shtile
import android.app.*
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.ImageButton
import android.widget.Toast
import androidx.appcompat.view.ContextThemeWrapper
import com.google.android.material.materialswitch.MaterialSwitch
import java.io.File

class FloaterOverlayService : Service() {
    private lateinit var wm: WindowManager; private var panel: View? = null; private var bubble: View? = null
    private val prefs by lazy { getSharedPreferences("FloaterPrefs", MODE_PRIVATE) }
    private val gucciPrefs by lazy { getSharedPreferences("GucciPrefs", MODE_PRIVATE) }
    private val adminListener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
        if (key == "allow_floater" && !gucciPrefs.getBoolean("allow_floater", true)) {
            Handler(Looper.getMainLooper()).post {
                Toast.makeText(this, "🔒 Floater locked by Admin", Toast.LENGTH_SHORT).show()
                close()
            }
        }
    }
    override fun onCreate() { super.onCreate(); gucciPrefs.registerOnSharedPreferenceChangeListener(adminListener) }
    override fun onBind(intent: Intent?): IBinder? = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!gucciPrefs.getBoolean("allow_floater", true)) {
            Toast.makeText(this, "🔒 Floater locked by Admin", Toast.LENGTH_SHORT).show(); stopSelf(); return START_NOT_STICKY
        }
        if (!Settings.canDrawOverlays(this)) { stopSelf(); return START_NOT_STICKY }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel("floater_ch", "Floater", NotificationManager.IMPORTANCE_MIN); channel.setShowBadge(false); channel.setSound(null, null); nm.createNotificationChannel(channel)
            val notification = Notification.Builder(this, "floater_ch").setContentTitle("Gucci Floater").setSmallIcon(R.drawable.ic_gucci_mods).build()
            startForeground(1, notification)
        }
        if (panel == null && bubble == null) { try { showPanel() } catch (e: Exception) { Toast.makeText(this, "Draw Error: ${e.message}", Toast.LENGTH_LONG).show() } }
        return START_REDELIVER_INTENT
    }
    private fun overlayParams(w: Int, h: Int) = WindowManager.LayoutParams(w, h, if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT).apply { gravity = Gravity.TOP or Gravity.START; x = 100; y = 200 }
    private fun showPanel() {
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        val themedContext = ContextThemeWrapper(this, R.style.AppTheme)
        val v = LayoutInflater.from(themedContext).inflate(R.layout.overlay_floater, null)
        val params = overlayParams(WindowManager.LayoutParams.WRAP_CONTENT, WindowManager.LayoutParams.WRAP_CONTENT)
        setupDrag(v.findViewById(R.id.dragHandleTop), v, params); setupDrag(v.findViewById(R.id.dragHandleBottom), v, params)
        v.findViewById<ImageButton>(R.id.btnMinimize).setOnClickListener { minimize() }; v.findViewById<ImageButton>(R.id.btnClose).setOnClickListener { close() }
        val sw1 = v.findViewById<MaterialSwitch>(R.id.switchFloater1); val sw2 = v.findViewById<MaterialSwitch>(R.id.switchFloater2)
        val sw4 = v.findViewById<MaterialSwitch>(R.id.switchFloater4)
        val sw5 = v.findViewById<MaterialSwitch>(R.id.switchFloater5); val sw6 = v.findViewById<MaterialSwitch>(R.id.switchFloater6)
        val sw7 = v.findViewById<MaterialSwitch>(R.id.switchFloater7)
        sw1.isChecked = prefs.getBoolean("f1_on", false); sw2.isChecked = prefs.getBoolean("f2_on", false)
        sw4.isChecked = prefs.getBoolean("f4_on", false); sw5.isChecked = prefs.getBoolean("f5_on", false)
        sw6.isChecked = prefs.getBoolean("f6_on", false); sw7.isChecked = prefs.getBoolean("f7_on", false)
        sw1.setOnCheckedChangeListener { _, c -> prefs.edit().putBoolean("f1_on", c).apply(); Thread { applyFloater("detector", c) }.start() }
        sw2.setOnCheckedChangeListener { _, c -> prefs.edit().putBoolean("f2_on", c).apply(); Thread { applyFloater("hs", c) }.start() }
        sw4.setOnCheckedChangeListener { _, c -> prefs.edit().putBoolean("f4_on", c).apply(); Thread { applyFloater("drag_hs", c) }.start() }
        sw5.setOnCheckedChangeListener { _, c -> prefs.edit().putBoolean("f5_on", c).apply(); Thread { applyFloater("body_hs", c) }.start() }
        sw6.setOnCheckedChangeListener { _, c -> prefs.edit().putBoolean("f6_on", c).apply(); Thread { applyFloater("magic", c) }.start() }
        sw7.setOnCheckedChangeListener { _, c -> prefs.edit().putBoolean("f7_on", c).apply(); Thread { applyFloater("location", c) }.start() }
        panel = v; wm.addView(v, params)
    }
    private fun minimize() {
        panel?.let { runCatching { wm.removeView(it) } }; panel = null
        val b = LayoutInflater.from(this).inflate(R.layout.overlay_bubble, null); val params = overlayParams(120, 120)
        var isDragging = false; var initialX = 0; var initialY = 0; var initialTouchX = 0f; var initialTouchY = 0f
        b.setOnTouchListener { _, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> { initialX = params.x; initialY = params.y; initialTouchX = event.rawX; initialTouchY = event.rawY; isDragging = false; true }
                MotionEvent.ACTION_MOVE -> { val dx = event.rawX - initialTouchX; val dy = event.rawY - initialTouchY; if (Math.abs(dx) > 10 || Math.abs(dy) > 10) isDragging = true; if (isDragging) { params.x = initialX + dx.toInt(); params.y = initialY + dy.toInt(); wm.updateViewLayout(b, params) }; true }
                MotionEvent.ACTION_UP -> { if (!isDragging) { runCatching { wm.removeView(b) }; bubble = null; showPanel() }; true }
                else -> false
            }
        }
        bubble = b; wm.addView(b, params)
    }
    private fun setupDrag(handle: View, rootView: View, params: WindowManager.LayoutParams) {
        handle.setOnTouchListener(object : View.OnTouchListener {
            var initialX = 0; var initialY = 0; var initialTouchX = 0f; var initialTouchY = 0f
            override fun onTouch(view: View, event: MotionEvent): Boolean {
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> { initialX = params.x; initialY = params.y; initialTouchX = event.rawX; initialTouchY = event.rawY; return true }
                    MotionEvent.ACTION_MOVE -> { params.x = initialX + (event.rawX - initialTouchX).toInt(); params.y = initialY + (event.rawY - initialTouchY).toInt(); wm.updateViewLayout(rootView, params); return true }
                }
                return false
            }
        })
    }
    private fun close() { panel?.let { runCatching { wm.removeView(it) } }; panel = null; bubble?.let { runCatching { wm.removeView(it) } }; bubble = null; stopSelf() }

    // 🚀 NEW: Dynamic config-based applyFloater
    private fun applyFloater(toggleKey: String, on: Boolean) {
        val labelMap = mapOf(
            "detector" to "GUCCI DETECTOR",
            "hs" to "GUCCI HS",
            "drag_hs" to "DRAG HS",
            "body_hs" to "BODY HS",
            "magic" to "MAGIC",
            "location" to "LOCATION"
        )
        val label = labelMap[toggleKey] ?: toggleKey.uppercase()

        val cfg = ToggleConfigManager.getToggle(this, toggleKey)
        if (!cfg.optBoolean("enabled", true)) {
            Handler(Looper.getMainLooper()).post {
                Toast.makeText(this, "❌ $label disabled by Admin", Toast.LENGTH_SHORT).show()
            }
            return
        }

        val type = cfg.optString("type", "file_paste")
        val error: String? = if (type == "hex_patch") {
            val targetFile = cfg.optString("target_file")
            val onHex = cfg.optString("on_hex")
            val offHex = cfg.optString("off_hex")
            PdcachePatcher.patch(this, targetFile, on, onHex, offHex)
        } else {
            val source = if (on) cfg.optString("on_source") else cfg.optString("off_source")
            val destDir = cfg.optString("dest_dir")
            val destName = cfg.optString("dest_name")
            val version = cfg.optInt("version", 0)
            if (source.isEmpty()) {
                "Empty source config"
            } else {
                val dec = RemoteAssetHelper.getBytes(this, source, version)
                if (dec == null) "Missing file: $source"
                else PasteEngine.pasteBytes(this, dec, destDir, destName)
            }
        }

        Handler(Looper.getMainLooper()).post {
            if (error == null) Toast.makeText(this, if (on) "✅ $label Activated" else "✅ $label Deactivated", Toast.LENGTH_SHORT).show()
            else Toast.makeText(this, "❌ Failed: $error", Toast.LENGTH_LONG).show()
        }
    }

    override fun onDestroy() { try { gucciPrefs.unregisterOnSharedPreferenceChangeListener(adminListener) } catch (_: Exception) {}; panel?.let { runCatching { wm.removeView(it) } }; bubble?.let { runCatching { wm.removeView(it) } }; super.onDestroy() }
}
EOF
cat > app/src/main/res/layout/dialog_record_voice.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:orientation="vertical"
    android:background="#0A1120"
    android:padding="20dp">

    <TextView
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:text="🎤 Record Your Voice"
        android:textColor="#4FC3F7"
        android:textSize="18sp"
        android:textStyle="bold"
        android:gravity="center"
        android:layout_marginBottom="16dp"/>

    <TextView
        android:id="@+id/tvRecTime"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:text="00:00"
        android:textColor="#00E5A0"
        android:textSize="48sp"
        android:textStyle="bold"
        android:fontFamily="monospace"
        android:gravity="center"
        android:layout_marginBottom="4dp"/>

    <TextView
        android:id="@+id/tvRecStatus"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:text="Tap Start to begin recording"
        android:textColor="#8B949E"
        android:textSize="13sp"
        android:gravity="center"
        android:layout_marginBottom="20dp"/>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="horizontal"
        android:layout_marginBottom="12dp">

        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnStartRecord"
            android:layout_width="0dp"
            android:layout_weight="1"
            android:layout_height="52dp"
            android:text="🔴 Start"
            android:textColor="#FFFFFF"
            app:backgroundTint="#EF4444"
            app:cornerRadius="12dp"
            android:textStyle="bold"
            android:layout_marginEnd="8dp"/>

        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnStopRecord"
            android:layout_width="0dp"
            android:layout_weight="1"
            android:layout_height="52dp"
            android:text="⏹️ Stop"
            android:textColor="#FFFFFF"
            app:backgroundTint="#3B82F6"
            app:cornerRadius="12dp"
            android:textStyle="bold"
            android:enabled="false"/>
    </LinearLayout>

    <LinearLayout
        android:id="@+id/llAfterRecord"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="horizontal"
        android:layout_marginBottom="12dp"
        android:visibility="gone">

        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnPreviewRec"
            android:layout_width="0dp"
            android:layout_weight="1"
            android:layout_height="48dp"
            android:text="▶️ Preview"
            android:textColor="#000000"
            app:backgroundTint="#00E5A0"
            app:cornerRadius="12dp"
            android:textSize="11sp"
            android:layout_marginEnd="4dp"/>

        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnSaveRec"
            android:layout_width="0dp"
            android:layout_weight="1"
            android:layout_height="48dp"
            android:text="💾 Save"
            android:textColor="#FFFFFF"
            app:backgroundTint="#8B5CF6"
            app:cornerRadius="12dp"
            android:textStyle="bold"
            android:textSize="11sp"
            android:layout_marginEnd="4dp"/>

        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnDeleteRec"
            android:layout_width="0dp"
            android:layout_weight="1"
            android:layout_height="48dp"
            android:text="🗑️"
            android:textColor="#FFFFFF"
            app:backgroundTint="#EF4444"
            app:cornerRadius="12dp"/>
    </LinearLayout>

    <com.google.android.material.button.MaterialButton
        android:id="@+id/btnCancelRec"
        style="@style/Widget.MaterialComponents.Button.OutlinedButton"
        android:layout_width="match_parent"
        android:layout_height="48dp"
        android:text="Close"
        android:textColor="#8B949E"
        app:strokeColor="#8B949E"
        app:cornerRadius="12dp"/>
</LinearLayout>
EOF
cat > app/src/main/res/layout/overlay_location_menu.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<com.google.android.material.card.MaterialCardView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="230dp"
    android:layout_height="wrap_content"
    app:cardBackgroundColor="#0B0F17"
    app:cardCornerRadius="12dp"
    app:cardElevation="18dp"
    app:strokeColor="#1F2633"
    app:strokeWidth="1dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="10dp">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="8dp">
            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="🔥 OFFLINE / LOCATION"
                android:textColor="#00E5A0"
                android:textSize="12sp"
                android:textStyle="bold"/>
            <ImageButton
                android:id="@+id/btnCloseLocMenu"
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:padding="2dp"
                android:background="@drawable/bg_circle_grey"
                android:src="@drawable/ic_close"
                app:tint="#FF4D4D"/>
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="36dp"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:background="#151A22"
            android:paddingStart="8dp"
            android:paddingEnd="6dp"
            android:layout_marginBottom="8dp">
            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="ENABLE MODE"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>
            <com.google.android.material.materialswitch.MaterialSwitch
                android:id="@+id/swMasterLocation"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:scaleX="0.75"
                android:scaleY="0.75"/>
        </LinearLayout>

        <RadioGroup
            android:id="@+id/rgLocationMode"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical">

            <RadioButton
                android:id="@+id/rbOffline"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="GUCCI OFFLINE"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                android:buttonTint="#00E5A0"/>

            <RadioButton
                android:id="@+id/rbLoc90"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="GUCCI LOCATION (90%)"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                android:buttonTint="#00E5A0"/>

            <RadioButton
                android:id="@+id/rbLoc90G"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="GUCCI LOCATION (90%)+GLOO"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                android:buttonTint="#00E5A0"/>

            <RadioButton
                android:id="@+id/rbLoc100"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="GUCCI LOCATION (100%)"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                android:buttonTint="#00E5A0"/>

            <RadioButton
                android:id="@+id/rbLoc100G"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="GUCCI LOCATION (100%)+GLOO"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                android:buttonTint="#00E5A0"/>

            <RadioButton
                android:id="@+id/rbGlooOnly"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="GUCCI GLOO ONLY"
                android:textColor="#FFFFFF"
                android:textSize="11sp"
                android:buttonTint="#00E5A0"/>
        </RadioGroup>

    </LinearLayout>
</com.google.android.material.card.MaterialCardView>
EOF
cat > app/src/main/res/layout/overlay_gucci_mods.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="wrap_content"
    android:layout_height="wrap_content"
    android:padding="4dp">

    <LinearLayout
        android:layout_width="270dp"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:background="@drawable/bg_floater_panel"
        android:padding="10dp">

        <!-- HEADER -->
        <LinearLayout
            android:id="@+id/dragHandleModsTop"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="10dp">

            <ImageView
                android:layout_width="24dp"
                android:layout_height="24dp"
                android:src="@drawable/ic_floater_crown"
                android:layout_marginEnd="6dp"/>

            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="GUCCI MODS"
                android:textColor="#FFFFFF"
                android:textSize="13sp"
                android:textStyle="bold"
                android:fontFamily="sans-serif-black"/>

            <ImageButton
                android:id="@+id/btnMinimizeMods"
                android:layout_width="24dp"
                android:layout_height="24dp"
                android:padding="4dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_minimize"
                app:tint="#FFFFFF"
                android:layout_marginEnd="6dp"/>

            <ImageButton
                android:id="@+id/btnCloseMods"
                android:layout_width="24dp"
                android:layout_height="24dp"
                android:padding="4dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_close"
                app:tint="#FFFFFF"/>
        </LinearLayout>

        <!-- MASTER TOGGLE -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="40dp"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:background="@drawable/bg_floater_row"
            android:paddingStart="10dp"
            android:paddingEnd="6dp"
            android:layout_marginBottom="8dp">
            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="⚙ ENABLE MODE"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>
            <com.google.android.material.materialswitch.MaterialSwitch
                android:id="@+id/swMasterMods"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:scaleX="0.75"
                android:scaleY="0.75"
                app:thumbTint="#FFFFFF"
                app:trackTint="#C84DFF"/>
        </LinearLayout>

        <!-- RADIO OPTIONS -->
        <RadioGroup
            android:id="@+id/rgModsMode"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical">

            <RadioButton
                android:id="@+id/rbModsOffline"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:background="@drawable/bg_floater_row"
                android:buttonTint="#C84DFF"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:layout_marginBottom="5dp"
                android:text="GUCCI OFFLINE"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>

            <RadioButton
                android:id="@+id/rbModsLoc90"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:background="@drawable/bg_floater_row"
                android:buttonTint="#C84DFF"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:layout_marginBottom="5dp"
                android:text="GUCCI LOCATION (90%)"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>

            <RadioButton
                android:id="@+id/rbModsLoc90G"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:background="@drawable/bg_floater_row"
                android:buttonTint="#C84DFF"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:layout_marginBottom="5dp"
                android:text="GUCCI LOCATION (90%)+GLOO"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>

            <RadioButton
                android:id="@+id/rbModsLoc100"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:background="@drawable/bg_floater_row"
                android:buttonTint="#C84DFF"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:layout_marginBottom="5dp"
                android:text="GUCCI LOCATION (100%)"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>

            <RadioButton
                android:id="@+id/rbModsLoc100G"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:background="@drawable/bg_floater_row"
                android:buttonTint="#C84DFF"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:layout_marginBottom="5dp"
                android:text="GUCCI LOCATION (100%)+GLOO"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>

            <RadioButton
                android:id="@+id/rbModsGlooOnly"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:background="@drawable/bg_floater_row"
                android:buttonTint="#C84DFF"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:layout_marginBottom="5dp"
                android:text="GUCCI GLOO ONLY"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>

            <RadioButton
                android:id="@+id/rbModsShader"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:background="@drawable/bg_floater_row"
                android:buttonTint="#C84DFF"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:text="GUCCI 100% ACTIVATE"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>
        </RadioGroup>

        <!-- FOOTER -->
        <ImageView
            android:layout_width="22dp"
            android:layout_height="22dp"
            android:layout_gravity="center_horizontal"
            android:layout_marginTop="6dp"
            android:src="@drawable/ic_floater_footer"/>
    </LinearLayout>
</FrameLayout>
EOF
cat > app/src/main/res/layout/activity_gucci_voice.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android" xmlns:app="http://schemas.android.com/apk/res-auto" android:layout_width="match_parent" android:layout_height="match_parent" android:background="#07090C" android:fillViewport="true">
<LinearLayout android:orientation="vertical" android:padding="16dp" android:layout_width="match_parent" android:layout_height="wrap_content">
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:gravity="center_vertical" android:layout_marginBottom="16dp">
        <ImageView android:layout_width="50dp" android:layout_height="50dp" android:src="@drawable/ic_app_icon" android:layout_marginEnd="12dp"/>
        <LinearLayout android:layout_width="0dp" android:layout_weight="1" android:layout_height="wrap_content" android:orientation="vertical">
            <TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="GUCCI VOICES" android:textColor="#4FC3F7" android:textSize="22sp" android:textStyle="bold" android:fontFamily="sans-serif-black" android:fontStyle="italic"/>
            <TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="👑 Gaming Voice Soundboard" android:textColor="#8B949E" android:textSize="12sp"/>
        </LinearLayout>
    </LinearLayout>
    <com.google.android.material.button.MaterialButton android:id="@+id/btnTurnOverlayOn" android:layout_width="match_parent" android:layout_height="55dp" android:text="🎮 Turn overlay on" android:textColor="#000000" app:backgroundTint="#00E5A0" app:cornerRadius="12dp" android:textStyle="bold" android:layout_marginBottom="12dp"/>
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginBottom="12dp">
        <com.google.android.material.button.MaterialButton android:id="@+id/btnMaxVolume" android:layout_width="0dp" android:layout_weight="1" android:layout_height="50dp" android:text="🔊 Max volume (200%)" android:textColor="#FFFFFF" app:backgroundTint="#8B5CF6" app:cornerRadius="12dp" android:layout_marginEnd="8dp"/>
        <com.google.android.material.button.MaterialButton android:id="@+id/btnStopAll" android:layout_width="0dp" android:layout_weight="1" android:layout_height="50dp" android:text="⏹️ Stop all" android:textColor="#FFFFFF" app:backgroundTint="#EF4444" app:cornerRadius="12dp"/>
    </LinearLayout>
    <com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="#0A1120" app:cardCornerRadius="12dp" app:strokeColor="#1F4E79" app:strokeWidth="1dp" android:layout_marginBottom="16dp">
        <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="12dp">
            <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:gravity="center_vertical">
                <TextView android:layout_width="0dp" android:layout_weight="1" android:layout_height="wrap_content" android:text="🔊 Volume Boost" android:textColor="#FFFFFF" android:textStyle="bold" android:textSize="13sp"/>
                <TextView android:id="@+id/tvMainVolume" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="100%" android:textColor="#00E5A0" android:textStyle="bold" android:textSize="13sp"/>
            </LinearLayout>
            <SeekBar android:id="@+id/sbMainVolume" android:layout_width="match_parent" android:layout_height="wrap_content" android:max="200" android:progress="100" android:progressTint="#00E5A0" android:thumbTint="#00E5A0" android:layout_marginTop="4dp"/>
            <TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:text="0%  •  100% (Normal)  •  200% (Max Boost)" android:textColor="#8B949E" android:textSize="10sp" android:gravity="center"/>
        </LinearLayout>
    </com.google.android.material.card.MaterialCardView>
    <com.google.android.material.card.MaterialCardView android:layout_width="match_parent" android:layout_height="wrap_content" app:cardBackgroundColor="#0A1120" app:cardCornerRadius="16dp" app:strokeColor="#1F4E79" app:strokeWidth="1dp" android:layout_marginBottom="16dp">
        <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="16dp">
            <TextView android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="🗣️ Text → Voice" android:textColor="#FFFFFF" android:textStyle="bold" android:layout_marginBottom="12dp"/>
            <Spinner android:id="@+id/spinnerVoiceSelect" android:layout_width="match_parent" android:layout_height="40dp" android:layout_marginBottom="8dp" android:backgroundTint="#00E5A0"/>
            <EditText android:id="@+id/etVoiceText" android:layout_width="match_parent" android:layout_height="80dp" android:gravity="top|start" android:hint="Type here..." android:textColor="#FFFFFF" android:textColorHint="#8B949E" android:background="#12161F" android:padding="10dp" android:layout_marginBottom="12dp"/>
            <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal">
                <com.google.android.material.button.MaterialButton android:id="@+id/btnPlayText" android:layout_width="0dp" android:layout_weight="1" android:layout_height="45dp" android:text="▶️ Play" android:textColor="#000000" app:backgroundTint="#00E5A0" app:cornerRadius="8dp" android:textStyle="bold" android:layout_marginEnd="8dp"/>
                <com.google.android.material.button.MaterialButton android:id="@+id/btnSaveText" android:layout_width="0dp" android:layout_weight="1" android:layout_height="45dp" android:text="💾 Save to Cards" android:textColor="#FFFFFF" app:backgroundTint="#8B5CF6" app:cornerRadius="8dp" android:textStyle="bold"/>
            </LinearLayout>
        </LinearLayout>
    </com.google.android.material.card.MaterialCardView>
    <TextView android:id="@+id/tvVoiceCount" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="🎧 My voices (0)" android:textColor="#FFFFFF" android:textSize="18sp" android:textStyle="bold" android:layout_marginBottom="8dp"/>
    
    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginBottom="8dp">
        <com.google.android.material.button.MaterialButton android:id="@+id/btnAddVoice" android:layout_width="0dp" android:layout_weight="1" android:layout_height="42dp" android:text="+ Add" android:textColor="#FFFFFF" app:backgroundTint="#8B5CF6" app:cornerRadius="8dp" android:textSize="12sp" android:layout_marginEnd="4dp"/>
        <com.google.android.material.button.MaterialButton android:id="@+id/btnExtractVideo" android:layout_width="0dp" android:layout_weight="1" android:layout_height="42dp" android:text="🎬 Video" android:textColor="#FFFFFF" app:backgroundTint="#3B82F6" app:cornerRadius="8dp" android:textSize="12sp" android:layout_marginEnd="4dp"/>
        <com.google.android.material.button.MaterialButton android:id="@+id/btnRecordVoice" android:layout_width="0dp" android:layout_weight="1" android:layout_height="42dp" android:text="🎤 Record" android:textColor="#FFFFFF" app:backgroundTint="#EF4444" app:cornerRadius="8dp" android:textSize="12sp"/>
    </LinearLayout>

    <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginBottom="12dp">
        <com.google.android.material.button.MaterialButton android:id="@+id/btnExportPack" android:layout_width="0dp" android:layout_weight="1" android:layout_height="42dp" android:text="⬆️ Export Pack" android:textColor="#000000" app:backgroundTint="#F59E0B" app:cornerRadius="8dp" android:textSize="12sp" android:layout_marginEnd="4dp"/>
        <com.google.android.material.button.MaterialButton android:id="@+id/btnImportPack" android:layout_width="0dp" android:layout_weight="1" android:layout_height="42dp" android:text="⬇️ Import Pack" android:textColor="#FFFFFF" app:backgroundTint="#10B981" app:cornerRadius="8dp" android:textSize="12sp"/>
    </LinearLayout>

    <com.example.shtile.NonScrollGridView
        android:id="@+id/gridVoices"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:numColumns="2"
        android:verticalSpacing="12dp"
        android:horizontalSpacing="12dp" />
        
</LinearLayout>
</ScrollView>
EOF
cat > app/src/main/res/layout/overlay_gucci_voice.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="wrap_content"
    android:layout_height="wrap_content"
    android:padding="4dp">

    <LinearLayout
        android:layout_width="320dp"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:background="@drawable/bg_floater_panel"
        android:padding="10dp">

        <!-- HEADER -->
        <LinearLayout
            android:id="@+id/dragHandleTop"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="8dp">

            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="👑 GUCCI VOICES"
                android:textColor="#C84DFF"
                android:textSize="14sp"
                android:textStyle="bold"
                android:fontFamily="sans-serif-black"/>

            <ImageButton
                android:id="@+id/btnMinimize"
                android:layout_width="24dp"
                android:layout_height="24dp"
                android:padding="4dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_minimize"
                app:tint="#FFFFFF"
                android:layout_marginEnd="6dp"/>

            <ImageButton
                android:id="@+id/btnClose"
                android:layout_width="24dp"
                android:layout_height="24dp"
                android:padding="4dp"
                android:background="@drawable/bg_circle_purple"
                android:src="@drawable/ic_close"
                app:tint="#FFFFFF"/>
        </LinearLayout>

        <!-- INJECT SWITCH -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="38dp"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:background="@drawable/bg_floater_row"
            android:paddingStart="10dp"
            android:paddingEnd="6dp"
            android:layout_marginBottom="6dp">
            <TextView
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="wrap_content"
                android:text="🎙️ INJECT GUCCI VOICES"
                android:textColor="#FFFFFF"
                android:textSize="10sp"
                android:textStyle="bold"/>
            <com.google.android.material.materialswitch.MaterialSwitch
                android:id="@+id/swInject"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:scaleX="0.75"
                android:scaleY="0.75"
                android:checked="false"
                app:thumbTint="#FFFFFF"
                app:trackTint="#C84DFF"/>
        </LinearLayout>

        <TextView
            android:id="@+id/tvCopyMixer"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="⚠️ Routing failed. Tap to copy Log."
            android:textColor="#FF4D4D"
            android:textSize="9sp"
            android:textStyle="bold"
            android:gravity="center"
            android:padding="2dp"
            android:visibility="gone"/>

        <!-- TABS -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="34dp"
            android:orientation="horizontal"
            android:layout_marginBottom="8dp">
            <LinearLayout
                android:id="@+id/tabCards"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="match_parent"
                android:gravity="center"
                android:background="@drawable/bg_floater_row"
                android:layout_marginEnd="4dp">
                <TextView android:layout_width="wrap_content" android:layout_height="wrap_content"
                    android:text="🎵" android:textColor="#FFFFFF" android:textSize="14sp"/>
            </LinearLayout>
            <LinearLayout
                android:id="@+id/tabType"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="match_parent"
                android:gravity="center"
                android:background="@drawable/bg_floater_row"
                android:layout_marginEnd="4dp">
                <TextView android:layout_width="wrap_content" android:layout_height="wrap_content"
                    android:text="💬" android:textColor="#FFFFFF" android:textSize="14sp"/>
            </LinearLayout>
            <LinearLayout
                android:id="@+id/tabLive"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="match_parent"
                android:gravity="center"
                android:background="@drawable/bg_floater_row">
                <TextView android:layout_width="wrap_content" android:layout_height="wrap_content"
                    android:text="🔴" android:textColor="#FFFFFF" android:textSize="14sp"/>
            </LinearLayout>
        </LinearLayout>

        <!-- PAGE: Cards -->
        <LinearLayout
            android:id="@+id/pageCards"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:visibility="visible">

            <GridView
                android:id="@+id/lvVoicesFloater"
                android:layout_width="match_parent"
                android:layout_height="100dp"
                android:numColumns="3"
                android:verticalSpacing="6dp"
                android:horizontalSpacing="6dp"/>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="horizontal"
                android:gravity="center_vertical"
                android:paddingStart="4dp"
                android:paddingEnd="4dp"
                android:layout_marginTop="4dp">
                <TextView android:layout_width="wrap_content" android:layout_height="wrap_content"
                    android:text="Vol:" android:textColor="#8B949E" android:textSize="10sp"
                    android:textStyle="bold" android:layout_marginEnd="4dp"/>
                <SeekBar android:id="@+id/sbVolume" android:layout_width="0dp" android:layout_weight="1"
                    android:layout_height="wrap_content" android:max="200" android:progress="100"
                    android:minHeight="16dp" android:maxHeight="16dp"
                    android:progressTint="#C84DFF" android:thumbTint="#C84DFF"/>
                <TextView android:id="@+id/tvVolume" android:layout_width="35dp" android:layout_height="wrap_content"
                    android:text="100%" android:textColor="#C84DFF" android:textSize="10sp"
                    android:textStyle="bold" android:gravity="end"/>
            </LinearLayout>

            <TextView
                android:id="@+id/tvNowPlaying"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="No sound playing"
                android:textColor="#C84DFF"
                android:textSize="11sp"
                android:textStyle="bold|italic"
                android:maxLines="1"
                android:ellipsize="end"
                android:gravity="center"
                android:layout_marginTop="2dp"/>

            <TextView
                android:id="@+id/tvFloaterTime"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="0:00 / 0:00"
                android:textColor="#00E5A0"
                android:textSize="10sp"
                android:textStyle="bold"
                android:gravity="center"
                android:visibility="gone"/>

            <ProgressBar
                android:id="@+id/pbPlayback"
                style="?android:attr/progressBarStyleHorizontal"
                android:layout_width="match_parent"
                android:layout_height="4dp"
                android:layout_marginTop="4dp"
                android:layout_marginBottom="6dp"
                android:progressTint="#C84DFF"
                android:visibility="invisible"/>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="36dp"
                android:orientation="horizontal">
                <com.google.android.material.button.MaterialButton
                    android:id="@+id/btnOverlayRefresh"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="match_parent"
                    android:text="REFRESH"
                    android:textColor="#FFFFFF"
                    app:backgroundTint="#1B0F2B"
                    app:strokeColor="#C84DFF"
                    app:strokeWidth="1dp"
                    app:cornerRadius="8dp"
                    android:textSize="10sp"
                    android:layout_marginEnd="6dp"
                    android:insetTop="0dp"
                    android:insetBottom="0dp"/>
                <com.google.android.material.button.MaterialButton
                    android:id="@+id/btnOverlayPause"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="match_parent"
                    android:text="PAUSE"
                    android:textColor="#000000"
                    app:backgroundTint="#F59E0B"
                    app:cornerRadius="8dp"
                    android:textSize="10sp"
                    android:layout_marginEnd="6dp"
                    android:insetTop="0dp"
                    android:insetBottom="0dp"/>
                <com.google.android.material.button.MaterialButton
                    android:id="@+id/btnOverlayStop"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="match_parent"
                    android:text="STOP"
                    android:textColor="#FF4D4D"
                    app:backgroundTint="#1A0808"
                    app:strokeColor="#FF4D4D"
                    app:strokeWidth="1dp"
                    app:cornerRadius="8dp"
                    android:textSize="10sp"
                    android:insetTop="0dp"
                    android:insetBottom="0dp"/>
            </LinearLayout>
        </LinearLayout>

        <!-- PAGE: Type -->
        <LinearLayout
            android:id="@+id/pageType"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:visibility="gone">
            <Spinner
                android:id="@+id/spinnerVoiceSelectFloater"
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:layout_marginBottom="8dp"
                android:background="@drawable/bg_floater_row"/>
            <EditText
                android:id="@+id/etTypeHere"
                android:layout_width="match_parent"
                android:layout_height="42dp"
                android:hint="Type here..."
                android:textColor="#FFFFFF"
                android:textColorHint="#8B949E"
                android:background="@drawable/bg_floater_row"
                android:padding="8dp"
                android:textSize="12sp"
                android:layout_marginBottom="8dp"/>
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="38dp"
                android:orientation="horizontal">
                <com.google.android.material.button.MaterialButton
                    android:id="@+id/btnOverlaySend"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="match_parent"
                    android:text="Play"
                    android:textColor="#000000"
                    app:backgroundTint="#C84DFF"
                    app:cornerRadius="8dp"
                    android:textSize="12sp"
                    android:layout_marginEnd="6dp"
                    android:insetTop="0dp"
                    android:insetBottom="0dp"/>
                <com.google.android.material.button.MaterialButton
                    android:id="@+id/btnOverlaySave"
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="match_parent"
                    android:text="Save"
                    android:textColor="#FFFFFF"
                    app:backgroundTint="#1B0F2B"
                    app:strokeColor="#C84DFF"
                    app:strokeWidth="1dp"
                    app:cornerRadius="8dp"
                    android:textSize="12sp"
                    android:insetTop="0dp"
                    android:insetBottom="0dp"/>
            </LinearLayout>
        </LinearLayout>

        <!-- PAGE: Live -->
        <LinearLayout
            android:id="@+id/pageLive"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:visibility="gone">
            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="⚠️ Headphones recommended."
                android:textColor="#FF4D4D"
                android:textSize="9sp"
                android:textStyle="bold"
                android:layout_marginBottom="6dp"
                android:gravity="center"/>
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="40dp"
                android:orientation="horizontal"
                android:gravity="center_vertical"
                android:background="@drawable/bg_floater_row"
                android:paddingStart="10dp"
                android:paddingEnd="6dp"
                android:layout_marginBottom="8dp">
                <TextView
                    android:layout_width="0dp"
                    android:layout_weight="1"
                    android:layout_height="wrap_content"
                    android:text="🎤 Live Mode"
                    android:textColor="#FFFFFF"
                    android:textSize="12sp"
                    android:textStyle="bold"/>
                <com.google.android.material.materialswitch.MaterialSwitch
                    android:id="@+id/swLiveMic"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:scaleX="0.75"
                    android:scaleY="0.75"
                    app:thumbTint="#FFFFFF"
                    app:trackTint="#C84DFF"/>
            </LinearLayout>
        </LinearLayout>
    </LinearLayout>
</FrameLayout>
EOF
cat > app/src/main/java/com/example/shtile/EdgeTtsHelper.kt << 'EOF'
package com.example.shtile

import okhttp3.*
import okio.ByteString
import java.io.ByteArrayOutputStream
import java.util.UUID
import java.util.concurrent.TimeUnit

object EdgeTtsHelper {

    data class VoiceOption(
        val id: String,
        val category: String,
        val displayName: String,
        val pitchHz: Int = 0,
        val ratePercent: Int = 0
    )

    // Your full voice list — unchanged
    val ALL_VOICES: List<VoiceOption> = listOf(
        // Men
        VoiceOption("en-US-AndrewNeural", "Men", "Andrew (Warm, Natural)"),
        VoiceOption("en-US-GuyNeural", "Men", "Guy (Warm Narrator)"),
        VoiceOption("en-US-BrianNeural", "Men", "Brian (Casual)"),
        VoiceOption("en-US-ChristopherNeural", "Men", "Christopher (News)"),
        VoiceOption("en-US-EricNeural", "Men", "Eric (Rational)"),
        VoiceOption("en-GB-RyanNeural", "Men", "Ryan (British)"),
        // Boys
        VoiceOption("en-GB-AlfieNeural", "Boys", "Alfie (UK Boy)"),
        VoiceOption("en-GB-ElliotNeural", "Boys", "Elliot (UK Boy)"),
        VoiceOption("en-GB-EthanNeural", "Boys", "Ethan (UK Boy)"),
        VoiceOption("en-GB-NoahNeural", "Boys", "Noah (UK Boy)"),
        VoiceOption("en-GB-OliverNeural", "Boys", "Oliver (UK Boy)"),
        VoiceOption("en-US-BrianNeural", "Boys", "Brian (Youthful)", pitchHz = 12),
        // Girls
        VoiceOption("en-US-EmmaNeural", "Girls", "Emma (Cheerful)"),
        VoiceOption("en-US-AvaNeural", "Girls", "Ava (Expressive)"),
        VoiceOption("en-US-AriaNeural", "Girls", "Aria (Confident)"),
        VoiceOption("en-US-MichelleNeural", "Girls", "Michelle (Pleasant)"),
        VoiceOption("en-US-SaraNeural", "Girls", "Sara (Cheerful)"),
        VoiceOption("en-US-JaneNeural", "Girls", "Jane (Varied)"),
        VoiceOption("en-GB-LibbyNeural", "Girls", "Libby (UK, Bright)"),
        VoiceOption("en-US-AnaNeural", "Girls", "Ana (Child, Cute)"),
        VoiceOption("en-GB-MaisieNeural", "Girls", "Maisie (UK Child)"),
        VoiceOption("en-GB-BellaNeural", "Girls", "Bella (UK Child)"),
        VoiceOption("en-GB-HollieNeural", "Girls", "Hollie (UK Child)"),
        VoiceOption("en-GB-OliviaNeural", "Girls", "Olivia (UK Child)"),
        // Aunties
        VoiceOption("en-US-JennyNeural", "Aunties", "Jenny (Warm)", pitchHz = -5, ratePercent = -3),
        VoiceOption("en-US-JennyNeural", "Aunties", "Jenny (Older Aunty)", pitchHz = -15, ratePercent = -8),
        VoiceOption("en-US-MichelleNeural", "Aunties", "Michelle (Pleasant)", pitchHz = -8, ratePercent = -3),
        VoiceOption("en-US-NancyNeural", "Aunties", "Nancy (Warm)", pitchHz = -6, ratePercent = -3),
        VoiceOption("en-GB-SoniaNeural", "Aunties", "Sonia (British)", pitchHz = -8, ratePercent = -4),
        // Old Men
        VoiceOption("en-US-RogerNeural", "Old Men", "Roger (Elderly)"),
        VoiceOption("en-US-RogerNeural", "Old Men", "Roger (Very Old)", pitchHz = -15, ratePercent = -10),
        VoiceOption("en-GB-ThomasNeural", "Old Men", "Thomas (UK Elderly)"),
        // Funny
        VoiceOption("en-US-SteffanNeural", "Funny", "Steffan (Snarky)"),
        VoiceOption("en-US-TonyNeural", "Funny", "Tony (Silly)", pitchHz = 5, ratePercent = 10),
        VoiceOption("en-US-JasonNeural", "Funny", "Jason (Cartoonish)", pitchHz = 8, ratePercent = 15),
        VoiceOption("en-US-DavisNeural", "Funny", "Davis (Wacky)", pitchHz = 6, ratePercent = 12),
        VoiceOption("en-US-MichelleNeural", "Funny", "Michelle (Hyper)", pitchHz = 12, ratePercent = 15),
        VoiceOption("en-US-SaraNeural", "Funny", "Sara (Bubbly)", pitchHz = 10, ratePercent = 10),
        VoiceOption("en-US-AnaNeural", "Funny", "Ana (Silly Kid)", pitchHz = 6, ratePercent = 10),
        // Desi Girls
        VoiceOption("en-IN-NeerjaNeural", "Desi Girls", "Neerja (Indian English)"),
        VoiceOption("hi-IN-SwaraNeural", "Desi Girls", "Swara (Hindi)"),
        VoiceOption("hi-IN-SwaraNeural", "Desi Girls", "Swara (Hindi, Soft)", pitchHz = -5),
        VoiceOption("bn-IN-TanishaaNeural", "Desi Girls", "Tanishaa (Bengali IN)"),
        VoiceOption("bn-BD-NabanitaNeural", "Desi Girls", "Nabanita (Bengali BD)"),
        VoiceOption("ta-IN-PallaviNeural", "Desi Girls", "Pallavi (Tamil)"),
        VoiceOption("te-IN-ShrutiNeural", "Desi Girls", "Shruti (Telugu)"),
        VoiceOption("ur-IN-GulNeural", "Desi Girls", "Gul (Urdu IN)"),
        VoiceOption("ur-PK-UzmaNeural", "Desi Girls", "Uzma (Urdu PK)"),
        VoiceOption("ne-NP-HemkalaNeural", "Desi Girls", "Hemkala (Nepali)"),
        VoiceOption("si-LK-ThiliniNeural", "Desi Girls", "Thilini (Sinhala)"),
        // Desi Men
        VoiceOption("en-IN-PrabhatNeural", "Desi Men", "Prabhat (Indian English)"),
        VoiceOption("hi-IN-MadhurNeural", "Desi Men", "Madhur (Hindi)"),
        VoiceOption("bn-IN-BashkarNeural", "Desi Men", "Bashkar (Bengali IN)"),
        VoiceOption("bn-BD-PradeepNeural", "Desi Men", "Pradeep (Bengali BD)"),
        VoiceOption("ta-IN-ValluvarNeural", "Desi Men", "Valluvar (Tamil)"),
        VoiceOption("te-IN-MohanNeural", "Desi Men", "Mohan (Telugu)"),
        VoiceOption("ur-IN-SalmanNeural", "Desi Men", "Salman (Urdu IN)"),
        VoiceOption("ur-PK-AsadNeural", "Desi Men", "Asad (Urdu PK)"),
        VoiceOption("ne-NP-SagarNeural", "Desi Men", "Sagar (Nepali)"),
        VoiceOption("si-LK-SameeraNeural", "Desi Men", "Sameera (Sinhala)")
    )

    fun displayLabels(): List<String> = ALL_VOICES.map { "${it.category}  •  ${it.displayName}" }

    // OkHttp client for WebSocket
    private val client = OkHttpClient.Builder()
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)
        .build()

    /**
     * Calls Microsoft Edge TTS via the new WebSocket endpoint.
     * Returns MP3 bytes on success.
     */
    fun callEdgeTts(
        text: String,
        voiceId: String,
        pitchHz: Int,
        ratePercent: Int,
        onSuccess: (ByteArray) -> Unit,
        onError: (String) -> Unit
    ) {
        Thread {
            try {
                // 1. New WebSocket URL (replaces old HTTP endpoint)
                val token = "6A5AA1D4EAFF4E9FB37E23D68491D6F4"
                val url = "wss://api.msedgeservices.com/tts/cognitiveservices/websocket/v1" +
                          "?Ocp-Apim-Subscription-Key=$token"

                // 2. Build SSML
                val pitchStr = (if (pitchHz >= 0) "+" else "") + pitchHz + "Hz"
                val rateStr  = (if (ratePercent >= 0) "+" else "") + ratePercent + "%"
                val safe = text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

                val ssml = "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='en-US'>" +
                           "<voice name='$voiceId'><prosody rate='$rateStr' pitch='$pitchStr'>$safe</prosody></voice></speak>"

                // 3. Config JSON (mandatory first message)
                val configJson = """{"context":{"synthesis":{"audio":{"metadataoptions":{"sentenceBoundaryEnabled":"false","wordBoundaryEnabled":"false"},"outputFormat":"audio-24khz-48kbitrate-mono-mp3"}}}}"""

                // 4. WebSocket request with Edge User-Agent
                val request = Request.Builder()
                    .url(url)
                    .header("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36 Edg/140.0.0.0")
                    .build()

                val audioBuffer = ByteArrayOutputStream()

                client.newWebSocket(request, object : WebSocketListener() {
                    override fun onOpen(webSocket: WebSocket, response: Response) {
                        webSocket.send(configJson)
                        val ssmlMessage = "X-RequestId:${UUID.randomUUID()}\r\n" +
                                          "Content-Type:application/ssml+xml\r\n" +
                                          "X-Timestamp:${System.currentTimeMillis()}\r\n" +
                                          "Path:ssml\r\n\r\n" +
                                          ssml
                        webSocket.send(ssmlMessage)
                    }

                    override fun onMessage(webSocket: WebSocket, bytes: ByteString) {
                        val data = bytes.toByteArray()
                        if (data.size > 2) {
                            audioBuffer.write(data, 2, data.size - 2) // skip 2-byte header
                        }
                    }

                    override fun onMessage(webSocket: WebSocket, text: String) {
                        if (text.contains("turn.end")) {
                            webSocket.close(1000, "Done")
                            val audioBytes = audioBuffer.toByteArray()
                            if (audioBytes.isNotEmpty()) onSuccess(audioBytes)
                            else onError("Edge TTS returned no audio")
                        }
                    }

                    override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                        onError("WebSocket failed: ${t.message} (HTTP ${response?.code})")
                    }
                })

            } catch (e: Exception) {
                onError("Edge TTS Exception: ${e.message}")
            }
        }.start()
    }
}
EOF
cat > app/src/main/java/com/example/shtile/NonScrollGridView.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.util.AttributeSet
import android.widget.GridView

class NonScrollGridView @JvmOverloads constructor(
    context: Context, attrs: AttributeSet? = null, defStyleAttr: Int = 0
) : GridView(context, attrs, defStyleAttr) {
    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        // Tell Android to make this grid as tall as its contents
        val heightSpec = MeasureSpec.makeMeasureSpec(Int.MAX_VALUE shr 2, MeasureSpec.AT_MOST)
        super.onMeasure(widthMeasureSpec, heightSpec)
    }
}
EOF
cat > app/src/main/java/com/example/shtile/VoicePackHelper.kt << 'EOF'
package com.example.shtile

import android.content.Context
import java.io.File
import java.util.zip.ZipEntry
import java.util.zip.ZipInputStream
import java.util.zip.ZipOutputStream

object VoicePackHelper {

    // Export all voices and images into a single .gvp file
    fun exportPack(context: Context, destinationFile: File): Boolean {
        return try {
            val voicesDir = VoiceDataHelper.getVoicesDir(context)
            val files = voicesDir.listFiles() ?: return false
            
            ZipOutputStream(destinationFile.outputStream()).use { zos ->
                for (file in files) {
                    if (file.isFile && (file.extension.lowercase() in listOf("wav", "mp3", "m4a", "aac", "ogg", "jpg", "png"))) {
                        val entry = ZipEntry(file.name)
                        zos.putNextEntry(entry)
                        file.inputStream().use { it.copyTo(zos) }
                        zos.closeEntry()
                    }
                }
            }
            true
        } catch (e: Exception) {
            false
        }
    }

    // Import a .gvp file
    fun importPack(context: Context, packFile: File): Int {
        var importedCount = 0
        try {
            val voicesDir = VoiceDataHelper.getVoicesDir(context)
            ZipInputStream(packFile.inputStream()).use { zis ->
                var entry: ZipEntry? = zis.nextEntry
                while (entry != null) {
                    val outFile = File(voicesDir, entry.name)
                    outFile.outputStream().use { fos ->
                        zis.copyTo(fos)
                    }
                    if (entry.name.substringAfterLast(".").lowercase() in listOf("wav", "mp3", "m4a", "aac", "ogg")) {
                        importedCount++
                    }
                    zis.closeEntry()
                    entry = zis.nextEntry
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return importedCount
    }
}
EOF
cat > app/src/main/java/com/example/shtile/VoiceDataHelper.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.net.Uri
import android.provider.OpenableColumns
import java.io.File
import java.io.FileOutputStream

object VoiceDataHelper {
    fun getVoicesDir(context: Context): File {
        val dir = File(context.filesDir, "gucci_voices")
        if (!dir.exists()) dir.mkdirs()
        return dir
    }

    fun getAllVoices(context: Context): List<File> {
        val dir = getVoicesDir(context)
        return dir.listFiles { file -> file.extension.lowercase() in listOf("wav", "mp3", "m4a", "aac", "ogg") }
            ?.sortedByDescending { it.lastModified() } ?: emptyList()
    }

    fun saveFromUri(context: Context, uri: Uri): File? {
        return try {
            var baseName = "Voice_${System.currentTimeMillis()}"
            var ext = "wav"
            context.contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (nameIndex != -1) {
                        val fullName = cursor.getString(nameIndex)
                        baseName = fullName.substringBeforeLast(".").replace("[^a-zA-Z0-9]".toRegex(), "_")
                        ext = fullName.substringAfterLast(".", "wav").lowercase()
                    }
                }
            }
            if (ext !in listOf("wav", "mp3", "m4a", "aac", "ogg")) ext = "wav"
            
            val inputStream = context.contentResolver.openInputStream(uri) ?: return null
            val file = File(getVoicesDir(context), "$baseName.$ext")
            val outputStream = FileOutputStream(file)
            inputStream.copyTo(outputStream)
            inputStream.close()
            outputStream.close()
            file
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    fun deleteVoice(file: File) {
        if (file.exists()) file.delete()
    }
}
EOF
cat > app/src/main/java/com/example/shtile/GucciVoiceActivity.kt << 'EOF'
package com.example.shtile

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.speech.tts.TextToSpeech
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.*
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.button.MaterialButton
import com.google.android.material.card.MaterialCardView
import java.io.File
import java.io.FileOutputStream
import java.util.Locale

class GucciVoiceActivity : AppCompatActivity(), TextToSpeech.OnInitListener {
    private lateinit var tts: TextToSpeech
    private var mediaPlayer: MediaPlayer? = null
    private lateinit var gridView: GridView
    private lateinit var voiceAdapter: VoiceGridAdapter
    private var voiceList = listOf<File>()
    private var currentPlayingFile: File? = null
    private var volumeLevel = 1.0f

    private val prefs by lazy { getSharedPreferences("VoicePrefs", MODE_PRIVATE) }
    private val favorites: Set<String> get() = try { prefs.getStringSet("favorites", emptySet()) ?: emptySet() } catch (e: Exception) { emptySet() }

    private val PICK_AUDIO_ONLY_REQ = 100
    private val PICK_AUDIO_PHOTO_REQ = 101
    private val PICK_IMAGE_REQ = 102
    private val CREATE_PACK_REQ = 200
    private val IMPORT_PACK_REQ = 201
    private val REC_PERM_REQ = 300

    private var currentRecorder: MediaRecorder? = null
    private var recordingTempFile: File? = null
    private var recordingStartTime = 0L
    private var recordingTimerHandler: Handler? = null
    private var recordingTimerRunnable: Runnable? = null

    private var editingVoiceFile: File? = null

    private val cardProgressHandler = Handler(Looper.getMainLooper())
    private var cardProgressRunnable: Runnable? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE, android.view.WindowManager.LayoutParams.FLAG_SECURE)
        setContentView(R.layout.activity_gucci_voice)
        tts = TextToSpeech(this, this)

        val savedVolume = prefs.getInt("voice_volume", 100).coerceIn(0, 200)
        volumeLevel = savedVolume / 100f

        val etVoiceText = findViewById<EditText>(R.id.etVoiceText)
        val spinner = findViewById<Spinner>(R.id.spinnerVoiceSelect)
        gridView = findViewById(R.id.gridVoices)

        gridView.isFocusable = false
        gridView.descendantFocusability = ViewGroup.FOCUS_BLOCK_DESCENDANTS

        val sbMainVolume = findViewById<SeekBar>(R.id.sbMainVolume)
        val tvMainVolume = findViewById<TextView>(R.id.tvMainVolume)
        sbMainVolume.progress = savedVolume
        tvMainVolume.text = "$savedVolume%"
        sbMainVolume.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(seekBar: SeekBar?, progress: Int, fromUser: Boolean) {
                volumeLevel = progress / 100f
                tvMainVolume.text = "$progress%"
                if (fromUser) {
                    prefs.edit().putInt("voice_volume", progress).apply()
                    if (mediaPlayer?.isPlaying == true && volumeLevel <= 1.0f) {
                        try { mediaPlayer?.setVolume(volumeLevel, volumeLevel) } catch (_: Exception) {}
                    }
                }
            }
            override fun onStartTrackingTouch(seekBar: SeekBar?) {}
            override fun onStopTrackingTouch(seekBar: SeekBar?) {}
        })

        spinner.adapter = ArrayAdapter(this, android.R.layout.simple_spinner_dropdown_item, EdgeTtsHelper.displayLabels())

        loadVoices()

        findViewById<MaterialButton>(R.id.btnPlayText).setOnClickListener {
            val text = etVoiceText.text.toString().trim()
            if (text.isNotEmpty()) generateAndPlayNativeTts(text)
            else Toast.makeText(this, "Type something first!", Toast.LENGTH_SHORT).show()
        }
        findViewById<MaterialButton>(R.id.btnSaveText).setOnClickListener {
            val text = etVoiceText.text.toString().trim()
            if (text.isNotEmpty()) { generateAndSaveNativeTts(text); etVoiceText.text.clear() }
            else Toast.makeText(this, "Type something first!", Toast.LENGTH_SHORT).show()
        }

        findViewById<MaterialButton>(R.id.btnAddVoice).setOnClickListener {
            AlertDialog.Builder(this)
                .setTitle("Add Voice")
                .setItems(arrayOf("Audio Only", "Audio + Photo")) { _, which ->
                    if (which == 0) {
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE); type = "audio/*"; putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                        }
                        startActivityForResult(intent, PICK_AUDIO_ONLY_REQ)
                    } else {
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE); type = "audio/*"; putExtra(Intent.EXTRA_ALLOW_MULTIPLE, false)
                        }
                        startActivityForResult(intent, PICK_AUDIO_PHOTO_REQ)
                    }
                }.show()
        }

        findViewById<MaterialButton>(R.id.btnExtractVideo).setOnClickListener {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE); type = "video/*"; putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
            }
            startActivityForResult(intent, PICK_AUDIO_ONLY_REQ)
        }
        findViewById<MaterialButton>(R.id.btnRecordVoice).setOnClickListener { openRecordDialog() }
        findViewById<MaterialButton>(R.id.btnTurnOverlayOn).setOnClickListener {
            if (!Settings.canDrawOverlays(this)) {
                startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
                Toast.makeText(this, "Please grant 'Display over other apps'", Toast.LENGTH_LONG).show()
            } else {
                startActivity(Intent(this, TransparentVoiceActivity::class.java))
                Toast.makeText(this, "Floater Launched!", Toast.LENGTH_SHORT).show()
            }
        }
        findViewById<MaterialButton>(R.id.btnMaxVolume).setOnClickListener {
            sbMainVolume.progress = 200
            volumeLevel = 2.0f
            prefs.edit().putInt("voice_volume", 200).apply()
            tvMainVolume.text = "200%"
            Toast.makeText(this, "Volume set to 200%", Toast.LENGTH_SHORT).show()
        }
        findViewById<MaterialButton>(R.id.btnStopAll).setOnClickListener { stopPlayback() }

        findViewById<MaterialButton>(R.id.btnExportPack).setOnClickListener {
            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "application/octet-stream"
                putExtra(Intent.EXTRA_TITLE, "GucciVoicePack.gvp")
            }
            startActivityForResult(intent, CREATE_PACK_REQ)
        }

        findViewById<MaterialButton>(R.id.btnImportPack).setOnClickListener {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "*/*"
            }
            startActivityForResult(intent, IMPORT_PACK_REQ)
        }
    }

    private fun openRecordDialog() {
        stopPlayback()
        if (Build.VERSION.SDK_INT >= 23 && checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REC_PERM_REQ)
            Toast.makeText(this, "Grant microphone then tap again", Toast.LENGTH_LONG).show()
            return
        }

        val dialog = AlertDialog.Builder(this).setView(R.layout.dialog_record_voice).setCancelable(true).create()
        dialog.window?.setBackgroundDrawableResource(android.R.color.transparent)

        var previewPlayer: MediaPlayer? = null

        dialog.setOnShowListener {
            val tvTime = dialog.findViewById<TextView>(R.id.tvRecTime)!!
            val tvStatus = dialog.findViewById<TextView>(R.id.tvRecStatus)!!
            val btnStart = dialog.findViewById<MaterialButton>(R.id.btnStartRecord)!!
            val btnStop = dialog.findViewById<MaterialButton>(R.id.btnStopRecord)!!
            val llAfter = dialog.findViewById<LinearLayout>(R.id.llAfterRecord)!!
            val btnPreview = dialog.findViewById<MaterialButton>(R.id.btnPreviewRec)!!
            val btnSave = dialog.findViewById<MaterialButton>(R.id.btnSaveRec)!!
            val btnDelete = dialog.findViewById<MaterialButton>(R.id.btnDeleteRec)!!
            val btnCancel = dialog.findViewById<MaterialButton>(R.id.btnCancelRec)!!

            btnStart.setOnClickListener {
                try {
                    val temp = File(cacheDir, "recording_temp.m4a")
                    if (temp.exists()) temp.delete()
                    currentRecorder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) MediaRecorder(this) else @Suppress("DEPRECATION") MediaRecorder()
                    currentRecorder?.apply {
                        setAudioSource(MediaRecorder.AudioSource.MIC)
                        setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                        setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                        setAudioSamplingRate(48000)
                        setAudioEncodingBitRate(128000)
                        setAudioChannels(1)
                        setOutputFile(temp.absolutePath)
                        prepare()
                        start()
                    }
                    recordingTempFile = temp
                    recordingStartTime = System.currentTimeMillis()

                    tvStatus.text = "Recording..."
                    btnStart.isEnabled = false
                    btnStop.isEnabled = true
                    llAfter.visibility = View.GONE

                    recordingTimerHandler = Handler(Looper.getMainLooper())
                    recordingTimerRunnable = object : Runnable {
                        override fun run() {
                            val elapsedSec = (System.currentTimeMillis() - recordingStartTime) / 1000
                            tvTime.text = String.format("%02d:%02d", elapsedSec / 60, elapsedSec % 60)
                            recordingTimerHandler?.postDelayed(this, 200)
                        }
                    }
                    recordingTimerHandler?.post(recordingTimerRunnable!!)
                } catch (e: Exception) {
                    Toast.makeText(this, "Start failed: ${e.message}", Toast.LENGTH_SHORT).show()
                    stopRecordingInternal()
                }
            }

            btnStop.setOnClickListener {
                val durationMs = System.currentTimeMillis() - recordingStartTime
                stopRecordingInternal()
                btnStart.isEnabled = true
                btnStop.isEnabled = false
                if (durationMs < 500) {
                    tvStatus.text = "Too short - try again"
                    recordingTempFile?.delete(); recordingTempFile = null
                    tvTime.text = "00:00"
                } else {
                    tvStatus.text = "Recorded (${durationMs/1000}s). Preview or save."
                    llAfter.visibility = View.VISIBLE
                }
            }

            btnPreview.setOnClickListener {
                val f = recordingTempFile ?: return@setOnClickListener
                try {
                    previewPlayer?.release()
                    previewPlayer = MediaPlayer().apply {
                        setDataSource(f.absolutePath)
                        prepare()
                        start()
                    }
                    Toast.makeText(this, "Preview playing...", Toast.LENGTH_SHORT).show()
                } catch (e: Exception) { Toast.makeText(this, "Preview failed: ${e.message}", Toast.LENGTH_SHORT).show() }
            }

            btnSave.setOnClickListener {
                val f = recordingTempFile ?: return@setOnClickListener
                try {
                    previewPlayer?.release(); previewPlayer = null
                    val out = File(VoiceDataHelper.getVoicesDir(this), "MyRecording_${System.currentTimeMillis()}.m4a")
                    f.copyTo(out, overwrite = true)
                    f.delete()
                    recordingTempFile = null
                    loadVoices()
                    Toast.makeText(this, "Saved to cards!", Toast.LENGTH_SHORT).show()
                    dialog.dismiss()
                } catch (e: Exception) { Toast.makeText(this, "Save failed: ${e.message}", Toast.LENGTH_SHORT).show() }
            }

            btnDelete.setOnClickListener {
                previewPlayer?.release(); previewPlayer = null
                recordingTempFile?.delete(); recordingTempFile = null
                tvStatus.text = "Discarded. Tap Start to record again."
                llAfter.visibility = View.GONE
                tvTime.text = "00:00"
            }

            btnCancel.setOnClickListener { dialog.dismiss() }
        }

        dialog.setOnDismissListener {
            stopRecordingInternal()
            recordingTempFile?.delete(); recordingTempFile = null
            try { previewPlayer?.release() } catch (_: Exception) {}
            previewPlayer = null
        }
        dialog.show()
    }

    private fun stopRecordingInternal() {
        try { currentRecorder?.stop() } catch (_: Exception) {}
        try { currentRecorder?.release() } catch (_: Exception) {}
        currentRecorder = null
        try { recordingTimerHandler?.removeCallbacks(recordingTimerRunnable ?: return) } catch (_: Exception) {}
        recordingTimerHandler = null
        recordingTimerRunnable = null
    }

    private fun generateAndPlayNativeTts(text: String) {
        Toast.makeText(this, "Generating voice...", Toast.LENGTH_SHORT).show()
        val tempFile = File(cacheDir, "temp_play.wav")
        val params = Bundle()
        params.putString(TextToSpeech.Engine.KEY_PARAM_UTTERANCE_ID, "play_id")

        tts.setOnUtteranceProgressListener(object : android.speech.tts.UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {}
            override fun onDone(utteranceId: String?) {
                if (utteranceId == "play_id") {
                    Handler(Looper.getMainLooper()).post { playVoice(tempFile) }
                }
            }
            override fun onError(utteranceId: String?) {
                Handler(Looper.getMainLooper()).post { Toast.makeText(this@GucciVoiceActivity, "TTS Error", Toast.LENGTH_SHORT).show() }
            }
        })
        tts.synthesizeToFile(text, params, tempFile, "play_id")
    }

    private fun generateAndSaveNativeTts(text: String) {
        Toast.makeText(this, "Saving...", Toast.LENGTH_SHORT).show()
        val voiceName = "NativeTTS_${System.currentTimeMillis()}.wav"
        val file = File(VoiceDataHelper.getVoicesDir(this), voiceName)
        val params = Bundle()
        params.putString(TextToSpeech.Engine.KEY_PARAM_UTTERANCE_ID, "save_id")

        tts.setOnUtteranceProgressListener(object : android.speech.tts.UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {}
            override fun onDone(utteranceId: String?) {
                if (utteranceId == "save_id") {
                    runOnUiThread { loadVoices(); Toast.makeText(this@GucciVoiceActivity, "Saved to Cards!", Toast.LENGTH_SHORT).show() }
                }
            }
            override fun onError(utteranceId: String?) {
                runOnUiThread { Toast.makeText(this@GucciVoiceActivity, "Save Error", Toast.LENGTH_SHORT).show() }
            }
        })
        tts.synthesizeToFile(text, params, file, "save_id")
    }

    private fun loadVoices() {
        val all = VoiceDataHelper.getAllVoices(this)
        val favs = favorites
        voiceList = all.sortedWith(compareByDescending<File> { favs.contains(it.name) }.thenBy { it.name })
        voiceAdapter = VoiceGridAdapter(voiceList)
        gridView.adapter = voiceAdapter
        findViewById<TextView>(R.id.tvVoiceCount).text = "🎧 My voices (${voiceList.size})"
    }

    private fun toggleFavorite(file: File) {
        val favs = favorites.toMutableSet()
        if (favs.contains(file.name)) favs.remove(file.name) else favs.add(file.name)
        prefs.edit().putStringSet("favorites", favs).apply()
        loadVoices()
    }

    private fun playVoice(file: File) {
        // 🚀 Long songs allowed up to 100MB (was 30MB)
        if (file.length() > 100 * 1024 * 1024) {
            Toast.makeText(this, "Audio file is too large to decode safely (Max 100MB).", Toast.LENGTH_LONG).show()
            stopPlayback()
            return
        }

        stopPlayback()
        currentPlayingFile = file
        voiceAdapter.notifyDataSetChanged()

        if (volumeLevel <= 1.0f) {
            playDirect(file, file)
            return
        }

        val boostKey = "${file.nameWithoutExtension}_${(volumeLevel * 100).toInt()}_v3"
        val boostFile = File(cacheDir, "boost_$boostKey.wav")
        if (boostFile.exists() && boostFile.lastModified() >= file.lastModified()) {
            playDirect(boostFile, file)
            return
        }

        Toast.makeText(this, "Boosting audio...", Toast.LENGTH_SHORT).show()
        Thread {
            val audio = MediaDecoder.decodeToPcm(file)
            if (audio == null) {
                Handler(Looper.getMainLooper()).post { Toast.makeText(this, "Decode failed", Toast.LENGTH_SHORT).show(); stopPlayback() }
                return@Thread
            }
            val boosted = VoiceProcessor.applyBoost(audio.samples, volumeLevel)
            VoiceProcessor.saveWav(boostFile, boosted, audio.sampleRate)
            Handler(Looper.getMainLooper()).post {
                if (currentPlayingFile?.absolutePath == file.absolutePath) {
                    playDirect(boostFile, file)
                }
            }
        }.start()
    }

    private fun playDirect(fileToPlay: File, originalRef: File) {
        try {
            mediaPlayer?.setOnCompletionListener(null)
            mediaPlayer?.stop()
            mediaPlayer?.release()
        } catch (_: Exception) {}

        val mp = MediaPlayer()
        mediaPlayer = mp
        try {
            mp.setAudioAttributes(android.media.AudioAttributes.Builder().setUsage(android.media.AudioAttributes.USAGE_MEDIA).build())
            mp.setDataSource(fileToPlay.absolutePath)
            if (volumeLevel <= 1.0f) mp.setVolume(volumeLevel, volumeLevel) else mp.setVolume(1.0f, 1.0f)
            mp.setOnCompletionListener {
                if (mediaPlayer === mp) stopPlayback()
            }
            mp.setOnPreparedListener { p ->
                if (mediaPlayer !== mp) { try { p.release() } catch (_: Exception) {} ; return@setOnPreparedListener }
                p.start()
                startCardProgressTimer(p.duration)
            }
            mp.prepareAsync()
        } catch (e: Exception) {
            try { mp.release() } catch (_: Exception) {}
            Toast.makeText(this, "Cannot play: ${e.message}", Toast.LENGTH_SHORT).show()
            stopPlayback()
        }
    }

    private fun startCardProgressTimer(durationMs: Int) {
        cardProgressRunnable?.let { cardProgressHandler.removeCallbacks(it) }
        cardProgressRunnable = object : Runnable {
            override fun run() {
                val mp = mediaPlayer
                if (mp != null && mp.isPlaying && currentPlayingFile != null) {
                    val curr = mp.currentPosition
                    val currSec = curr / 1000
                    val totalSec = durationMs / 1000
                    val timeStr = String.format("%d:%02d / %d:%02d", currSec / 60, currSec % 60, totalSec / 60, totalSec % 60)

                    for (i in 0 until gridView.childCount) {
                        val child = gridView.getChildAt(i)
                        if (child.tag == currentPlayingFile?.absolutePath) {
                            val progressBar = child.findViewById<ProgressBar>(R.id.pbCardProgress)
                            val tvTime = child.findViewById<TextView>(R.id.tvPlayTime)
                            if (progressBar != null && tvTime != null) {
                                progressBar.max = durationMs
                                progressBar.progress = curr
                                progressBar.visibility = View.VISIBLE
                                tvTime.text = timeStr
                                tvTime.visibility = View.VISIBLE
                            }
                        }
                    }
                    cardProgressHandler.postDelayed(this, 100)
                } else {
                    for (i in 0 until gridView.childCount) {
                        val child = gridView.getChildAt(i)
                        child.findViewById<ProgressBar>(R.id.pbCardProgress)?.visibility = View.GONE
                        child.findViewById<TextView>(R.id.tvPlayTime)?.visibility = View.GONE
                    }
                }
            }
        }
        cardProgressHandler.post(cardProgressRunnable!!)
    }

    private fun stopPlayback() {
        val mp = mediaPlayer
        mediaPlayer = null
        try { mp?.setOnCompletionListener(null); mp?.stop(); mp?.release() } catch (_: Exception) {}

        cardProgressRunnable?.let { cardProgressHandler.removeCallbacks(it) }

        currentPlayingFile = null
        if (::voiceAdapter.isInitialized) voiceAdapter.notifyDataSetChanged()
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == PICK_AUDIO_ONLY_REQ && resultCode == RESULT_OK) {
            val clipData = data?.clipData
            if (clipData != null) {
                Toast.makeText(this, "Saving ${clipData.itemCount} files...", Toast.LENGTH_SHORT).show()
                Thread {
                    var savedCount = 0
                    for (i in 0 until clipData.itemCount) {
                        if (VoiceDataHelper.saveFromUri(this, clipData.getItemAt(i).uri) != null) savedCount++
                    }
                    runOnUiThread { loadVoices(); Toast.makeText(this, "$savedCount voices added!", Toast.LENGTH_LONG).show() }
                }.start()
            } else if (data?.data != null) {
                val uri = data.data!!
                Toast.makeText(this, "Saving file...", Toast.LENGTH_SHORT).show()
                Thread {
                    val newFile = VoiceDataHelper.saveFromUri(this, uri)
                    runOnUiThread {
                        if (newFile != null) { loadVoices(); Toast.makeText(this, "Voice Added!", Toast.LENGTH_SHORT).show() }
                        else Toast.makeText(this, "Failed to add voice", Toast.LENGTH_SHORT).show()
                    }
                }.start()
            }
        }

        if (requestCode == PICK_AUDIO_PHOTO_REQ && resultCode == RESULT_OK && data?.data != null) {
            val uri = data.data!!
            Toast.makeText(this, "Audio selected. Now choose photo.", Toast.LENGTH_SHORT).show()
            Thread {
                val newFile = VoiceDataHelper.saveFromUri(this, uri)
                runOnUiThread {
                    if (newFile != null) {
                        editingVoiceFile = newFile
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE); type = "image/*"
                        }
                        startActivityForResult(intent, PICK_IMAGE_REQ)
                    } else Toast.makeText(this, "Failed to save audio", Toast.LENGTH_SHORT).show()
                }
            }.start()
        }

        if (requestCode == PICK_IMAGE_REQ) {
            if (resultCode == RESULT_OK && data?.data != null) {
                saveImageToCard(data.data!!, editingVoiceFile)
            } else {
                loadVoices()
                Toast.makeText(this, "Audio saved without photo", Toast.LENGTH_SHORT).show()
            }
            editingVoiceFile = null
        }

        if (requestCode == CREATE_PACK_REQ && resultCode == RESULT_OK && data?.data != null) {
            val uri = data.data!!
            Toast.makeText(this, "Exporting pack...", Toast.LENGTH_SHORT).show()
            Thread {
                try {
                    val tempFile = File(cacheDir, "export.gvp")
                    val success = VoicePackHelper.exportPack(this, tempFile)
                    if (success) {
                        contentResolver.openOutputStream(uri)?.use { output ->
                            tempFile.inputStream().use { input ->
                                input.copyTo(output)
                            }
                        }
                        runOnUiThread { Toast.makeText(this, "Voice Pack Exported Successfully!", Toast.LENGTH_LONG).show() }
                    } else {
                        runOnUiThread { Toast.makeText(this, "Failed to create pack", Toast.LENGTH_SHORT).show() }
                    }
                    tempFile.delete()
                } catch (e: Exception) {
                    runOnUiThread { Toast.makeText(this, "Export Error: ${e.message}", Toast.LENGTH_SHORT).show() }
                }
            }.start()
        }

        if (requestCode == IMPORT_PACK_REQ && resultCode == RESULT_OK && data?.data != null) {
            val uri = data.data!!
            Toast.makeText(this, "Importing pack...", Toast.LENGTH_SHORT).show()
            Thread {
                try {
                    val tempFile = File(cacheDir, "import.gvp")
                    contentResolver.openInputStream(uri)?.use { input ->
                        tempFile.outputStream().use { output ->
                            input.copyTo(output)
                        }
                    }
                    val count = VoicePackHelper.importPack(this, tempFile)
                    tempFile.delete()
                    runOnUiThread {
                        loadVoices()
                        Toast.makeText(this, "Imported $count voices from Pack!", Toast.LENGTH_LONG).show()
                    }
                } catch (e: Exception) {
                    runOnUiThread { Toast.makeText(this, "Import Error: ${e.message}", Toast.LENGTH_SHORT).show() }
                }
            }.start()
        }
    }

    private fun saveImageToCard(imageUri: Uri, voiceFile: File?) {
        try {
            val inputStream = contentResolver.openInputStream(imageUri)
            if (voiceFile != null && inputStream != null) {
                val imageFile = File(voiceFile.parentFile, "${voiceFile.nameWithoutExtension}.jpg")
                val outputStream = FileOutputStream(imageFile)
                inputStream.copyTo(outputStream)
                inputStream.close()
                outputStream.close()
                Toast.makeText(this, "Photo saved to card!", Toast.LENGTH_SHORT).show()
            }
        } catch (e: Exception) {
            Toast.makeText(this, "Failed to save image", Toast.LENGTH_SHORT).show()
        }
        loadVoices()
    }

    override fun onInit(status: Int) { if (status == TextToSpeech.SUCCESS) tts.language = Locale.US }
    override fun onDestroy() { tts.stop(); tts.shutdown(); stopPlayback(); stopRecordingInternal(); super.onDestroy() }

    private fun decodeSampledBitmapFromFile(filePath: String, reqWidth: Int, reqHeight: Int): Bitmap? {
        val options = BitmapFactory.Options()
        options.inJustDecodeBounds = true
        BitmapFactory.decodeFile(filePath, options)
        options.inSampleSize = calculateInSampleSize(options, reqWidth, reqHeight)
        options.inJustDecodeBounds = false
        return BitmapFactory.decodeFile(filePath, options)
    }

    private fun calculateInSampleSize(options: BitmapFactory.Options, reqWidth: Int, reqHeight: Int): Int {
        val (height: Int, width: Int) = options.outHeight to options.outWidth
        var inSampleSize = 1
        if (height > reqHeight || width > reqWidth) {
            val halfHeight: Int = height / 2
            val halfWidth: Int = width / 2
            while ((halfHeight / inSampleSize) >= reqHeight && (halfWidth / inSampleSize) >= reqWidth) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }

    inner class VoiceGridAdapter(private val items: List<File>) : BaseAdapter() {
        override fun getCount() = items.size
        override fun getItem(p: Int) = items[p]
        override fun getItemId(p: Int) = p.toLong()
        override fun getView(p: Int, cv: View?, parent: ViewGroup): View {
            val v = cv ?: LayoutInflater.from(this@GucciVoiceActivity).inflate(R.layout.item_voice_card, parent, false)
            val file = items[p]

            v.tag = file.absolutePath

            val card = v.findViewById<MaterialCardView>(R.id.cardMain)
            val tvStar = v.findViewById<TextView>(R.id.tvStar)
            val tvLetter = v.findViewById<TextView>(R.id.tvLetter)
            val ivCardPhoto = v.findViewById<ImageView>(R.id.ivCardPhoto)
            val tvName = v.findViewById<TextView>(R.id.tvName)
            val btnPlay = v.findViewById<ImageView>(R.id.btnPlay)
            val btnDelete = v.findViewById<ImageView>(R.id.btnDelete)
            val btnAddPhoto = v.findViewById<ImageView>(R.id.btnAddPhoto)

            val displayName = file.nameWithoutExtension.ifEmpty { "Sound" }
            tvName.text = if (displayName.length > 15) displayName.take(15) + "..." else displayName
            tvLetter.text = displayName.take(1).uppercase()

            val imgFile = File(file.parentFile, "${file.nameWithoutExtension}.jpg")
            if (imgFile.exists()) {
                val bitmap = decodeSampledBitmapFromFile(imgFile.absolutePath, 400, 400)
                if (bitmap != null) {
                    ivCardPhoto.setImageBitmap(bitmap)
                    ivCardPhoto.visibility = View.VISIBLE
                    tvLetter.visibility = View.GONE
                } else {
                    ivCardPhoto.visibility = View.GONE
                    tvLetter.visibility = View.VISIBLE
                }
            } else {
                ivCardPhoto.visibility = View.GONE
                tvLetter.visibility = View.VISIBLE
            }

            if (favorites.contains(file.name)) {
                tvStar.text = "★"
                tvStar.setTextColor(Color.parseColor("#FFD700"))
            } else {
                tvStar.text = "☆"
                tvStar.setTextColor(Color.parseColor("#8B949E"))
            }
            tvStar.setOnClickListener { toggleFavorite(file) }

            val isPlaying = currentPlayingFile?.absolutePath == file.absolutePath
            if (isPlaying) {
                btnPlay.setImageResource(android.R.drawable.ic_media_pause)
                card.setCardBackgroundColor(Color.parseColor("#1F4E79"))
                card.setStrokeColor(Color.parseColor("#00E5A0"))
                card.setStrokeWidth(4)
            } else {
                btnPlay.setImageResource(android.R.drawable.ic_media_play)
                card.setCardBackgroundColor(Color.parseColor("#12161F"))
                card.setStrokeColor(Color.parseColor("#1F4E79"))
                card.setStrokeWidth(1)
            }

            if (!isPlaying) {
                v.findViewById<ProgressBar>(R.id.pbCardProgress)?.visibility = View.GONE
                v.findViewById<TextView>(R.id.tvPlayTime)?.visibility = View.GONE
            }

            btnPlay.setOnClickListener {
                if (isPlaying) stopPlayback() else playVoice(file)
            }

            btnAddPhoto.setOnClickListener {
                editingVoiceFile = file
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE); type = "image/*"
                }
                startActivityForResult(intent, PICK_IMAGE_REQ)
            }

            btnDelete.setOnClickListener {
                AlertDialog.Builder(this@GucciVoiceActivity).setTitle("Delete Voice").setMessage("Delete $displayName?")
                    .setPositiveButton("Yes") { _, _ ->
                        VoiceDataHelper.deleteVoice(file)
                        if (imgFile.exists()) imgFile.delete()
                        loadVoices()
                    }
                    .setNegativeButton("No", null).show()
            }

            return v
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/GucciVoiceService.kt << 'EOF'
package com.example.shtile

import android.Manifest
import android.app.*
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.PixelFormat
import android.media.*
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import android.util.Log
import android.view.*
import android.view.inputmethod.InputMethodManager
import android.widget.*
import androidx.appcompat.view.ContextThemeWrapper
import androidx.core.content.ContextCompat
import com.google.android.material.card.MaterialCardView
import com.google.android.material.materialswitch.MaterialSwitch
import java.io.File
import java.util.Locale

class GucciVoiceService : Service(), TextToSpeech.OnInitListener {
    private lateinit var windowManager: WindowManager
    private var overlayView: View? = null
    private var bubbleView: View? = null
    private var tts: TextToSpeech? = null
    private var isInjectOn = false
    private var isLiveOn = false
    private var audioRecord: AudioRecord? = null
    private var liveOutput: DualAudioOutput? = null
    private var liveThread: Thread? = null
    private var pitchSemitones = 0f
    private var echoMs = 0
    private val liveEchoState = VoiceProcessor.EchoState()
    private var mediaPlayer: MediaPlayer? = null
    private var voices: List<File> = emptyList()
    private var gridAdapter: VoiceGridAdapter? = null
    private var params: WindowManager.LayoutParams? = null
    private var pbPlayback: ProgressBar? = null
    private var tvVolume: TextView? = null
    private var tvFloaterTime: TextView? = null
    private var tvNowPlaying: TextView? = null
    private var volumeLevel = 1.0f
    private var isPaused = false

    private var currentPlayingDuration: Int = 0
    private var currentPlaybackStartTime: Long = 0L
    private var currentPlayingName: String? = null

    private val progressHandler = Handler(Looper.getMainLooper())
    private var progressRunnable: Runnable? = null

    private val prefs by lazy { getSharedPreferences("VoicePrefs", Context.MODE_PRIVATE) }
    private val favorites: Set<String> get() = try { prefs.getStringSet("favorites", emptySet()) ?: emptySet() } catch (e: Exception) { emptySet() }

    private val volumePrefListener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
        if (key == "voice_volume") {
            val v = prefs.getInt("voice_volume", 100).coerceIn(0, 200)
            volumeLevel = v / 100f
            overlayView?.findViewById<SeekBar>(R.id.sbVolume)?.progress = v
            tvVolume?.text = "$v%"
        }
    }

    private var selectedVoiceId = EdgeTtsHelper.ALL_VOICES[0].id
    private var selectedPitch = EdgeTtsHelper.ALL_VOICES[0].pitchHz
    private var selectedRate  = EdgeTtsHelper.ALL_VOICES[0].ratePercent

    private var speechRecognizer: SpeechRecognizer? = null
    private var isLiveVoiceActive = false
    private var liveVoiceHandler: Handler? = null

    override fun onCreate() {
        super.onCreate()
        try {
            val saved = prefs.getInt("voice_volume", 100).coerceIn(0, 200)
            volumeLevel = saved / 100f
            prefs.registerOnSharedPreferenceChangeListener(volumePrefListener)
            startForegroundServiceNotification()
            tts = TextToSpeech(this, this)
            windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
            if (Settings.canDrawOverlays(this)) showFloaterSafely()
            else { Toast.makeText(this, "Overlay Permission missing", Toast.LENGTH_SHORT).show(); stopSelf() }
        } catch (e: Exception) {
            Toast.makeText(this, "Service Error: ${e.message}", Toast.LENGTH_LONG).show(); stopSelf()
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    private fun startForegroundServiceNotification() {
        val ch = "gucci_voice_channel"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(NotificationChannel(ch, "Gucci Voices", NotificationManager.IMPORTANCE_MIN))
            val n = Notification.Builder(this, ch).setContentTitle("Gucci Voices Active").setSmallIcon(android.R.drawable.ic_btn_speak_now).build()
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    val hasMic = ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                    if (hasMic) startForeground(99, n, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE or android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
                    else startForeground(99, n, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
                } else startForeground(99, n)
            } catch (_: Exception) { try { startForeground(99, n) } catch (_: Exception) {} }
        }
    }

    private fun showFloaterSafely() {
        try {
            val ctx = ContextThemeWrapper(this, R.style.AppTheme)
            overlayView = LayoutInflater.from(ctx).inflate(R.layout.overlay_gucci_voice, null)
            params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.WRAP_CONTENT, WindowManager.LayoutParams.WRAP_CONTENT,
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT
            ).apply { gravity = Gravity.TOP or Gravity.START; x = 50; y = 150 }
            windowManager.addView(overlayView, params)

            overlayView?.findViewById<View>(R.id.dragHandleTop)?.let { setupDrag(it, overlayView!!, params!!) }
            overlayView?.findViewById<ImageButton>(R.id.btnClose)?.setOnClickListener { stopAudioRouting(); stopSelf() }
            overlayView?.findViewById<ImageButton>(R.id.btnMinimize)?.setOnClickListener { minimizeFloater(params!!) }

            val swInject = overlayView?.findViewById<MaterialSwitch>(R.id.swInject)
            val tvCopy = overlayView?.findViewById<TextView>(R.id.tvCopyMixer)
            tvCopy?.visibility = View.GONE
            swInject?.setOnCheckedChangeListener(null)
            swInject?.isChecked = isInjectOn

            swInject?.setOnCheckedChangeListener { _, on ->
                isInjectOn = on
                if (on) {
                    AudioRouter.enable(this) { ok, msg ->
                        Toast.makeText(this, msg, Toast.LENGTH_LONG).show()
                        if (!ok) {
                            swInject.isChecked = false
                            isInjectOn = false
                        }
                    }
                } else {
                    AudioRouter.disable(this)
                    Toast.makeText(this, "Mic injection OFF", Toast.LENGTH_SHORT).show()
                }
            }

            val tabCards = overlayView?.findViewById<LinearLayout>(R.id.tabCards)
            val tabType = overlayView?.findViewById<LinearLayout>(R.id.tabType)
            val tabLive = overlayView?.findViewById<LinearLayout>(R.id.tabLive)
            val pageCards = overlayView?.findViewById<LinearLayout>(R.id.pageCards)
            val pageType = overlayView?.findViewById<LinearLayout>(R.id.pageType)
            val pageLive = overlayView?.findViewById<LinearLayout>(R.id.pageLive)

            pbPlayback = overlayView?.findViewById(R.id.pbPlayback)
            tvFloaterTime = overlayView?.findViewById(R.id.tvFloaterTime)
            tvNowPlaying = overlayView?.findViewById(R.id.tvNowPlaying)

            if (currentPlayingName != null && currentPlayingDuration > 0) {
                tvNowPlaying?.text = "▶ $currentPlayingName"
                val offset = (System.currentTimeMillis() - currentPlaybackStartTime).toInt()
                if (offset < currentPlayingDuration) {
                    pbPlayback?.visibility = View.VISIBLE
                    tvFloaterTime?.visibility = View.VISIBLE
                    startProgressBar(currentPlayingDuration, offset)
                } else {
                    stopPlayback()
                }
            } else {
                pbPlayback?.visibility = View.INVISIBLE
                tvFloaterTime?.visibility = View.GONE
                tvNowPlaying?.text = "No sound playing"
            }

            tvVolume = overlayView?.findViewById(R.id.tvVolume)
            val sbVolume = overlayView?.findViewById<SeekBar>(R.id.sbVolume)
            val savedPercent = prefs.getInt("voice_volume", 100).coerceIn(0, 200)
            volumeLevel = savedPercent / 100f
            sbVolume?.progress = savedPercent
            tvVolume?.text = "$savedPercent%"

            sbVolume?.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(seekBar: SeekBar?, progress: Int, fromUser: Boolean) {
                    volumeLevel = progress / 100f
                    tvVolume?.text = "$progress%"
                    if (fromUser) {
                        prefs.edit().putInt("voice_volume", progress).apply()
                        val mp = mediaPlayer
                        if (mp != null && mp.isPlaying) {
                            val actualVol = Math.min(volumeLevel, 1.0f)
                            try { mp.setVolume(actualVol, actualVol) } catch (_: Exception) {}
                        }
                    }
                }
                override fun onStartTrackingTouch(seekBar: SeekBar?) {}
                override fun onStopTrackingTouch(seekBar: SeekBar?) {}
            })

            fun reset() {
                pageCards?.visibility = View.GONE; pageType?.visibility = View.GONE; pageLive?.visibility = View.GONE
                tabCards?.setBackgroundColor(0x00000000); tabType?.setBackgroundColor(0x00000000); tabLive?.setBackgroundColor(0x00000000)
            }
            tabCards?.setOnClickListener { reset(); pageCards?.visibility = View.VISIBLE; tabCards?.setBackgroundResource(R.drawable.bg_box_dark) }
            tabType?.setOnClickListener { reset(); pageType?.visibility = View.VISIBLE; tabType?.setBackgroundResource(R.drawable.bg_box_dark) }
            tabLive?.setOnClickListener { reset(); pageLive?.visibility = View.VISIBLE; tabLive?.setBackgroundResource(R.drawable.bg_box_dark) }

            val spinner = overlayView?.findViewById<Spinner>(R.id.spinnerVoiceSelectFloater)
            spinner?.adapter = ArrayAdapter(this, android.R.layout.simple_spinner_dropdown_item, EdgeTtsHelper.displayLabels())
            spinner?.onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
                override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) {
                    val v = EdgeTtsHelper.ALL_VOICES[position]
                    selectedVoiceId = v.id; selectedPitch = v.pitchHz; selectedRate = v.ratePercent
                }
                override fun onNothingSelected(parent: AdapterView<*>?) {}
            }

            val gridView = overlayView?.findViewById<GridView>(R.id.lvVoicesFloater)
            if (gridAdapter == null) {
                Thread {
                    loadVoices()
                    Handler(Looper.getMainLooper()).post {
                        gridAdapter = VoiceGridAdapter(voices, ctx) { file -> playVoice(file) }
                        gridView?.adapter = gridAdapter
                        gridView?.setOnItemClickListener { _, _, pos, _ -> if (pos in voices.indices) playVoice(voices[pos]) }
                    }
                }.start()
            } else {
                gridView?.adapter = gridAdapter
                gridView?.setOnItemClickListener { _, _, pos, _ -> if (pos in voices.indices) playVoice(voices[pos]) }
            }

            overlayView?.findViewById<Button>(R.id.btnOverlayRefresh)?.setOnClickListener {
                Thread {
                    loadVoices()
                    Handler(Looper.getMainLooper()).post {
                        val playingPath = gridAdapter?.playingFilePath
                        gridAdapter = VoiceGridAdapter(voices, ctx) { file -> playVoice(file) }
                        gridAdapter?.playingFilePath = playingPath
                        gridView?.adapter = gridAdapter
                        Toast.makeText(this, "Refreshed", Toast.LENGTH_SHORT).show()
                    }
                }.start()
            }

            val pauseBtn = overlayView?.findViewById<Button>(R.id.btnOverlayPause)
            pauseBtn?.text = if (isPaused) "RESUME" else "PAUSE"
            pauseBtn?.setOnClickListener { togglePauseResume() }

            val etType = overlayView?.findViewById<EditText>(R.id.etTypeHere)
            etType?.setOnFocusChangeListener { _, hasFocus ->
                if (hasFocus) {
                    params!!.flags = params!!.flags and WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE.inv()
                    windowManager.updateViewLayout(overlayView, params)
                    (getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager).showSoftInput(etType, InputMethodManager.SHOW_IMPLICIT)
                } else {
                    params!!.flags = params!!.flags or WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
                    windowManager.updateViewLayout(overlayView, params)
                }
            }
            overlayView?.findViewById<Button>(R.id.btnOverlaySend)?.setOnClickListener {
                val txt = etType?.text.toString(); if (txt.isNotEmpty()) generateAndPlayNativeOverlay(txt)
            }
            overlayView?.findViewById<Button>(R.id.btnOverlaySave)?.setOnClickListener {
                val txt = etType?.text.toString(); if (txt.isNotEmpty()) { generateAndSaveNativeOverlay(txt); etType?.text?.clear() }
            }

            val swLive = overlayView?.findViewById<MaterialSwitch>(R.id.swLiveMic)
            swLive?.isChecked = isLiveOn
            swLive?.setOnCheckedChangeListener { _, on -> if (on) startLiveMic() else stopLiveMic() }

            overlayView?.findViewById<Button>(R.id.btnOverlayStop)?.setOnClickListener {
                stopPlayback(); stopLiveMic(); swLive?.isChecked = false
                Toast.makeText(this, "Stopped", Toast.LENGTH_SHORT).show()
            }
        } catch (e: Exception) {
            Toast.makeText(this, "Overlay Load Error: ${e.message}", Toast.LENGTH_LONG).show(); stopSelf()
        }
    }

    private fun resetPauseButton() {
        isPaused = false
        try { overlayView?.findViewById<Button>(R.id.btnOverlayPause)?.text = "PAUSE" } catch (_: Exception) {}
    }

    private fun togglePauseResume() {
        val pauseBtn = overlayView?.findViewById<Button>(R.id.btnOverlayPause) ?: return
        if (currentPlayingName == null && mediaPlayer == null) {
            Toast.makeText(this, "Nothing to pause", Toast.LENGTH_SHORT).show()
            return
        }
        if (isPaused) {
            if (isInjectOn) {
                AudioRouter.resumeAudio(this)
            } else {
                try { mediaPlayer?.start() } catch (_: Exception) {}
            }
            isPaused = false
            pauseBtn.text = "PAUSE"
        } else {
            if (isInjectOn) {
                AudioRouter.pauseAudio(this)
            } else {
                try { mediaPlayer?.pause() } catch (_: Exception) {}
            }
            isPaused = true
            pauseBtn.text = "RESUME"
        }
    }

    private fun loadVoices() {
        try {
            val all = VoiceDataHelper.getAllVoices(this)
            val favs = favorites
            voices = all.sortedWith(compareByDescending<File> { favs.contains(it.name) }.thenBy { it.name })
        } catch (_: Exception) { voices = emptyList() }
    }

    private fun toggleFavorite(file: File) {
        try {
            val favs = favorites.toMutableSet()
            if (favs.contains(file.name)) favs.remove(file.name) else favs.add(file.name)
            prefs.edit().putStringSet("favorites", favs).apply()
            loadVoices(); gridAdapter?.notifyDataSetChanged()
        } catch (_: Exception) {}
    }

    private fun stopAudioRouting() { AudioRouter.disable(this) }

    private fun playVoice(file: File) {
        // 🚀 Long songs allowed up to 100MB (was 30MB)
        if (file.length() > 100 * 1024 * 1024) {
            Handler(Looper.getMainLooper()).post {
                Toast.makeText(this, "Audio file is too large to inject safely (Max 100MB).", Toast.LENGTH_LONG).show()
                stopPlayback()
            }
            return
        }

        stopProgressBar()
        cancelMediaPlayer()
        resetPauseButton()
        currentPlayingName = file.nameWithoutExtension
        Handler(Looper.getMainLooper()).post { tvNowPlaying?.text = "▶ $currentPlayingName" }

        gridAdapter?.playingFilePath = file.absolutePath
        gridAdapter?.notifyDataSetChanged()

        if (volumeLevel <= 1.0f && !isInjectOn) {
            playDirect(file, file)
            return
        }

        pbPlayback?.visibility = View.VISIBLE
        pbPlayback?.progress = 0
        val thisFile = file
        Thread {
            val boostKey = "${file.nameWithoutExtension}_${(volumeLevel * 100).toInt()}_v3"
            val cachedPcm = File(cacheDir, "pcm_$boostKey.raw")

            // 🚀 Cache cleanup: agar purana cache 80MB se bada hai toh delete kar do
            if (cachedPcm.exists() && cachedPcm.length() > 80 * 1024 * 1024) {
                try { cachedPcm.delete() } catch (_: Exception) {}
            }

            val boosted: ShortArray
            val sr: Int
            if (cachedPcm.exists() && cachedPcm.lastModified() >= file.lastModified()) {
                val bytes = cachedPcm.readBytes()
                val sb = java.nio.ByteBuffer.wrap(bytes).order(java.nio.ByteOrder.LITTLE_ENDIAN).asShortBuffer()
                boosted = ShortArray(sb.remaining()).also { sb.get(it) }
                sr = 48000
            } else {
                val audio = MediaDecoder.decodeToPcm(file)
                if (audio == null) {
                    Handler(Looper.getMainLooper()).post {
                        Toast.makeText(this, "Decode failed", Toast.LENGTH_SHORT).show()
                        if (gridAdapter?.playingFilePath == thisFile.absolutePath) stopPlayback()
                    }
                    return@Thread
                }
                boosted = VoiceProcessor.applyBoost(audio.samples, volumeLevel)
                sr = audio.sampleRate
                val buf = java.nio.ByteBuffer.allocate(boosted.size * 2).order(java.nio.ByteOrder.LITTLE_ENDIAN)
                for (s in boosted) buf.putShort(s)
                try { cachedPcm.writeBytes(buf.array()) } catch (_: Exception) {}
            }

            val durationMs = ((boosted.size.toLong() * 1000) / sr).toInt()

            if (isInjectOn) {
                if (!AudioRouter.isActive()) {
                    Handler(Looper.getMainLooper()).post {
                        Toast.makeText(this, "Injector not running. Toggle INJECT off and on again.", Toast.LENGTH_LONG).show()
                        stopPlayback()
                    }
                    return@Thread
                }

                // 🚀 FIX: Stop previous audio before injecting new one
                AudioRouter.stopAudio(this)

                Handler(Looper.getMainLooper()).post {
                    try {
                        if (gridAdapter?.playingFilePath != thisFile.absolutePath) return@post
                        AudioRouter.injectAudio(this, boosted)
                        currentPlayingDuration = durationMs
                        currentPlaybackStartTime = System.currentTimeMillis()
                        startProgressBar(durationMs)
                    } catch (t: Throwable) {
                        Log.e("GucciVoiceService", "Inject error: ${t.message}")
                        Toast.makeText(this, "Inject error: ${t.message}", Toast.LENGTH_SHORT).show()
                        stopPlayback()
                    }
                }
            } else {
                val boostFile = File(cacheDir, "boost_$boostKey.wav")
                if (!boostFile.exists() || boostFile.lastModified() < file.lastModified()) {
                    VoiceProcessor.saveWav(boostFile, boosted, sr)
                }
                Handler(Looper.getMainLooper()).post {
                    if (gridAdapter?.playingFilePath == thisFile.absolutePath) {
                        playDirect(boostFile, thisFile)
                    }
                }
            }
        }.start()
    }

    private fun cancelMediaPlayer() {
        val mp = mediaPlayer
        mediaPlayer = null
        try { mp?.setOnCompletionListener(null); mp?.stop(); mp?.release() } catch (_: Exception) {}
    }

    private fun playDirect(fileToPlay: File, originalRef: File) {
        cancelMediaPlayer()
        val mp = MediaPlayer()
        mediaPlayer = mp
        try {
            mp.setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build())
            mp.setDataSource(fileToPlay.absolutePath)
            if (volumeLevel <= 1.0f) mp.setVolume(volumeLevel, volumeLevel) else mp.setVolume(1.0f, 1.0f)
            mp.setOnCompletionListener {
                if (mediaPlayer === mp && gridAdapter?.playingFilePath == originalRef.absolutePath) stopPlayback()
            }
            mp.setOnPreparedListener { p ->
                if (mediaPlayer !== mp) { try { p.release() } catch (_: Exception) {} ; return@setOnPreparedListener }
                p.start()
                currentPlayingDuration = p.duration
                currentPlaybackStartTime = System.currentTimeMillis()
                startProgressBar(p.duration)
            }
            mp.prepareAsync()
        } catch (e: Exception) {
            stopPlayback()
        }
    }

    private fun startProgressBar(durationMs: Int, startOffset: Int = 0) {
        stopProgressBar()
        if (durationMs <= 0) return
        pbPlayback?.visibility = View.VISIBLE
        tvFloaterTime?.visibility = View.VISIBLE
        pbPlayback?.max = durationMs
        pbPlayback?.progress = startOffset

        var elapsed = startOffset

        progressRunnable = object : Runnable {
            override fun run() {
                if (isPaused) {
                    progressHandler.postDelayed(this, 100)
                    return
                }
                if (mediaPlayer?.isPlaying == true) {
                    val curr = mediaPlayer!!.currentPosition
                    pbPlayback?.progress = curr

                    val currSec = curr / 1000
                    val totalSec = durationMs / 1000
                    val timeStr = String.format("%d:%02d / %d:%02d", currSec / 60, currSec % 60, totalSec / 60, totalSec % 60)
                    tvFloaterTime?.text = timeStr

                    val gridView = overlayView?.findViewById<GridView>(R.id.lvVoicesFloater)
                    if (gridView != null) {
                        for (i in 0 until gridView.childCount) {
                            val child = gridView.getChildAt(i)
                            if (child.tag == gridAdapter?.playingFilePath) {
                                child.findViewById<ProgressBar>(R.id.pbMiniProgress)?.let {
                                    it.max = durationMs
                                    it.progress = curr
                                    it.visibility = View.VISIBLE
                                }
                                child.findViewById<TextView>(R.id.tvTimeMini)?.let {
                                    it.text = timeStr
                                    it.visibility = View.VISIBLE
                                }
                            }
                        }
                    }

                    progressHandler.postDelayed(this, 100)
                } else if (isInjectOn && elapsed < durationMs) {
                    elapsed += 100
                    pbPlayback?.progress = elapsed

                    val currSec = elapsed / 1000
                    val totalSec = durationMs / 1000
                    val timeStr = String.format("%d:%02d / %d:%02d", currSec / 60, currSec % 60, totalSec / 60, totalSec % 60)
                    tvFloaterTime?.text = timeStr

                    val gridView = overlayView?.findViewById<GridView>(R.id.lvVoicesFloater)
                    if (gridView != null) {
                        for (i in 0 until gridView.childCount) {
                            val child = gridView.getChildAt(i)
                            if (child.tag == gridAdapter?.playingFilePath) {
                                child.findViewById<ProgressBar>(R.id.pbMiniProgress)?.let {
                                    it.max = durationMs
                                    it.progress = elapsed
                                    it.visibility = View.VISIBLE
                                }
                                child.findViewById<TextView>(R.id.tvTimeMini)?.let {
                                    it.text = timeStr
                                    it.visibility = View.VISIBLE
                                }
                            }
                        }
                    }

                    progressHandler.postDelayed(this, 100)
                } else {
                    pbPlayback?.visibility = View.INVISIBLE
                    tvFloaterTime?.visibility = View.GONE

                    if (gridAdapter?.playingFilePath != null) {
                        stopPlayback()
                    }
                }
            }
        }
        progressHandler.post(progressRunnable!!)
    }

    private fun stopProgressBar() {
        progressRunnable?.let { progressHandler.removeCallbacks(it) }
        progressRunnable = null
        pbPlayback?.visibility = View.INVISIBLE
        tvFloaterTime?.visibility = View.GONE
        pbPlayback?.progress = 0
    }

    private fun generateAndPlayNativeOverlay(text: String) {
        Toast.makeText(this, "Generating voice...", Toast.LENGTH_SHORT).show()
        val tempFile = File(cacheDir, "temp_overlay.wav")
        val params = Bundle()
        params.putString(TextToSpeech.Engine.KEY_PARAM_UTTERANCE_ID, "play_id")

        tts?.setOnUtteranceProgressListener(object : android.speech.tts.UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {}
            override fun onDone(utteranceId: String?) {
                if (utteranceId == "play_id") {
                    Handler(Looper.getMainLooper()).post { playVoice(tempFile) }
                }
            }
            override fun onError(utteranceId: String?) {
                Handler(Looper.getMainLooper()).post { Toast.makeText(this@GucciVoiceService, "TTS Error", Toast.LENGTH_SHORT).show() }
            }
        })
        tts?.synthesizeToFile(text, params, tempFile, "play_id")
    }

    private fun generateAndSaveNativeOverlay(text: String) {
        Toast.makeText(this, "Saving...", Toast.LENGTH_SHORT).show()
        val voiceName = "NativeTTS_${System.currentTimeMillis()}.wav"
        val file = File(VoiceDataHelper.getVoicesDir(this), voiceName)
        val params = Bundle()
        params.putString(TextToSpeech.Engine.KEY_PARAM_UTTERANCE_ID, "save_id")

        tts?.setOnUtteranceProgressListener(object : android.speech.tts.UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {}
            override fun onDone(utteranceId: String?) {
                if (utteranceId == "save_id") {
                    loadVoices()
                    Handler(Looper.getMainLooper()).post { gridAdapter?.notifyDataSetChanged(); Toast.makeText(this@GucciVoiceService, "Saved!", Toast.LENGTH_SHORT).show() }
                }
            }
            override fun onError(utteranceId: String?) {
                Handler(Looper.getMainLooper()).post { Toast.makeText(this@GucciVoiceService, "Save Error", Toast.LENGTH_SHORT).show() }
            }
        })
        tts?.synthesizeToFile(text, params, file, "save_id")
    }

    private fun startLiveMic() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            Toast.makeText(this, "Grant Microphone permission first!", Toast.LENGTH_LONG).show()
            return
        }
        if (!SpeechRecognizer.isRecognitionAvailable(this)) {
            Toast.makeText(this, "Speech recognition not available", Toast.LENGTH_LONG).show()
            return
        }

        isLiveOn = true
        isLiveVoiceActive = true
        liveVoiceHandler = Handler(Looper.getMainLooper())

        Handler(Looper.getMainLooper()).post {
            try {
                speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this)
                speechRecognizer?.setRecognitionListener(object : RecognitionListener {
                    override fun onReadyForSpeech(params: Bundle?) {}
                    override fun onBeginningOfSpeech() {}
                    override fun onRmsChanged(rmsdB: Float) {}
                    override fun onBufferReceived(buffer: ByteArray?) {}
                    override fun onEndOfSpeech() {}
                    override fun onError(error: Int) {
                        if (isLiveVoiceActive) liveVoiceHandler?.postDelayed({ restartListening() }, 500)
                    }
                    override fun onResults(results: Bundle?) {
                        val text = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull()
                        if (!text.isNullOrBlank() && isLiveVoiceActive) speakWithNative(text)
                        if (isLiveVoiceActive) liveVoiceHandler?.postDelayed({ restartListening() }, 200)
                    }
                    override fun onPartialResults(partialResults: Bundle?) {}
                    override fun onEvent(eventType: Int, params: Bundle?) {}
                })
                restartListening()
                Toast.makeText(this, "Live mode ON — speak now", Toast.LENGTH_SHORT).show()
            } catch (e: Exception) {
                stopLiveMic()
            }
        }
    }

    private fun restartListening() {
        if (!isLiveVoiceActive) return
        try {
            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-US")
                putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, false)
                putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
                putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, 1000)
                putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS, 1000)
            }
            speechRecognizer?.startListening(intent)
        } catch (_: Exception) {}
    }

    private fun speakWithNative(text: String) {
        val tempFile = File(cacheDir, "live_tts_${System.currentTimeMillis()}.wav")
        val params = Bundle()
        val id = "live_${System.currentTimeMillis()}"
        params.putString(TextToSpeech.Engine.KEY_PARAM_UTTERANCE_ID, id)

        tts?.setOnUtteranceProgressListener(object : android.speech.tts.UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {}
            override fun onDone(utteranceId: String?) {
                if (utteranceId == id) {
                    Handler(Looper.getMainLooper()).post {
                        if (isLiveVoiceActive) playVoice(tempFile)
                    }
                }
            }
            override fun onError(utteranceId: String?) {}
        })
        tts?.synthesizeToFile(text, params, tempFile, id)
    }

    private fun stopLiveMic() {
        isLiveOn = false
        isLiveVoiceActive = false
        liveVoiceHandler?.removeCallbacksAndMessages(null)
        liveVoiceHandler = null

        Handler(Looper.getMainLooper()).post {
            try {
                speechRecognizer?.stopListening(); speechRecognizer?.cancel(); speechRecognizer?.destroy()
            } catch (_: Exception) {}
            speechRecognizer = null
        }

        liveThread?.join(500); liveThread = null
        try { audioRecord?.stop(); audioRecord?.release() } catch (_: Exception) {}
        audioRecord = null
        try { liveOutput?.stop() } catch (_: Exception) {}
        liveOutput = null
    }

    private fun minimizeFloater(currentParams: WindowManager.LayoutParams) {
        overlayView?.let { runCatching { windowManager.removeView(it) } }; overlayView = null
        val b = LayoutInflater.from(this).inflate(R.layout.overlay_bubble, null)
        val bp = WindowManager.LayoutParams(100, 100,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT)
        bp.gravity = Gravity.TOP or Gravity.START; bp.x = currentParams.x; bp.y = currentParams.y
        var dragging = false; var ix = 0; var iy = 0; var tx = 0f; var ty = 0f
        b.setOnTouchListener { _, e ->
            when (e.action) {
                MotionEvent.ACTION_DOWN -> { ix = bp.x; iy = bp.y; tx = e.rawX; ty = e.rawY; dragging = false; true }
                MotionEvent.ACTION_MOVE -> { val dx = e.rawX - tx; val dy = e.rawY - ty; if (Math.abs(dx) > 10 || Math.abs(dy) > 10) dragging = true; if (dragging) { bp.x = ix + dx.toInt(); bp.y = iy + dy.toInt(); windowManager.updateViewLayout(b, bp) }; true }
                MotionEvent.ACTION_UP -> { if (!dragging) { windowManager.removeView(b); bubbleView = null; showFloaterSafely() }; true }
                else -> false
            }
        }
        bubbleView = b; windowManager.addView(b, bp)
    }

    private fun setupDrag(handle: View, root: View, params: WindowManager.LayoutParams) {
        handle.setOnTouchListener(object : View.OnTouchListener {
            var ix = 0; var iy = 0; var tx = 0f; var ty = 0f
            override fun onTouch(v: View, e: MotionEvent): Boolean {
                when (e.action) {
                    MotionEvent.ACTION_DOWN -> { ix = params.x; iy = params.y; tx = e.rawX; ty = e.rawY; return true }
                    MotionEvent.ACTION_MOVE -> { params.x = ix + (e.rawX - tx).toInt(); params.y = iy + (e.rawY - ty).toInt(); windowManager.updateViewLayout(root, params); return true }
                }
                return false
            }
        })
    }

    private fun stopPlayback() {
        cancelMediaPlayer()
        try { AudioRouter.stopAudio(this) } catch (_: Exception) {}
        stopProgressBar()
        resetPauseButton()

        currentPlayingDuration = 0
        currentPlaybackStartTime = 0L
        currentPlayingName = null

        tvNowPlaying?.text = "No sound playing"
        gridAdapter?.playingFilePath = null
        gridAdapter?.notifyDataSetChanged()
    }

    override fun onInit(status: Int) { if (status == TextToSpeech.SUCCESS) { tts?.language = Locale.US } }

    override fun onDestroy() {
        super.onDestroy()
        try { prefs.unregisterOnSharedPreferenceChangeListener(volumePrefListener) } catch (_: Exception) {}
        stopPlayback(); stopLiveMic(); tts?.shutdown()
        overlayView?.let { runCatching { windowManager.removeView(it) } }
        bubbleView?.let { runCatching { windowManager.removeView(it) } }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun decodeSampledBitmapFromFile(filePath: String, reqWidth: Int, reqHeight: Int): Bitmap? {
        val options = BitmapFactory.Options()
        options.inJustDecodeBounds = true
        BitmapFactory.decodeFile(filePath, options)
        options.inSampleSize = calculateInSampleSize(options, reqWidth, reqHeight)
        options.inJustDecodeBounds = false
        return BitmapFactory.decodeFile(filePath, options)
    }

    private fun calculateInSampleSize(options: BitmapFactory.Options, reqWidth: Int, reqHeight: Int): Int {
        val (height: Int, width: Int) = options.outHeight to options.outWidth
        var inSampleSize = 1
        if (height > reqHeight || width > reqWidth) {
            val halfHeight: Int = height / 2
            val halfWidth: Int = width / 2
            while ((halfHeight / inSampleSize) >= reqHeight && (halfWidth / inSampleSize) >= reqWidth) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }

    inner class VoiceGridAdapter(private val items: List<File>, private val ctx: Context, private val onPlay: (File) -> Unit) : BaseAdapter() {
        var playingFilePath: String? = null
        override fun getCount() = items.size
        override fun getItem(p: Int) = items[p]
        override fun getItemId(p: Int) = p.toLong()
        override fun getView(p: Int, cv: View?, parent: ViewGroup): View {
            val v = cv ?: LayoutInflater.from(ctx).inflate(R.layout.item_voice_card_mini, parent, false)
            val card = v as MaterialCardView
            val f = items[p]; val name = f.nameWithoutExtension.ifEmpty { "Sound" }

            v.tag = f.absolutePath

            val ivMini = v.findViewById<ImageView>(R.id.ivCardPhotoMini)
            val tvLetter = v.findViewById<TextView>(R.id.tvLetterMini)
            val pbProgress = v.findViewById<ProgressBar>(R.id.pbMiniProgress)
            val tvTime = v.findViewById<TextView>(R.id.tvTimeMini)

            tvLetter?.text = name.take(1).uppercase()
            v.findViewById<TextView>(R.id.tvNameMini)?.text = if (name.length > 15) name.take(15) + ".." else name

            val imgFile = File(f.parentFile, "${f.nameWithoutExtension}.jpg")
            if (imgFile.exists()) {
                val bitmap = decodeSampledBitmapFromFile(imgFile.absolutePath, 150, 150)
                if (bitmap != null) {
                    ivMini?.setImageBitmap(bitmap); ivMini?.visibility = View.VISIBLE; tvLetter?.visibility = View.GONE
                } else { ivMini?.visibility = View.GONE; tvLetter?.visibility = View.VISIBLE }
            } else { ivMini?.visibility = View.GONE; tvLetter?.visibility = View.VISIBLE }

            val isPlaying = f.absolutePath == playingFilePath
            if (isPlaying) {
                card.setCardBackgroundColor(Color.parseColor("#1F4E79"))
                card.setStrokeColor(Color.parseColor("#00E5A0"))
                card.setStrokeWidth(4); card.cardElevation = 12f
                pbProgress?.visibility = View.VISIBLE; tvTime?.visibility = View.VISIBLE

                val mp = mediaPlayer
                if (mp != null && mp.isPlaying) {
                    pbProgress?.max = mp.duration
                    pbProgress?.progress = mp.currentPosition
                    val curr = mp.currentPosition / 1000
                    val total = mp.duration / 1000
                    tvTime?.text = String.format("%d:%02d / %d:%02d", curr / 60, curr % 60, total / 60, total % 60)
                } else if (currentPlayingDuration > 0) {
                    val offset = (System.currentTimeMillis() - currentPlaybackStartTime).toInt()
                    pbProgress?.max = currentPlayingDuration
                    pbProgress?.progress = offset
                    val curr = offset / 1000
                    val total = currentPlayingDuration / 1000
                    tvTime?.text = String.format("%d:%02d / %d:%02d", curr / 60, curr % 60, total / 60, total % 60)
                }
            } else {
                card.setCardBackgroundColor(Color.parseColor("#12161F"))
                card.setStrokeColor(Color.parseColor("#1F4E79"))
                card.setStrokeWidth(2); card.cardElevation = 2f
                pbProgress?.visibility = View.GONE; tvTime?.visibility = View.GONE
            }

            val playBtn = v.findViewById<ImageView>(R.id.btnPlayMini)
            if (isPlaying) playBtn.setImageResource(android.R.drawable.ic_media_pause)
            else playBtn.setImageResource(android.R.drawable.ic_media_play)
            playBtn.setColorFilter(Color.parseColor("#00E5A0"))
            playBtn.setOnClickListener { onPlay(f) }
            val star = v.findViewById<TextView>(R.id.tvStarMini)
            star?.apply {
                if (favorites.contains(f.name)) { text = "★"; setTextColor(Color.parseColor("#FFD700")) }
                else { text = "☆"; setTextColor(Color.parseColor("#8B949E")) }
                setOnClickListener { toggleFavorite(f) }
            }
            return v
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/TransparentActivity.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
class TransparentActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val i = Intent(this, FloaterOverlayService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) { startForegroundService(i) } else { startService(i) }
        finish()
    }
}
EOF

cat > app/src/main/java/com/example/shtile/TransparentVoiceActivity.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
class TransparentVoiceActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val i = Intent(this, GucciVoiceService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) { startForegroundService(i) } else { startService(i) }
        finish()
    }
}
EOF
cat > app/src/main/java/com/example/shtile/TransparentVoiceActivity.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
class TransparentVoiceActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val i = Intent(this, GucciVoiceService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) { startForegroundService(i) } else { startService(i) }
        finish()
    }
}
EOF

cat > app/src/main/java/com/example/shtile/PackageReceiver.kt << 'EOF'
package com.example.shtile
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import java.io.DataOutputStream
class PackageReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_PACKAGE_ADDED) {
            if (intent.getBooleanExtra(Intent.EXTRA_REPLACING, false)) return
            val pkg = intent.data?.encodedSchemeSpecificPart ?: return
            val prefs = context.getSharedPreferences("HidePrefs", Context.MODE_PRIVATE)
            if (prefs.getBoolean("is_pay_hidden", false) && (prefs.getStringSet("safe_apps", emptySet()) ?: emptySet()).contains(pkg)) {
                val pendingResult = goAsync()
                Thread { try { val p = Runtime.getRuntime().exec("su"); val os = DataOutputStream(p.outputStream); os.writeBytes("pm hide $pkg; pm disable-user --user 0 $pkg\n"); os.writeBytes("exit\n"); os.flush(); os.close(); p.waitFor() } catch (e: Exception) {} finally { pendingResult.finish() } }.start()
            }
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/SecurityUtils.kt << 'EOF'
package com.example.shtile

import android.content.Context
import android.os.Build
import android.os.Debug
import android.widget.Toast
import java.io.File

object SecurityUtils {

    private const val BYPASS_SECURITY = false

    fun runSecurityChecks(context: Context): Boolean {
        if (BYPASS_SECURITY) return true

        // ❌ Signature verification REMOVED — taaki external xprotection/re-sign ho sake
        if (isDebuggerConnected()) { fail(context, "Debugger detected"); return false }
        if (isFridaDetected()) { fail(context, "Frida hook detected"); return false }
        if (isEmulator()) { fail(context, "Emulator not supported"); return false }

        return true
    }

    // Network capture/proxy blocking SecureHttp (NO_PROXY + strictTm) se hoti hai.
    // False-positive login errors avoid karne ke liye yahan true.
    fun isNetworkSafe(context: Context): Boolean = true

    private fun isDebuggerConnected(): Boolean =
        Debug.isDebuggerConnected() || Debug.waitingForDebugger()

    private fun isFridaDetected(): Boolean {
        try {
            val maps = File("/proc/self/maps").readText()
            val bad = listOf(
                "frida", "gum-js-loop", "linjector",
                "frida-agent", "frida-gadget", "re.frida"
            )
            if (bad.any { maps.contains(it, ignoreCase = true) }) return true
        } catch (_: Exception) {}

        try {
            File("/proc/self/task").listFiles()?.forEach { t ->
                val comm = File(t, "comm").readText().trim()
                if (comm.contains("gum-js-loop", true) ||
                    comm.contains("frida", true)) return true
            }
        } catch (_: Exception) {}

        if (File("/data/local/tmp/frida-server").exists() ||
            File("/data/local/tmp/re.frida.server").exists()) return true

        return false
    }

    private fun isEmulator(): Boolean {
        val fp = Build.FINGERPRINT ?: ""
        val model = Build.MODEL ?: ""
        val product = Build.PRODUCT ?: ""
        val hardware = Build.HARDWARE ?: ""

        if (hardware.contains("goldfish") ||
            hardware.contains("ranchu") ||
            hardware.contains("vbox86")) return true

        if (product.contains("sdk") ||
            product.contains("google_sdk") ||
            product.contains("emulator") ||
            product.contains("simulator")) return true

        if (model.contains("Emulator") ||
            model.contains("Android SDK built for x86") ||
            model.contains("google_sdk")) return true

        if (fp.contains("generic") &&
            (fp.contains("sdk") || fp.contains("emulator"))) return true

        try {
            val qemu = Class.forName("android.os.SystemProperties")
                .getMethod("get", String::class.java)
                .invoke(null, "ro.kernel.qemu") as String?
            if (qemu == "1") return true
        } catch (_: Throwable) {}

        if (File("/dev/socket/qemud").exists() ||
            File("/dev/qemu_pipe").exists()) return true

        return false
    }

    private fun fail(context: Context, msg: String) {
        val appCtx = context.applicationContext
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            Toast.makeText(appCtx, "🔒 Security: $msg", Toast.LENGTH_LONG).show()
            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                android.os.Process.killProcess(android.os.Process.myPid())
                System.exit(1)
            }, 1500)
        }
    }
}
EOF
cat > app/src/main/java/com/example/shtile/CoreTerminalActivity.kt << 'EOF'
package com.example.shtile

import android.graphics.Color
import android.graphics.Typeface
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.KeyEvent
import android.view.MotionEvent
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.button.MaterialButton
import com.google.android.material.materialswitch.MaterialSwitch
import com.termux.terminal.TerminalSession
import com.termux.terminal.TerminalSessionClient
import com.termux.view.TerminalView
import com.termux.view.TerminalViewClient
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.UUID

class CoreTerminalActivity : AppCompatActivity(), TerminalSessionClient {

    private var terminalSession: TerminalSession? = null
    private var terminalView: TerminalView? = null
    private lateinit var etInput: EditText
    private lateinit var btnSend: MaterialButton
    private lateinit var btnSaveConfig: MaterialButton
    private lateinit var btnStop: MaterialButton
    private lateinit var swAutoLicense: MaterialSwitch
    private lateinit var btnCtrl: MaterialButton
    private lateinit var btnAlt: MaterialButton

    private var ctrlMod = false
    private var altMod = false

    private var inputLog = JSONArray()
    private var lastInputTime = 0L
    private var sessionStartElapsed = 0L
    private var sessionGen = 0L
    @Volatile private var isRunning = false

    private val prefs by lazy { getSharedPreferences("GucciPrefs", MODE_PRIVATE) }
    private val ui = Handler(Looper.getMainLooper())

    // Keys handled directly by Termux TerminalView (not passed to onCodePoint).
    private val keySequenceMap = mapOf(
        KeyEvent.KEYCODE_DPAD_UP to "\u001b[A",
        KeyEvent.KEYCODE_DPAD_DOWN to "\u001b[B",
        KeyEvent.KEYCODE_DPAD_RIGHT to "\u001b[C",
        KeyEvent.KEYCODE_DPAD_LEFT to "\u001b[D",
        KeyEvent.KEYCODE_DEL to "\u007f",
        KeyEvent.KEYCODE_FORWARD_DEL to "\u001b[3~",
        KeyEvent.KEYCODE_ENTER to "\r",
        KeyEvent.KEYCODE_NUMPAD_ENTER to "\r",
        KeyEvent.KEYCODE_ESCAPE to "\u001b",
        KeyEvent.KEYCODE_TAB to "\t",
        KeyEvent.KEYCODE_MOVE_HOME to "\u001b[H",
        KeyEvent.KEYCODE_MOVE_END to "\u001b[F",
        KeyEvent.KEYCODE_PAGE_UP to "\u001b[5~",
        KeyEvent.KEYCODE_PAGE_DOWN to "\u001b[6~",
        KeyEvent.KEYCODE_INSERT to "\u001b[2~"
    )

    companion object {
        private const val CMD_DELAY_MS = 250L
        private const val READY_SETTLE_MS = 350L
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_core_terminal)

        terminalView     = findViewById(R.id.terminalView)
        etInput          = findViewById(R.id.etTerminalInput)
        btnSend          = findViewById(R.id.btnTerminalSend)
        btnSaveConfig    = findViewById(R.id.btnTerminalSaveConfig)
        btnStop          = findViewById(R.id.btnTerminalStop)
        swAutoLicense    = findViewById(R.id.swAutoLicense)
        btnCtrl          = findViewById(R.id.btnCtrl)
        btnAlt           = findViewById(R.id.btnAlt)

        swAutoLicense.isChecked = true

        btnSend.setOnClickListener { sendInput() }
        btnSaveConfig.setOnClickListener { saveConfig() }
        btnStop.setOnClickListener { stopProcess() }
        etInput.setOnEditorActionListener { _, _, _ -> sendInput(); true }

        findViewById<MaterialButton>(R.id.btnEsc).setOnClickListener { sendKey("\u001b", "Esc") }
        findViewById<MaterialButton>(R.id.btnTab).setOnClickListener { sendKey("\t", "Tab") }
        findViewById<MaterialButton>(R.id.btnPgUp).setOnClickListener { sendKey("\u001b[5~", "PgUp") }
        findViewById<MaterialButton>(R.id.btnPgDn).setOnClickListener { sendKey("\u001b[6~", "PgDn") }
        findViewById<MaterialButton>(R.id.btnHome).setOnClickListener { sendKey("\u001b[H", "Home") }
        findViewById<MaterialButton>(R.id.btnEnd).setOnClickListener { sendKey("\u001b[F", "End") }
        findViewById<MaterialButton>(R.id.btnIm).setOnClickListener { sendKey("\u001b[2~", "Ins") }

        btnCtrl.setOnClickListener {
            ctrlMod = !ctrlMod
            btnCtrl.setBackgroundColor(if (ctrlMod) Color.parseColor("#00E5A0") else Color.parseColor("#151A22"))
            btnCtrl.setTextColor(if (ctrlMod) Color.BLACK else Color.WHITE)
        }
        btnAlt.setOnClickListener {
            altMod = !altMod
            btnAlt.setBackgroundColor(if (altMod) Color.parseColor("#00E5A0") else Color.parseColor("#151A22"))
            btnAlt.setTextColor(if (altMod) Color.BLACK else Color.WHITE)
        }

        findViewById<MaterialButton>(R.id.btnArrowUp).setOnClickListener { sendArrow("\u001b[A", "↑") }
        findViewById<MaterialButton>(R.id.btnArrowDown).setOnClickListener { sendArrow("\u001b[B", "↓") }
        findViewById<MaterialButton>(R.id.btnArrowLeft).setOnClickListener { sendArrow("\u001b[D", "←") }
        findViewById<MaterialButton>(R.id.btnArrowRight).setOnClickListener { sendArrow("\u001b[C", "→") }
        findViewById<MaterialButton>(R.id.btnEnter).setOnClickListener { sendEnter() }

        setupTerminalView()
        startTerminalSession()
    }

    private fun setupTerminalView() {
        terminalView?.apply {
            setBackgroundColor(Color.parseColor("#000000"))
            setTextSize((11 * resources.displayMetrics.density).toInt())
            setTypeface(Typeface.MONOSPACE)
            isFocusable = true
            isFocusableInTouchMode = true

            setTerminalViewClient(object : TerminalViewClient {
                override fun onScale(scale: Float): Float = scale
                override fun onSingleTapUp(e: MotionEvent?) {}
                override fun shouldBackButtonBeMappedToEscape(): Boolean = false
                // false = original Termux behavior (TYPE_NULL), direct key events, less IME lag.
                override fun shouldEnforceCharBasedInput(): Boolean = false
                override fun shouldUseCtrlSpaceWorkaround(): Boolean = false
                override fun isTerminalViewSelected(): Boolean = true
                override fun copyModeChanged(copyMode: Boolean) {}
                override fun onKeyDown(keyCode: Int, e: KeyEvent?, session: TerminalSession?): Boolean = handleViewKeyDown(keyCode, e, session)
                override fun onKeyUp(keyCode: Int, e: KeyEvent?): Boolean = false
                override fun onLongPress(event: MotionEvent?): Boolean = false
                override fun readControlKey(): Boolean = ctrlMod
                override fun readAltKey(): Boolean = altMod
                override fun readShiftKey(): Boolean = false
                override fun readFnKey(): Boolean = false
                override fun onCodePoint(codePoint: Int, ctrlDown: Boolean, session: TerminalSession?): Boolean = handleViewCodePoint(codePoint, ctrlDown, session)
                override fun onEmulatorSet() {}
                override fun logError(tag: String?, message: String?) {}
                override fun logWarn(tag: String?, message: String?) {}
                override fun logInfo(tag: String?, message: String?) {}
                override fun logDebug(tag: String?, message: String?) {}
                override fun logVerbose(tag: String?, message: String?) {}
                override fun logStackTraceWithMessage(tag: String?, message: String?, e: Exception?) {}
                override fun logStackTrace(tag: String?, e: Exception?) {}
            })
        }
    }

    private fun waitForProcess(name: String, timeoutMs: Long): Boolean {
        return try {
            val loops = ((timeoutMs / 200L).coerceAtLeast(1L)).toInt()
            val safe = name.replace("'", "")
            val script = "i=0; while [ \$i -lt $loops ]; do (pidof '$safe' >/dev/null 2>&1 || ps -A 2>/dev/null | grep -q '[ /]$safe\$') && exit 0; sleep 0.2; i=\$((i+1)); done; exit 1"
            val p = ProcessBuilder("su", "-c", script).redirectErrorStream(true).start()
            p.inputStream.bufferedReader().readText()
            p.waitFor() == 0
        } catch (_: Throwable) { false }
    }

    private fun startTerminalSession() {
        isRunning = true
        btnSaveConfig.isEnabled = true
        btnSaveConfig.text = "💾 SAVE CONFIG"
        lastInputTime = System.currentTimeMillis()
        sessionStartElapsed = SystemClock.elapsedRealtime()
        val gen = ++sessionGen
        inputLog = JSONArray()

        try {
            val cfg = ToggleConfigManager.getToggle(this, "core")
            if (!cfg.optBoolean("enabled", true)) {
                Toast.makeText(this, "❌ Core disabled by Admin", Toast.LENGTH_LONG).show()
                isRunning = false; btnSaveConfig.isEnabled = true; return
            }
            val source = cfg.optString("source", "Gucci_core")
            val execName = cfg.optString("exec_name", "sys_core")
            val version = cfg.optInt("version", 0)

            val dec = RemoteAssetHelper.getBytes(this, source, version)
                ?: throw Exception("Download failed: $source")
            val cacheFile = File(cacheDir, "sys_core_dl")
            cacheFile.writeBytes(dec)

            val randDir = "/data/local/tmp/.w_${UUID.randomUUID().toString().replace("-", "")}"
            val destPath = "$randDir/$execName"
            val prep = ProcessBuilder("su", "-c",
                "mkdir -p '$randDir' && cp ${cacheFile.absolutePath} '$destPath' && chmod 777 '$destPath'")
                .redirectErrorStream(true).start()
            prep.waitFor()
            cacheFile.delete()

            val env = arrayOf(
                "TERM=xterm-256color",
                "HOME=/data/local/tmp",
                "PATH=/system/bin:/system/xbin:/sbin:/vendor/bin:/data/adb/magisk:/data/adb/ksu/bin:/data/adb/ap/bin",
                "ESCDELAY=25"
            )

            terminalSession = TerminalSession(
                "su",
                "/data/local/tmp",
                arrayOf("su"),
                env,
                2000,
                this
            )
            terminalView?.attachSession(terminalSession)
            terminalView?.requestFocus()

            // Fast launch: PTY queues input safely, no need for 1.2s blind wait.
            ui.postDelayed({
                if (isRunning && gen == sessionGen && terminalSession != null) {
                    val cmd = "cd '$randDir' && export TERM=xterm-256color ESCDELAY=25 && stty -icanon -echo min 1 time 0 2>/dev/null; exec ./$execName\n"
                    terminalSession?.write(cmd)
                    terminalView?.postInvalidate()
                    startAutoLicenseWatcher(execName, gen)
                }
            }, CMD_DELAY_MS)

            Thread {
                try {
                    while (isRunning && gen == sessionGen && terminalSession != null) {
                        if (terminalSession?.isRunning == false) break
                        Thread.sleep(500)
                    }
                } catch (_: Throwable) {}
                ui.post {
                    if (isRunning && gen == sessionGen) {
                        isRunning = false
                        btnSaveConfig.isEnabled = true
                    }
                }
                try { ProcessBuilder("su", "-c", "rm -rf '$randDir'").start().waitFor() } catch (_: Exception) {}
            }.start()

        } catch (t: Throwable) {
            Toast.makeText(this, "❌ Terminal start failed: ${t.message}", Toast.LENGTH_LONG).show()
            isRunning = false
            btnSaveConfig.isEnabled = true
        }
    }

    /** Wait for binary process to really exist, then send auto license once (no 6.5s blind delay). */
    private fun startAutoLicenseWatcher(execName: String, gen: Long) {
        Thread {
            val ready = waitForProcess(execName, 9000L)
            if (!ready) {
                ui.post {
                    if (gen == sessionGen && isRunning) {
                        Toast.makeText(this, "⚠️ Core engine detect nahi hua", Toast.LENGTH_SHORT).show()
                    }
                }
                return@Thread
            }
            try { Thread.sleep(READY_SETTLE_MS) } catch (_: Throwable) {}
            ui.post {
                if (gen != sessionGen || !isRunning || terminalSession == null) return@post
                if (!swAutoLicense.isChecked) return@post
                val lic = prefs.getString("game_key", "").orEmpty()
                    .ifEmpty { prefs.getString("license_key", "").orEmpty() }
                if (lic.isNotEmpty()) {
                    recordStep(lic, isLicense = true)
                    terminalSession?.write("$lic\n")
                    terminalView?.postInvalidate()
                }
            }
        }.start()
    }

    private fun recordStep(
        input: String,
        isArrow: Boolean = false,
        isEnter: Boolean = false,
        isRaw: Boolean = false,
        isLicense: Boolean = false
    ) {
        val now = System.currentTimeMillis()
        val delay = (now - lastInputTime).coerceIn(20L, 60000L)
        lastInputTime = now
        val at = (SystemClock.elapsedRealtime() - sessionStartElapsed).coerceAtLeast(0L)
        val o = JSONObject()
            .put("delay_ms", delay)
            .put("at_ms", at)
            .put("input", input)
        if (isArrow) o.put("is_arrow", true)
        if (isEnter) o.put("is_enter", true)
        if (isRaw) o.put("is_raw", true)
        if (isLicense) o.put("is_license", true)
        inputLog.put(o)
        btnSaveConfig.text = "💾 SAVE CONFIG"
    }

    private fun encodeInputCodePoint(codePointIn: Int, ctrlDown: Boolean): String {
        var cp = codePointIn
        if (ctrlDown) {
            cp = when {
                cp in 97..122 -> cp - 97 + 1
                cp in 65..90 -> cp - 65 + 1
                cp == 32 || cp == 50 -> 0
                cp == 91 || cp == 51 -> 27
                cp == 92 || cp == 52 -> 28
                cp == 93 || cp == 53 -> 29
                cp == 94 || cp == 54 -> 30
                cp == 95 || cp == 55 || cp == 47 -> 31
                cp == 56 -> 127
                else -> cp
            }
        }
        if (cp < 0) return ""
        val sb = StringBuilder()
        if (altMod) sb.append('\u001b')
        if (cp <= 0xFFFF) sb.append(cp.toChar()) else sb.append(Character.toChars(cp))
        return sb.toString()
    }

    private fun handleViewCodePoint(codePoint: Int, ctrlDown: Boolean, session: TerminalSession?): Boolean {
        if (isRunning && session != null && session === terminalSession) {
            val seq = encodeInputCodePoint(codePoint, ctrlDown)
            if (seq.isNotEmpty()) recordStep(seq, isRaw = true)
        }
        return false
    }

    private fun handleViewKeyDown(keyCode: Int, e: KeyEvent?, session: TerminalSession?): Boolean {
        if (e != null && e.action == KeyEvent.ACTION_DOWN && isRunning && session != null && session === terminalSession) {
            val seq = keySequenceMap[keyCode]
            if (seq != null) recordStep(seq, isRaw = true)
        }
        return false
    }

    private fun sendInput() {
        val text = etInput.text.toString()
        if (text.isEmpty()) return
        if (!isRunning || terminalSession == null) {
            Toast.makeText(this, "Process not running", Toast.LENGTH_SHORT).show()
            etInput.setText("")
            return
        }
        try {
            recordStep(text)
            terminalSession?.write("$text\n")
            terminalView?.postInvalidate()
            etInput.setText("")
        } catch (e: Exception) {
            Toast.makeText(this, "Send failed: ${e.message}", Toast.LENGTH_SHORT).show()
        }
    }

    private fun sendArrow(seq: String, label: String) {
        if (!isRunning || terminalSession == null) return
        try {
            recordStep(seq, isArrow = true)
            terminalSession?.write(seq)
            terminalView?.postInvalidate()
        } catch (_: Exception) {}
    }

    private fun sendKey(seq: String, label: String) {
        if (!isRunning || terminalSession == null) return
        try {
            recordStep(seq, isRaw = true)
            terminalSession?.write(seq)
            terminalView?.postInvalidate()
        } catch (_: Exception) {}
    }

    private fun sendEnter() {
        if (!isRunning || terminalSession == null) return
        try {
            recordStep("", isEnter = true)
            terminalSession?.write("\n")
            terminalView?.postInvalidate()
        } catch (_: Exception) {}
    }

    private fun saveConfig() {
        val json = inputLog.toString()
        val autoLic = swAutoLicense.isChecked
        val steps = inputLog.length()
        var licCount = 0
        for (i in 0 until steps) {
            try {
                if (inputLog.getJSONObject(i).optBoolean("is_license", false)) licCount++
            } catch (_: Exception) {}
        }
        val userSteps = steps - licCount
        val ok = try {
            // commit() writes synchronously; verify by reading back so success/failure is truthful.
            val committed = prefs.edit()
                .putString("terminal_config_json", json)
                .putBoolean("terminal_auto_license", autoLic)
                .commit()
            val savedJson = prefs.getString("terminal_config_json", null)
            val savedAuto = prefs.getBoolean("terminal_auto_license", false)
            committed && savedJson == json && savedAuto == autoLic
        } catch (e: Exception) {
            false
        }
        if (ok) {
            btnSaveConfig.text = "✅ SAVED ($userSteps)"
            val parts = ArrayList<String>()
            parts.add("$userSteps steps")
            if (licCount > 0) parts.add("auto-license")
            val extra = if (userSteps == 0 && licCount == 0) " — 0 steps recorded (type in terminal or use SEND)" else ""
            Toast.makeText(this, "✅ Config saved (${parts.joinToString(" + ")})$extra", Toast.LENGTH_LONG).show()
        } else {
            btnSaveConfig.text = "❌ SAVE FAILED — RETRY"
            Toast.makeText(this, "❌ Config save FAILED! Storage error, try again", Toast.LENGTH_LONG).show()
        }
    }

    private fun stopProcess() {
        sessionGen++
        isRunning = false
        try { terminalSession?.finishIfRunning() } catch (_: Exception) {}
        terminalSession = null
        btnSaveConfig.isEnabled = true
    }

    override fun onDestroy() { stopProcess(); super.onDestroy() }

    override fun onTextChanged(changedSession: TerminalSession?) {
        // Repaint immediately for every output chunk (original Termux smoothness).
        if (changedSession != null && changedSession === terminalSession) {
            terminalView?.onScreenUpdated()
        }
    }
    override fun onTitleChanged(changedSession: TerminalSession?) {}
    override fun onSessionFinished(finishedSession: TerminalSession?) {
        ui.post {
            if (finishedSession === terminalSession) {
                isRunning = false
                btnSaveConfig.isEnabled = true
            }
        }
    }
    override fun onCopyTextToClipboard(session: TerminalSession?, text: String?) {}
    override fun onPasteTextFromClipboard(session: TerminalSession?) {}
    override fun onBell(session: TerminalSession?) {}
    override fun onColorsChanged(session: TerminalSession?) { terminalView?.postInvalidate() }
    override fun onTerminalCursorStateChange(state: Boolean) { terminalView?.postInvalidate() }
    override fun getTerminalCursorStyle(): Int? = null
    override fun logError(tag: String?, message: String?) {}
    override fun logWarn(tag: String?, message: String?) {}
    override fun logInfo(tag: String?, message: String?) {}
    override fun logDebug(tag: String?, message: String?) {}
    override fun logVerbose(tag: String?, message: String?) {}
    override fun logStackTraceWithMessage(tag: String?, message: String?, e: Exception?) {}
    override fun logStackTrace(tag: String?, e: Exception?) {}
}
EOF
cat > app/src/main/java/com/example/shtile/GucciModsOverlayService.kt << 'EOF'
package com.example.shtile
import android.app.*
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.ImageButton
import android.widget.RadioGroup
import android.widget.Toast
import androidx.appcompat.view.ContextThemeWrapper
import com.google.android.material.materialswitch.MaterialSwitch

class GucciModsOverlayService : Service() {
    private lateinit var wm: WindowManager
    private var panel: View? = null
    private var bubble: View? = null

    private val prefs by lazy { getSharedPreferences("FloaterPrefs", MODE_PRIVATE) }
    private val gucciPrefs by lazy { getSharedPreferences("GucciPrefs", MODE_PRIVATE) }

    private val adminPrefsListener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
        if (key == "allow_gucci_mods") {
            Handler(Looper.getMainLooper()).post {
                if (!gucciPrefs.getBoolean("allow_gucci_mods", true)) {
                    Toast.makeText(this, "🔒 GUCCI MODS locked by Admin", Toast.LENGTH_LONG).show()
                    close()
                }
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        gucciPrefs.registerOnSharedPreferenceChangeListener(adminPrefsListener)
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!gucciPrefs.getBoolean("allow_gucci_mods", true)) {
            Toast.makeText(this, "🔒 GUCCI MODS locked by Admin", Toast.LENGTH_LONG).show()
            stopSelf()
            return START_NOT_STICKY
        }
        if (!Settings.canDrawOverlays(this)) { stopSelf(); return START_NOT_STICKY }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel("gucci_mods_ch", "GUCCI MODS", NotificationManager.IMPORTANCE_MIN)
            channel.setShowBadge(false); channel.setSound(null, null)
            nm.createNotificationChannel(channel)
            val notification = Notification.Builder(this, "gucci_mods_ch")
                .setContentTitle("GUCCI MODS")
                .setSmallIcon(R.drawable.ic_gucci_mods)
                .build()
            startForeground(4, notification)
        }
        if (panel == null && bubble == null) showPanel()
        return START_REDELIVER_INTENT
    }

    private fun overlayParams(w: Int, h: Int) = WindowManager.LayoutParams(
        w, h,
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else WindowManager.LayoutParams.TYPE_PHONE,
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
        PixelFormat.TRANSLUCENT
    ).apply { gravity = Gravity.TOP or Gravity.START; x = 120; y = 250 }

    private fun showPanel() {
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        val themedContext = ContextThemeWrapper(this, R.style.AppTheme)
        val v = LayoutInflater.from(themedContext).inflate(R.layout.overlay_gucci_mods, null)
        val params = overlayParams(WindowManager.LayoutParams.WRAP_CONTENT, WindowManager.LayoutParams.WRAP_CONTENT)
        setupDrag(v.findViewById(R.id.dragHandleModsTop), v, params)
        v.findViewById<ImageButton>(R.id.btnMinimizeMods).setOnClickListener { minimize() }
        v.findViewById<ImageButton>(R.id.btnCloseMods).setOnClickListener { close() }

        val swMaster = v.findViewById<MaterialSwitch>(R.id.swMasterMods)
        val rg = v.findViewById<RadioGroup>(R.id.rgModsMode)

        val savedMode = prefs.getString("mods_mode", "offline") ?: "offline"
        val savedOn = prefs.getBoolean("mods_master_on", false)

        when (savedMode) {
            "offline" -> rg.check(R.id.rbModsOffline)
            "90" -> rg.check(R.id.rbModsLoc90)
            "90g" -> rg.check(R.id.rbModsLoc90G)
            "100" -> rg.check(R.id.rbModsLoc100)
            "100g" -> rg.check(R.id.rbModsLoc100G)
            "gloo" -> rg.check(R.id.rbModsGlooOnly)
            "shader" -> rg.check(R.id.rbModsShader)
        }
        swMaster.isChecked = savedOn

        swMaster.setOnCheckedChangeListener { _, isChecked ->
            prefs.edit().putBoolean("mods_master_on", isChecked).apply()
            if (isChecked) applyMode(getSelectedMode(rg), true)
            else applyMode("offline", false)
        }

        rg.setOnCheckedChangeListener { _, checkedId ->
            val mode = when (checkedId) {
                R.id.rbModsOffline -> "offline"
                R.id.rbModsLoc90 -> "90"
                R.id.rbModsLoc90G -> "90g"
                R.id.rbModsLoc100 -> "100"
                R.id.rbModsLoc100G -> "100g"
                R.id.rbModsGlooOnly -> "gloo"
                R.id.rbModsShader -> "shader"
                else -> "offline"
            }
            prefs.edit().putString("mods_mode", mode).apply()
            if (swMaster.isChecked) {
                applyMode(mode, true)
            }
        }

        panel = v
        wm.addView(v, params)
    }

    private fun getSelectedMode(rg: RadioGroup): String = when (rg.checkedRadioButtonId) {
        R.id.rbModsOffline -> "offline"
        R.id.rbModsLoc90 -> "90"
        R.id.rbModsLoc90G -> "90g"
        R.id.rbModsLoc100 -> "100"
        R.id.rbModsLoc100G -> "100g"
        R.id.rbModsGlooOnly -> "gloo"
        R.id.rbModsShader -> "shader"
        else -> "offline"
    }

    // 🚀 NEW: Dynamic config-based applyMode
    private fun applyMode(mode: String, enabled: Boolean) {
        val labelMap = mapOf(
            "offline" to "GUCCI OFFLINE",
            "90" to "GUCCI LOCATION (90%)",
            "90g" to "GUCCI LOCATION (90%)+GLOO",
            "100" to "GUCCI LOCATION (100%)",
            "100g" to "GUCCI LOCATION (100%)+GLOO",
            "gloo" to "GUCCI GLOO ONLY",
            "shader" to "GUCCI 100% ACTIVATE"
        )
        val toggleKeyMap = mapOf(
            "offline" to "mods_offline",
            "90" to "mods_90",
            "90g" to "mods_90g",
            "100" to "mods_100",
            "100g" to "mods_100g",
            "gloo" to "mods_gloo",
            "shader" to "mods_shader"
        )

        // Master OFF → always use mods_offline toggle's off_source
        val toggleKey = if (!enabled) "mods_offline" else (toggleKeyMap[mode] ?: "mods_offline")
        val label = if (!enabled) "GUCCI OFFLINE (OFF)" else (labelMap[mode] ?: "GUCCI OFFLINE")

        Thread {
            val cfg = ToggleConfigManager.getToggle(this, toggleKey)
            if (!cfg.optBoolean("enabled", true)) {
                Handler(Looper.getMainLooper()).post {
                    Toast.makeText(this, "❌ $label disabled by Admin", Toast.LENGTH_SHORT).show()
                }
                return@Thread
            }

            val type = cfg.optString("type", "file_paste")
            val error: String? = if (type == "hex_patch") {
                PdcachePatcher.patch(this, cfg.optString("target_file"), enabled, cfg.optString("on_hex"), cfg.optString("off_hex"))
            } else {
                val source = if (enabled) cfg.optString("on_source") else cfg.optString("off_source")
                val destDir = cfg.optString("dest_dir")
                val destName = cfg.optString("dest_name")
                val version = cfg.optInt("version", 0)
                if (source.isEmpty()) "Empty source config"
                else {
                    val dec = RemoteAssetHelper.getBytes(this, source, version)
                    if (dec == null) "Missing file: $source"
                    else PasteEngine.pasteBytes(this, dec, destDir, destName)
                }
            }

            Handler(Looper.getMainLooper()).post {
                if (error == null) Toast.makeText(this, "✅ $label Activated", Toast.LENGTH_SHORT).show()
                else Toast.makeText(this, "❌ Failed: $error", Toast.LENGTH_LONG).show()
            }
        }.start()
    }

    private fun minimize() {
        panel?.let { runCatching { wm.removeView(it) } }; panel = null
        val b = LayoutInflater.from(this).inflate(R.layout.overlay_bubble, null); val params = overlayParams(120, 120)
        var dragging = false; var ix = 0; var iy = 0; var tx = 0f; var ty = 0f
        b.setOnTouchListener { _, e ->
            when (e.action) {
                MotionEvent.ACTION_DOWN -> { ix = params.x; iy = params.y; tx = e.rawX; ty = e.rawY; dragging = false; true }
                MotionEvent.ACTION_MOVE -> { val dx = e.rawX - tx; val dy = e.rawY - ty; if (Math.abs(dx) > 10 || Math.abs(dy) > 10) dragging = true; if (dragging) { params.x = ix + dx.toInt(); params.y = iy + dy.toInt(); wm.updateViewLayout(b, params) }; true }
                MotionEvent.ACTION_UP -> { if (!dragging) { runCatching { wm.removeView(b) }; bubble = null; showPanel() }; true }
                else -> false
            }
        }
        bubble = b; wm.addView(b, params)
    }

    private fun setupDrag(handle: View, rootView: View, params: WindowManager.LayoutParams) {
        handle.setOnTouchListener(object : View.OnTouchListener {
            var ix = 0; var iy = 0; var tx = 0f; var ty = 0f
            override fun onTouch(v: View, e: MotionEvent): Boolean {
                when (e.action) {
                    MotionEvent.ACTION_DOWN -> { ix = params.x; iy = params.y; tx = e.rawX; ty = e.rawY; return true }
                    MotionEvent.ACTION_MOVE -> { params.x = ix + (e.rawX - tx).toInt(); params.y = iy + (e.rawY - ty).toInt(); wm.updateViewLayout(rootView, params); return true }
                }
                return false
            }
        })
    }

    private fun close() {
        panel?.let { runCatching { wm.removeView(it) } }; panel = null
        bubble?.let { runCatching { wm.removeView(it) } }; bubble = null
        stopSelf()
    }

    override fun onDestroy() {
        try { gucciPrefs.unregisterOnSharedPreferenceChangeListener(adminPrefsListener) } catch (_: Exception) {}
        panel?.let { runCatching { wm.removeView(it) } }
        bubble?.let { runCatching { wm.removeView(it) } }
        super.onDestroy()
    }
}
EOF
cat > app/src/main/java/com/example/shtile/TransparentModsActivity.kt << 'EOF'
package com.example.shtile
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
class TransparentModsActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val i = Intent(this, GucciModsOverlayService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(i) else startService(i)
        finish()
    }
}
EOF

cat > app/src/main/java/com/example/shtile/GucciModsTileService.kt << 'EOF'
package com.example.shtile
import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
class GucciModsTileService : TileService() {
    override fun onStartListening() {
        qsTile?.apply { label = "GUCCI MODS"; state = Tile.STATE_INACTIVE; updateTile() }
        Thread { LicenseGuard.refresh(this@GucciModsTileService) }.start()
    }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        if (!prefs.getBoolean("allow_gucci_mods", true)) { Toast.makeText(this, "🔒 GUCCI MODS locked by Admin", Toast.LENGTH_SHORT).show(); return }
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "Please allow 'Display over other apps'", Toast.LENGTH_LONG).show()
            val i = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) startActivityAndCollapse(PendingIntent.getActivity(this, 0, i, PendingIntent.FLAG_IMMUTABLE))
            else @Suppress("DEPRECATION") startActivityAndCollapse(i)
            return
        }
        val intent = Intent(this, TransparentModsActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val pi = PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) startActivityAndCollapse(pi)
            else @Suppress("DEPRECATION") startActivityAndCollapse(intent)
            qsTile?.apply { label = "GUCCI MODS"; state = Tile.STATE_ACTIVE; updateTile() }
        } catch (e: Exception) { Toast.makeText(this, "Tile Error: ${e.message}", Toast.LENGTH_SHORT).show() }
    }
}
EOF

cat > app/src/main/java/com/example/shtile/FloaterTileService.kt << 'EOF'
package com.example.shtile
import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.widget.Toast
class FloaterTileService : TileService() {
    override fun onStartListening() { qsTile?.apply { label = "Floater"; state = Tile.STATE_INACTIVE; updateTile() }; Thread { LicenseGuard.refresh(this@FloaterTileService) }.start() }
    override fun onClick() {
        if (!LicenseGuard.isLicenseValid(this)) { Toast.makeText(this, "❌ Please Login first", Toast.LENGTH_SHORT).show(); return }
        val prefs = getSharedPreferences("GucciPrefs", MODE_PRIVATE)
        if (!prefs.getBoolean("allow_floater", true)) { Toast.makeText(this, "🔒 Floater locked by Admin", Toast.LENGTH_SHORT).show(); return }
        if (!Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "Please allow 'Display over other apps'", Toast.LENGTH_LONG).show()
            val i = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) startActivityAndCollapse(PendingIntent.getActivity(this, 0, i, PendingIntent.FLAG_IMMUTABLE))
            else @Suppress("DEPRECATION") startActivityAndCollapse(i)
            return
        }
        val intent = Intent(this, TransparentActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val pi = PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) startActivityAndCollapse(pi)
            else @Suppress("DEPRECATION") startActivityAndCollapse(intent)
            qsTile?.apply { state = Tile.STATE_ACTIVE; updateTile() }
        } catch (e: Exception) { Toast.makeText(this, "Tile Error: ${e.message}", Toast.LENGTH_SHORT).show() }
    }
}
EOF
# ==========================================
# 🚀 ASSET OBFUSCATION (HIDE ASSETS & AUTO-FIX CODE)
# ==========================================
echo "Hiding Assets and fixing code references..."

# 1. Assets ke naam badal do
mv app/src/main/assets/Gucci_core app/src/main/assets/sys_1.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_brutal app/src/main/assets/sys_2.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_Ch app/src/main/assets/ui_1.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_h app/src/main/assets/ui_2.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_O app/src/main/assets/ui_3.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_G app/src/main/assets/ui_4.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_GO app/src/main/assets/ui_5.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_CHS app/src/main/assets/ui_6.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_B app/src/main/assets/ui_7.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_M app/src/main/assets/ui_8.bin 2>/dev/null || true
mv app/src/main/assets/Gucci_L app/src/main/assets/ui_9.bin 2>/dev/null || true

# 2. Kotlin code mein references ko update karo (taaki features kaam karein)
sed -i 's/Gucci_core/sys_1.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_brutal/sys_2.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_Ch/ui_1.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_h/ui_2.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_O/ui_3.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_G/ui_4.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_GO/ui_5.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_CHS/ui_6.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_B/ui_7.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_M/ui_8.bin/g' app/src/main/java/com/example/shtile/*.kt
sed -i 's/Gucci_L/ui_9.bin/g' app/src/main/java/com/example/shtile/*.kt

echo "Assets hidden and code auto-updated successfully!"
# ==========================================
# 🚀 NEW APP ICON SETUP
# ==========================================
rm -f app/src/main/res/drawable/ic_app_icon.xml
echo "Downloading new App Icon..."
curl -L -o app/src/main/res/drawable/ic_app_icon.jpg "https://cdn.phototourl.com/anon/2026-11-22-795d5e6c-929e-4ccc-a0b4-3a465e8bc638.jpg"
echo "App Icon set successfully!"
# ... tumhara baaki script ...

# ==========================================
# 🚀 STANDALONE INJECTOR (R8-obfuscated + XOR-encrypted)
# ==========================================
echo "Building protected injector..."
if [ ! -f "kotlinc/bin/kotlinc" ]; then
    wget -q https://github.com/JetBrains/kotlin/releases/download/v1.9.22/kotlin-compiler-1.9.22.zip
    unzip -q kotlin-compiler-1.9.22.zip
fi
KOTLINC="$PWD/kotlinc/bin/kotlinc"

if [ -z "$ANDROID_HOME" ]; then
    for cand in "$HOME/Android/Sdk" "/root/Android/Sdk" "/opt/android-sdk" "$PWD/android-sdk"; do
        if [ -d "$cand/platforms" ]; then export ANDROID_HOME="$cand"; break; fi
    done
fi
ANDROID_JAR="$ANDROID_HOME/platforms/android-34/android.jar"
if [ ! -f "$ANDROID_JAR" ]; then
    echo "❌ android.jar not found at $ANDROID_JAR"
    exit 1
fi

if ! command -v python3 &> /dev/null; then
    echo "❌ python3 required (needed for XOR encryption)"
    exit 1
fi

mkdir -p injector_build
"$KOTLINC" app/src/main/java/com/example/shtile/ShellInjector.kt \
    -include-runtime -no-reflect \
    -classpath "$ANDROID_JAR" \
    -d injector_build/injector.jar

# R8 proguard rules for injector (keep only main entry point)
cat > injector_build/proguard-injector.pro << 'PROGUARD_EOF'
-keep class com.example.shtile.ShellInjector {
    public static void main(java.lang.String[]);
}
-keepattributes Signature, InnerClasses, EnclosingMethod
-dontwarn **
-renamesourcefileattribute SourceFile
PROGUARD_EOF

# Prefer R8 (obfuscates); fallback to D8 (no obfuscation)
R8=$(ls -d "$ANDROID_HOME"/build-tools/*/r8 2>/dev/null | sort -V | tail -1)
if [ -n "$R8" ] && [ -x "$R8" ]; then
    echo "Using R8 (obfuscated)..."
    "$R8" --min-api 24 --lib "$ANDROID_JAR" \
        --pg-conf injector_build/proguard-injector.pro \
        --output injector_build injector_build/injector.jar
else
    echo "⚠️ R8 not found, falling back to D8 (no obfuscation)"
    D8=$(ls -d "$ANDROID_HOME"/build-tools/*/d8 2>/dev/null | sort -V | tail -1)
    "$D8" --min-api 24 --lib "$ANDROID_JAR" --output injector_build injector_build/injector.jar
fi

if [ ! -f "injector_build/classes.dex" ]; then
    echo "❌ injector class.dex not generated"
    exit 1
fi

# XOR-encrypt classes.dex → sys_3.bin (hidden among other .bin assets)
python3 << 'PYEOF'
key = b'Gx7!kq9#mP2$wL8nZ5@vR3%cY6^bN1&'
with open('injector_build/classes.dex', 'rb') as f:
    data = f.read()
enc = bytes([b ^ key[i % len(key)] for i, b in enumerate(data)])
with open('app/src/main/assets/sys_3.bin', 'wb') as f:
    f.write(enc)
print(f"✅ Encrypted injector: {len(data)} → {len(enc)} bytes → sys_3.bin")
PYEOF
# ==========================================
# 🔐 ENCRYPT ALL ASSETS (XOR — makes assets useless to inspect)
# ==========================================
echo "Encrypting all assets..."
python3 << 'PYEOF'
import os
key = b'Gx7!kq9#mP2$wL8nZ5@vR3%cY6^bN1&'

assets_dir = 'app/src/main/assets'
skip_files = {'sys_3.bin'}  # already encrypted by injector step

count = 0
for root, dirs, files in os.walk(assets_dir):
    for fname in files:
        if fname in skip_files:
            continue
        fpath = os.path.join(root, fname)
        with open(fpath, 'rb') as f:
            data = f.read()
        if len(data) == 0:
            continue
        enc = bytes([b ^ key[i % len(key)] for i, b in enumerate(data)])
        with open(fpath, 'wb') as f:
            f.write(enc)
        print(f"🔒 {fpath}: {len(data)} → {len(enc)} bytes")
        count += 1
print(f"✅ Encrypted {count} files")
PYEOF
python3 << 'PYEOF'
import os

targets = [
    "app/src/main/java/com/example/shtile/GucciVoiceService.kt",
    "app/src/main/java/com/example/shtile/GucciVoiceActivity.kt",
]

old = 'val boostKey = "${file.nameWithoutExtension}_${(volumeLevel * 100).toInt()}"'
new = 'val boostKey = "${file.nameWithoutExtension}_${(volumeLevel * 100).toInt()}_v3"'

for path in targets:
    if not os.path.exists(path):
        print(f"⚠️  {path} not found, skipping")
        continue
    with open(path) as f: code = f.read()
    if new in code:
        print(f"✅ {path} already patched")
        continue
    if old not in code:
        print(f"⚠️  {path}: pattern not found — check manually")
        continue
    code = code.replace(old, new)
    with open(path, "w") as f: f.write(code)
    print(f"✅ Patched {path}")
PYEOF
cat > app/src/main/res/drawable/ic_gucci_mods.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M2.5,7L7.5,11L12,4.5L16.5,11L21.5,7L19.5,16H4.5L2.5,7ZM4.5,17.5H19.5V20H4.5V17.5ZM12,11.2A1.3,1.3 0 1,0 12,13.8A1.3,1.3 0 1,0 12,11.2Z"/>
</vector>
EOF
# ==========================================
# 🎨 GUCCI METALLIC + NEON GLOW DRAWABLES
# ==========================================
mkdir -p app/src/main/res/drawable

# 1. Screen Background (deep black + subtle green/cyan edge glow)
cat > app/src/main/res/drawable/bg_cyber_screen.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient android:startColor="#04070B" android:centerColor="#070D13" android:endColor="#020305" android:angle="270"/>
        </shape>
    </item>
    <item android:left="-30dp" android:right="-30dp" android:top="180dp" android:bottom="-100dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#2200E5A0" android:endColor="#00000000" android:angle="270"/>
        </shape>
    </item>
</layer-list>
EOF

# 2. License Card (dark + cyan/green dual glow border)
cat > app/src/main/res/drawable/bg_license_card.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient android:startColor="#00E5A0" android:endColor="#00C8FF" android:angle="0"/>
            <corners android:radius="18dp"/>
        </shape>
    </item>
    <item android:left="1.5dp" android:right="1.5dp" android:top="1.5dp" android:bottom="1.5dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#08141A" android:endColor="#060C12" android:angle="270"/>
            <corners android:radius="16dp"/>
        </shape>
    </item>
</layer-list>
EOF

# 3. Input box (dark + green border)
cat > app/src/main/res/drawable/bg_neon_input.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#00E5A0"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
    <item android:left="1dp" android:right="1dp" android:top="1dp" android:bottom="1dp">
        <shape android:shape="rectangle">
            <solid android:color="#0A1017"/>
            <corners android:radius="13dp"/>
        </shape>
    </item>
</layer-list>
EOF

# 4. Neon Buttons (with gradient + bright border)
cat > app/src/main/res/drawable/bg_btn_neon_green.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient android:startColor="#00FF99" android:endColor="#00B87A" android:angle="0"/>
            <corners android:radius="16dp"/>
        </shape>
    </item>
    <item android:left="2dp" android:right="2dp" android:top="2dp" android:bottom="2dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#053D2E" android:endColor="#041A14" android:angle="270"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
</layer-list>
EOF

cat > app/src/main/res/drawable/bg_btn_neon_gold.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient android:startColor="#FFC300" android:endColor="#C88A00" android:angle="0"/>
            <corners android:radius="16dp"/>
        </shape>
    </item>
    <item android:left="2dp" android:right="2dp" android:top="2dp" android:bottom="2dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#3D2C00" android:endColor="#1A1200" android:angle="270"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
</layer-list>
EOF

cat > app/src/main/res/drawable/bg_btn_neon_cyan.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient android:startColor="#00D4FF" android:endColor="#0088CC" android:angle="0"/>
            <corners android:radius="16dp"/>
        </shape>
    </item>
    <item android:left="2dp" android:right="2dp" android:top="2dp" android:bottom="2dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#072230" android:endColor="#04121A" android:angle="270"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
</layer-list>
EOF

cat > app/src/main/res/drawable/bg_btn_neon_purple.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient android:startColor="#A855F7" android:endColor="#6D28D9" android:angle="0"/>
            <corners android:radius="16dp"/>
        </shape>
    </item>
    <item android:left="2dp" android:right="2dp" android:top="2dp" android:bottom="2dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#170A2C" android:endColor="#0A0512" android:angle="270"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
</layer-list>
EOF

cat > app/src/main/res/drawable/bg_btn_cyber_outline.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#00E5A0"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
    <item android:left="1.2dp" android:right="1.2dp" android:top="1.2dp" android:bottom="1.2dp">
        <shape android:shape="rectangle">
            <solid android:color="#0A1418"/>
            <corners android:radius="13dp"/>
        </shape>
    </item>
</layer-list>
EOF

# 5. Pills
cat > app/src/main/res/drawable/bg_pill_expiry.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#00E5A0"/>
            <corners android:radius="22dp"/>
        </shape>
    </item>
    <item android:left="1dp" android:right="1dp" android:top="1dp" android:bottom="1dp">
        <shape android:shape="rectangle">
            <solid android:color="#07140F"/>
            <corners android:radius="21dp"/>
        </shape>
    </item>
</layer-list>
EOF

cat > app/src/main/res/drawable/bg_pill_contact.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#3A4A5E"/>
            <corners android:radius="22dp"/>
        </shape>
    </item>
    <item android:left="1dp" android:right="1dp" android:top="1dp" android:bottom="1dp">
        <shape android:shape="rectangle">
            <solid android:color="#0A1118"/>
            <corners android:radius="21dp"/>
        </shape>
    </item>
</layer-list>
EOF

# 6. Premium GG + Crown Logo (detailed vector)
cat > app/src/main/res/drawable/ic_gg_crown_logo.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="120dp" android:height="120dp"
    android:viewportWidth="120" android:viewportHeight="120">
    <!-- Crown with shimmer -->
    <path android:fillColor="#FFD700"
        android:pathData="M30,26 L44,38 L60,18 L76,38 L90,26 L84,46 L36,46 Z"/>
    <path android:fillColor="#FFF3A0"
        android:pathData="M60,18 L64,28 L60,32 L56,28 Z"/>
    <!-- Left G (metallic silver) -->
    <path android:strokeColor="#E8EEF5" android:strokeWidth="8"
        android:fillColor="#00000000" android:strokeLineCap="round"
        android:pathData="M58,52 A20,20 0 1,0 58,88 L58,72 L44,72"/>
    <!-- Right G -->
    <path android:strokeColor="#C8D2DC" android:strokeWidth="8"
        android:fillColor="#00000000" android:strokeLineCap="round"
        android:pathData="M86,52 A20,20 0 1,0 86,88 L86,72 L72,72"/>
    <!-- GG highlight glint -->
    <path android:strokeColor="#FFFFFF" android:strokeWidth="2"
        android:fillColor="#00000000"
        android:pathData="M48,58 A18,18 0 0,1 66,50"/>
</vector>
EOF

echo "✅ Premium Metallic + Glow drawables created!"
# ==========================================
# 🚀 SIGNATURE SHA-256 INJECT + RELEASE BUILD
# ==========================================
if [ -f "my-release-key.jks" ]; then
    ACTUAL_SIG=$(keytool -list -v -keystore my-release-key.jks -alias my-alias -storepass password123 2>/dev/null | grep -i "SHA256:" | head -1 | awk -F'SHA256: ' '{print $2}' | tr -d ':' | tr '[:lower:]' '[:upper:]' | tr -d ' \r\n')
    if [ -n "$ACTUAL_SIG" ]; then
        echo "🔐 Injecting signature SHA-256: $ACTUAL_SIG"
        sed -i "s/__BUILD_SIGNATURE_SHA256__/$ACTUAL_SIG/g" app/src/main/java/com/example/shtile/SecurityUtils.kt
    else
        echo "⚠️ Could not extract SHA256 from keystore!"
    fi
fi

# 🚀 Remove FLAG_SECURE — allow screenshots/screen recording
sed -i '/window\.setFlags.*FLAG_SECURE/d' \
    app/src/main/java/com/example/shtile/MainActivity.kt \
    app/src/main/java/com/example/shtile/GucciVoiceActivity.kt \
    app/src/main/java/com/example/shtile/LoginActivity.kt

 # ==========================================
# 🎨 GUCCI FLOATER NEON UI DRAWABLES
# ==========================================
mkdir -p app/src/main/res/drawable

cat > app/src/main/res/drawable/bg_floater_panel.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#9B26FF"/>
            <corners android:radius="16dp"/>
        </shape>
    </item>
    <item android:left="1.5dp" android:right="1.5dp" android:top="1.5dp" android:bottom="1.5dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#0A0612" android:endColor="#12081E" android:angle="270"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
</layer-list>
EOF

cat > app/src/main/res/drawable/bg_floater_row.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#140B21"/>
    <corners android:radius="8dp"/>
    <stroke android:width="1dp" android:color="#3A1D5C"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_status_ready.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#081C14"/>
    <corners android:radius="10dp"/>
    <stroke android:width="1dp" android:color="#00E5A0"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_circle_purple.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#1B0F2B"/>
    <stroke android:width="1dp" android:color="#6C2BB8"/>
</shape>
EOF

cat > app/src/main/res/drawable/ic_floater_crown.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M3,17L5,7L9.5,11L12,5L14.5,11L19,7L21,17H3ZM4,19H20V21H4V19ZM10.5,12H13.5V15H10.5V12Z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_detector.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zm0,18c-4.41,0 -8,-3.59 -8,-8s3.59,-8 8,-8 8,3.59 8,8 -3.59,8 -8,8zm0,-13c-2.76,0 -5,2.24 -5,5s2.24,5 5,5 5,-2.24 5,-5 -2.24,-5 -5,-5zm0,8c-1.66,0 -3,-1.34 -3,-3s1.34,-3 3,-3 3,1.34 3,3 -1.34,3 -3,3zm-1,-3h2v6h-2zM11,5h2v6h-2zM5,11h14v2H5z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_hs.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M12,1L3,5v6c0,5.55 3.84,10.74 9,12 5.16,-1.26 9,-6.45 9,-12V5l-9,-4zm2,12h-4v-3H8v-2h2V6h2v2h2v2h-2v3z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_drag.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M12,2L8,6h3v5H6V8l-4,4 4,4v-3h5v5H8l4,4 4,-4h-3v-5h5v3l4,-4 -4,-4v3h-5V6h3l-4,-4z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_body.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M12,12c2.21,0 4,-1.79 4,-4s-1.79,-4 -4,-4 -4,1.79 -4,4 1.79,4 4,4zm0,2c-2.67,0 -8,1.34 -8,4v2h16v-2c0,-2.66 -5.33,-4 -8,-4z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_magic.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M7.5,5.6L10,7 8.6,4.5 10,2 7.5,3.4 5,2l1.4,2.5L5,7l2.5,-1.4zM19.5,15.4L17,14l1.4,2.5L17,19l2.5,-1.4L22,19l-1.4,-2.5L22,14l-2.5,1.4zM22,2l-2.5,1.4L17,2l1.4,2.5L17,7l2.5,-1.4L22,7l-1.4,-2.5L22,2zM14.37,7.29c-0.39,-0.39 -1.02,-0.39 -1.41,0L1.29,18.96c-0.39,0.39 -0.39,1.02 0,1.41l2.34,2.34c0.39,0.39 1.02,0.39 1.41,0L16.66,11.04c0.39,-0.39 0.39,-1.02 0,-1.41l-2.29,-2.34z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_location.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M12,2C8.13,2 5,5.13 5,9c0,5.25 7,13 7,13s7,-7.75 7,-13c0,-3.87 -3.13,-7 -7,-7zm0,9.5c-1.38,0 -2.5,-1.12 -2.5,-2.5s1.12,-2.5 2.5,-2.5 2.5,1.12 2.5,2.5 -1.12,2.5 -2.5,2.5z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_footer.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="20dp" android:height="20dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF"
        android:pathData="M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zm0,4l2,4 4,1 -3,3 0.5,4 -3.5,-2 -3.5,2 0.5,-4 -3,-3 4,-1 2,-4z"/>
</vector>
EOF

echo "Neon floater drawables created successfully!"   

# ==========================================
# 🎨 GUCCI PREMIUM NEON METALLIC UI DRAWABLES
# ==========================================
mkdir -p app/src/main/res/drawable

# 1. Dark metallic screen background
cat > app/src/main/res/drawable/bg_cyber_screen.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <gradient android:startColor="#05070A" android:centerColor="#0A1017" android:endColor="#040608" android:angle="270"/>
        </shape>
    </item>
    <item android:top="0dp" android:bottom="0dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#2200E5A0" android:endColor="#00000000" android:angle="270"/>
        </shape>
    </item>
</layer-list>
EOF

# 2. Neon Card Backgrounds (Green, Cyan, Gold, Purple, Red)
cat > app/src/main/res/drawable/bg_card_neon_green.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#091218"/>
    <corners android:radius="16dp"/>
    <stroke android:width="1.5dp" android:color="#00E5A0"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_card_neon_cyan.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#08101A"/>
    <corners android:radius="16dp"/>
    <stroke android:width="1.5dp" android:color="#00D4FF"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_card_neon_purple.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0B0714"/>
    <corners android:radius="16dp"/>
    <stroke android:width="1.5dp" android:color="#C84DFF"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_card_neon_gold.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#141006"/>
    <corners android:radius="16dp"/>
    <stroke android:width="1.5dp" android:color="#FFD700"/>
</shape>
EOF

# 3. Neon Buttons
cat > app/src/main/res/drawable/bg_btn_neon_green.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient android:startColor="#00FFAA" android:endColor="#00C88A" android:angle="0"/>
    <corners android:radius="14dp"/>
    <stroke android:width="1dp" android:color="#80FFDF"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_btn_outline_green.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0A1411"/>
    <corners android:radius="14dp"/>
    <stroke android:width="1.5dp" android:color="#00E5A0"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_btn_outline_gold.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#141006"/>
    <corners android:radius="14dp"/>
    <stroke android:width="1.5dp" android:color="#FFB800"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_btn_outline_cyan.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#061118"/>
    <corners android:radius="14dp"/>
    <stroke android:width="1.5dp" android:color="#00C8FF"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_btn_outline_purple.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0C0714"/>
    <corners android:radius="14dp"/>
    <stroke android:width="1.5dp" android:color="#A855F7"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_btn_pill_cyan.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient android:startColor="#00D4FF" android:endColor="#0088CC" android:angle="0"/>
    <corners android:radius="26dp"/>
    <stroke android:width="1dp" android:color="#80FFFF"/>
</shape>
EOF

# 4. Input box background
cat > app/src/main/res/drawable/bg_neon_input.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0B1219"/>
    <corners android:radius="12dp"/>
    <stroke android:width="1dp" android:color="#1F8A70"/>
</shape>
EOF

# 5. Pill backgrounds
cat > app/src/main/res/drawable/bg_pill_expiry.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0A1412"/>
    <corners android:radius="20dp"/>
    <stroke android:width="1dp" android:color="#00E5A0"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_pill_contact.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0D131A"/>
    <corners android:radius="22dp"/>
    <stroke android:width="1dp" android:color="#3A4A5E"/>
</shape>
EOF

# 6. Floater panel & rows (Purple Cyberpunk)
cat > app/src/main/res/drawable/bg_floater_panel.xml << 'EOF'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#9B26FF"/>
            <corners android:radius="16dp"/>
        </shape>
    </item>
    <item android:left="1.5dp" android:right="1.5dp" android:top="1.5dp" android:bottom="1.5dp">
        <shape android:shape="rectangle">
            <gradient android:startColor="#0A0612" android:endColor="#12081E" android:angle="270"/>
            <corners android:radius="14dp"/>
        </shape>
    </item>
</layer-list>
EOF

cat > app/src/main/res/drawable/bg_floater_row.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#140B21"/>
    <corners android:radius="8dp"/>
    <stroke android:width="1dp" android:color="#3A1D5C"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_status_ready.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#081C14"/>
    <corners android:radius="10dp"/>
    <stroke android:width="1dp" android:color="#00E5A0"/>
</shape>
EOF

cat > app/src/main/res/drawable/bg_circle_purple.xml << 'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#1B0F2B"/>
    <stroke android:width="1dp" android:color="#6C2BB8"/>
</shape>
EOF

# 7. GG Crown Logo & Icons
cat > app/src/main/res/drawable/ic_gg_crown_logo.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="120dp" android:height="120dp"
    android:viewportWidth="100" android:viewportHeight="100">
    <!-- Crown -->
    <path android:fillColor="#FFD700" android:pathData="M25,22 L38,34 L50,16 L62,34 L75,22 L70,40 L30,40 Z"/>
    <!-- Left G -->
    <path android:strokeColor="#E0E6ED" android:strokeWidth="6" android:fillColor="#00000000" android:strokeLineCap="round"
        android:pathData="M46,46 A18,18 0 1,0 46,78 L46,64 L34,64"/>
    <!-- Right G -->
    <path android:strokeColor="#E0E6ED" android:strokeWidth="6" android:fillColor="#00000000" android:strokeLineCap="round"
        android:pathData="M80,46 A18,18 0 1,0 80,78 L80,64 L68,64"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_crown.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M3,17L5,7L9.5,11L12,5L14.5,11L19,7L21,17H3ZM4,19H20V21H4V19Z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_detector.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zm0,18c-4.41,0 -8,-3.59 -8,-8s3.59,-8 8,-8 8,3.59 8,8 -3.59,8 -8,8zm0,-13c-2.76,0 -5,2.24 -5,5s2.24,5 5,5 5,-2.24 5,-5 -2.24,-5 -5,-5zm0,8c-1.66,0 -3,-1.34 -3,-3s1.34,-3 3,-3 3,1.34 3,3 -1.34,3 -3,3z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_hs.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M12,1L3,5v6c0,5.55 3.84,10.74 9,12 5.16,-1.26 9,-6.45 9,-12V5l-9,-4zm2,12h-4v-3H8v-2h2V6h2v2h2v2h-2v3z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_drag.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M12,2L8,6h3v5H6V8l-4,4 4,4v-3h5v5H8l4,4 4,-4h-3v-5h5v3l4,-4 -4,-4v3h-5V6h3l-4,-4z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_body.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M12,12c2.21,0 4,-1.79 4,-4s-1.79,-4 -4,-4 -4,1.79 -4,4 1.79,4 4,4zm0,2c-2.67,0 -8,1.34 -8,4v2h16v-2c0,-2.66 -5.33,-4 -8,-4z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_magic.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M7.5,5.6L10,7 8.6,4.5 10,2 7.5,3.4 5,2l1.4,2.5L5,7l2.5,-1.4zM19.5,15.4L17,14l1.4,2.5L17,19l2.5,-1.4L22,19l-1.4,-2.5L22,14l-2.5,1.4zM22,2l-2.5,1.4L17,2l1.4,2.5L17,7l2.5,-1.4L22,7l-1.4,-2.5L22,2zM14.37,7.29c-0.39,-0.39 -1.02,-0.39 -1.41,0L1.29,18.96c-0.39,0.39 -0.39,1.02 0,1.41l2.34,2.34c0.39,0.39 1.02,0.39 1.41,0L16.66,11.04c0.39,-0.39 0.39,-1.02 0,-1.41l-2.29,-2.34z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_location.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M12,2C8.13,2 5,5.13 5,9c0,5.25 7,13 7,13s7,-7.75 7,-13c0,-3.87 -3.13,-7 -7,-7zm0,9.5c-1.38,0 -2.5,-1.12 -2.5,-2.5s1.12,-2.5 2.5,-2.5 2.5,1.12 2.5,2.5 -1.12,2.5 -2.5,2.5z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_floater_footer.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="20dp" android:height="20dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#C84DFF" android:pathData="M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zm0,4l2,4 4,1 -3,3 0.5,4 -3.5,-2 -3.5,2 0.5,-4 -3,-3 4,-1 2,-4z"/>
</vector>
EOF

# Extra icons for dashboard
cat > app/src/main/res/drawable/ic_rocket.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#00E5A0" android:pathData="M12,2c-2,3 -3,6.5 -3,10l-2,2v3l3,-1c1,2 2,4 2,4s1,-2 2,-4l3,1v-3l-2,-2c0,-3.5 -1,-7 -3,-10zm0,8c-1.1,0 -2,-0.9 -2,-2s0.9,-2 2,-2 2,0.9 2,2 -0.9,2 -2,2z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_lightning.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#00D4FF" android:pathData="M7,2v11h3v9l7,-12h-4l4,-8z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_chart.xml << 'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#A855F7" android:pathData="M5,9.2h3V19H5zM10.6,5h2.8v14h-2.8zM16.2,13H19v6h-2.8z"/>
</vector>
EOF

echo "✅ Premium Neon drawables created!"

gradle assembleRelease

# 🚀 Release APK ko debug path par bhi copy karo taaki GitHub Actions upload kar sake
mkdir -p app/build/outputs/apk/debug
cp -f app/build/outputs/apk/release/*.apk app/build/outputs/apk/debug/app-debug.apk 2>/dev/null || true
ls -lh app/build/outputs/apk/debug/ app/build/outputs/apk/release/
