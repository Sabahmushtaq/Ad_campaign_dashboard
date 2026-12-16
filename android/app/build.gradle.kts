import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

// TikTok App Events credentials, kept out of git (see android/tiktok.properties.example).
val tiktokPropertiesFile = rootProject.file("tiktok.properties")
val tiktokProperties = Properties()
if (tiktokPropertiesFile.exists()) {
    tiktokProperties.load(tiktokPropertiesFile.inputStream())
}
fun tiktokProperty(key: String): String = tiktokProperties.getProperty(key, "").trim()

android {
    namespace = "sa.mediaalacarte.mediaalacartecampaignmanagement"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "sa.mediaalacarte.mediaalacartecampaignmanagement"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        buildConfigField("String", "TIKTOK_APP_ID", "\"${tiktokProperty("tiktokAppId")}\"")
        buildConfigField("String", "TIKTOK_APP_SECRET", "\"${tiktokProperty("tiktokAppSecret")}\"")
    }

    buildFeatures {
        buildConfig = true
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = rootProject.file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            proguardFiles("proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")

    // TikTok Business (App Events) SDK
    implementation("com.github.tiktok:tiktok-business-android-sdk:1.7.1")
    // Required by the TikTok SDK for install attribution (it declares it compileOnly).
    implementation("com.android.installreferrer:installreferrer:2.2")
    implementation("androidx.lifecycle:lifecycle-process:2.8.7")
}
