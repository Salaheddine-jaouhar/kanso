import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (M10): read from android/key.properties, which stays on
// this computer (never committed). Without it the release build falls back
// to the debug key, so the project still builds anywhere.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.salaheddine.kanso"
    // 37: flutter_local_notifications 23 (Reminders, 26 Nov 2026) is built
    // against Android 37. Only the build tools change; targetSdk stays.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications uses newer Java date APIs; this makes
        // them work on older Android versions too.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Kanso's app id (O-39). Change it before any Play Store release.
        applicationId = "com.salaheddine.kanso"
        // Android 7.0+. 24 is the highest minimum among Flutter 3.50 and the
        // approved plugins (camera and image_picker need 24, ML Kit needs 21),
        // verified on pub.dev on 18 Nov 2026. Written out instead of
        // flutter.minSdkVersion so a Flutter upgrade can't change it silently.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyProperties.containsKey("storeFile")) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        // Profile builds (performance checks) are signed like the release,
        // so they install over the release app without wiping its data.
        configureEach {
            if (name == "profile") {
                signingConfigs.findByName("release")?.let { signingConfig = it }
            }
        }
        release {
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
            // Extra shrinking rules (see proguard-rules.pro: ML Kit Latin only).
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
