plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.quick_serve_flutter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    configurations.all {
        resolutionStrategy {
            // checkout 1.6.40+ splits into com.razorpay:standard-core + com.razorpay:core,
            // both declaring the "com.razorpay" namespace, which AGP's manifest merger rejects.
            // 1.6.39 is the last release that bundles everything in a single module.
            force("com.razorpay:checkout:1.6.39")
        }
    }

    defaultConfig {
        applicationId = "com.example.quick_serve_flutter"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO(release): replace with a real upload keystore before publishing
            // (currently debug-signed so `flutter build apk --release` works locally).
            signingConfig = signingConfigs.getByName("debug")

            // Code shrinking is OFF for now. Turn both on for the store build;
            // the keep rules in proguard-rules.pro protect Razorpay/Firebase.
            isMinifyEnabled = false
            isShrinkResources = false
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