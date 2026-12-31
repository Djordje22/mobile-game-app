import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Missing on CI and on fresh clones. Release builds then use the debug key and
// cannot update an installed copy of the game.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// Flutter hands over every --dart-define as base64.
val dartDefines = (project.findProperty("dart-defines") as String?).orEmpty()
    .split(",")
    .filter { it.isNotEmpty() }
    .map { String(Base64.getDecoder().decode(it)) }
    .associate { it.substringBefore("=") to it.substringAfter("=", "") }

// Google's public sample app ID, for debug and preview builds only.
val sampleAdMobAppId = "ca-app-pub-3940256099942544~3347511713"
val adMobAppId = dartDefines["ADMOB_ANDROID_APP_ID"].orEmpty()
    .takeUnless { it.startsWith(sampleAdMobAppId.substringBefore("~")) }
    .orEmpty()

android {
    namespace = "com.djordjebojovic.gluggle"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Permanent after the first Google Play upload.
        applicationId = "com.djordjebojovic.gluggle"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "Gluggle"
        manifestPlaceholders["adMobAppId"] = sampleAdMobAppId
        manifestPlaceholders["adsEnabled"] = "true"
    }

    // Google Play forbids apps that update themselves, so the updater for APKs
    // from GitHub and its install permission exist only in "sideload".
    flavorDimensions += "store"
    productFlavors {
        create("sideload") { dimension = "store" }
        create("play") { dimension = "store" }
    }

    signingConfigs {
        if (keyProperties.isNotEmpty()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
            // Without a real app ID the ads SDK stays off. It would crash on
            // start with an empty one, and test IDs must never ship.
            manifestPlaceholders["adMobAppId"] = adMobAppId
            manifestPlaceholders["adsEnabled"] = "${adMobAppId.isNotEmpty()}"
        }
        // The preview app: test ads and a simulated store at full speed. It
        // installs next to the real game.
        getByName("profile") {
            applicationIdSuffix = ".preview"
            manifestPlaceholders["appLabel"] = "Gluggle Preview"
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    "sideloadImplementation"("androidx.core:core-ktx:1.17.0")
    "playImplementation"("com.google.android.play:app-update:2.1.0")
    "playImplementation"("com.google.android.play:review:2.0.2")
}

flutter {
    source = "../.."
}
