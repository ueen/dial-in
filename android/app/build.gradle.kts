import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The ueen upload key (shared with AntPod), from a git-ignored
// android/key.properties; without it release builds use the debug key.
val keystoreProps = Properties()
val keystoreFile = rootProject.file("key.properties")
if (keystoreFile.exists()) keystoreProps.load(keystoreFile.inputStream())

android {
    namespace = "de.ueen.dialin"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProps["keyAlias"] as? String
            keyPassword = keystoreProps["keyPassword"] as? String
            storeFile = (keystoreProps["storeFile"] as? String)?.let { file(it) }
            storePassword = keystoreProps["storePassword"] as? String
        }
    }

    defaultConfig {
        applicationId = "de.ueen.dialin"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // 64-bit ARM only: practically every phone in use. Plugins bring
        // their own copies for other ABIs; those are dropped below.
        ndk {
            abiFilters += "arm64-v8a"
        }
    }

    packaging {
        jniLibs {
            // Compressed in the APK: about half the download, unpacked once
            // on install.
            useLegacyPackaging = true
            excludes += setOf("lib/armeabi-v7a/**", "lib/x86_64/**", "lib/x86/**")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (keystoreFile.exists()) "release" else "debug",
            )
        }
    }
}

flutter {
    source = "../.."
}
