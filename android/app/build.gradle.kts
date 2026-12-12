plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseKeystore = providers.environmentVariable("KINFIT_ANDROID_KEYSTORE_PATH").orNull
val releasePassword = providers.environmentVariable("KINFIT_ANDROID_KEYSTORE_PASSWORD").orNull
require((releaseKeystore == null) == (releasePassword == null)) {
    "Set both KINFIT_ANDROID_KEYSTORE_PATH and KINFIT_ANDROID_KEYSTORE_PASSWORD for release signing."
}

android {
    namespace = "com.kinfit.kinfit"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.kinfit.kinfit"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Google's bundled MediaPipe vision runtime requires Android 9 / API 28.
        minSdk = 28
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseKeystore != null) {
            create("distribution") {
                storeFile = file(releaseKeystore)
                storeType = "PKCS12"
                storePassword = releasePassword
                keyAlias = "kinfit"
                keyPassword = releasePassword
            }
        }
    }

    buildTypes {
        release {
            // Preserve local release runs when distribution credentials are absent.
            signingConfig = signingConfigs.getByName(
                if (releaseKeystore == null) "debug" else "distribution"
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
