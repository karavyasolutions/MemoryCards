import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Applied only when google-services.json is present (see bottom of file).
}

// AdMob *App* ID must be in the manifest at build time (cannot come from Firebase RC).
val liveAdmobAppId = "ca-app-pub-7687233197856980~6613203202"
val demoAdmobAppId = "ca-app-pub-3940256099942544~3347511713"

// Optional release signing — create android/key.properties from the example.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.example.memory_cards_game"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Play Store / AdMob / Firebase package name — keep identical in all consoles.
        applicationId = "com.karavyasolutions.memorycards"
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = liveAdmobAppId
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = rootProject.file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            // Sample App ID so emulator / debug builds get test ad fills.
            manifestPlaceholders["admobAppId"] = demoAdmobAppId
        }
        release {
            manifestPlaceholders["admobAppId"] = liveAdmobAppId
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                // Local `flutter run --release` fallback. Play Store needs key.properties.
                signingConfigs.getByName("debug")
            }
            // Disable R8: google_mobile_ads + WorkManager 2.7 crashes at startup when
            // WorkDatabase_Impl is stripped. Keep rules live in proguard-rules.pro for later.
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // Override AdMob's transitive WorkManager 2.7.0 — release crash without this.
    // https://github.com/googleads/googleads-mobile-flutter/issues/1444
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.4.20")

    implementation("androidx.work:work-runtime:2.11.2")

}

flutter {
    source = "../.."
}

// Google Services / Firebase — only when the user has added google-services.json.
val googleServicesJson = file("google-services.json")
if (googleServicesJson.exists()) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.warn(
        "android/app/google-services.json not found — Firebase Remote Config disabled " +
            "until you add the file from Firebase Console.",
    )
}
