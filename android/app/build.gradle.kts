import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The Play upload key stays outside the repository: docs/release.md.
val uploadKeyFile = File(
    System.getenv("DEENSATHI_UPLOAD_KEY")
        ?: "${System.getProperty("user.home")}/keys/deensathi-upload.properties",
)
val uploadKey = Properties().apply {
    if (uploadKeyFile.exists()) uploadKeyFile.inputStream().use { load(it) }
}

android {
    namespace = "com.studio71.deensathi"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs java.time on older Android.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.studio71.deensathi"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("upload") {
            storeFile = uploadKey.getProperty("storeFile")?.let { uploadKeyFile.resolveSibling(it) }
            storePassword = uploadKey.getProperty("storePassword")
            keyAlias = uploadKey.getProperty("keyAlias")
            keyPassword = uploadKey.getProperty("keyPassword") ?: storePassword
        }
    }

    // The flavor's key signs release builds; debug builds always use the debug key.
    flavorDimensions += "env"
    productFlavors {
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "দ্বীন সাথী (staging)")
            // Invite links; the hosts in AppUrls.
            manifestPlaceholders["inviteHost"] = "deen-sathi-staging.web.app"
            signingConfig = signingConfigs.getByName("debug")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "দ্বীন সাথী")
            manifestPlaceholders["inviteHost"] = "deen-sathi-35833.web.app"
            signingConfig = signingConfigs.getByName("upload")
        }
    }
}

// Say what is missing at once, not somewhere inside the signing step.
gradle.taskGraph.whenReady {
    val releasesProd = allTasks.any {
        it.project == project && it.name in setOf("packageProdRelease", "packageProdReleaseBundle")
    }
    if (releasesProd && uploadKey.getProperty("storeFile") == null) {
        throw GradleException("No upload key: $uploadKeyFile is missing. See docs/release.md.")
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
