plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

// ------------------------------------------------------------------
// Dynamic versioning: Major.Minor.BuildNumber terhubung ke GITHUB_RUN_NUMBER
// ------------------------------------------------------------------
val appVersionMajor = 1
val appVersionMinor = 0
val runNumber: Int = System.getenv("GITHUB_RUN_NUMBER")?.toIntOrNull() ?: 0
val appVersionName = "$appVersionMajor.$appVersionMinor.$runNumber"
val appVersionCode = if (runNumber > 0) runNumber else 1

android {
    namespace = "com.accr.msvp"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.accr.msvp"
        minSdk = 31
        targetSdk = 35
        versionCode = appVersionCode
        versionName = appVersionName

        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"

        externalNativeBuild {
            cmake {
                cppFlags += listOf("-std=c++17", "-frtti", "-fexceptions")
                arguments += listOf("-DANDROID_STL=c++_shared")
            }
        }
    }

    // ------------------------------------------------------------------
    // Signing: baca dari ENV (CI), fallback dummy lokal agar Android Studio
    // tetap sync tanpa error saat developer belum punya keystore asli.
    // ------------------------------------------------------------------
    signingConfigs {
        create("release") {
            val ksPath = System.getenv("KEYSTORE_PATH") ?: "${rootDir}/dummy-local.jks"
            storeFile = file(ksPath)
            storePassword = System.getenv("KEYSTORE_PASSWORD") ?: "dummy_local_password"
            keyAlias = System.getenv("KEY_ALIAS") ?: "dummy_local_alias"
            keyPassword = System.getenv("KEY_PASSWORD") ?: "dummy_local_password"
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            signingConfig = signingConfigs.getByName("release")
        }
        debug {
            isMinifyEnabled = false
            isDebuggable = true
        }
    }

    // ------------------------------------------------------------------
    // ABI splits — APK terpisah per arsitektur
    // ------------------------------------------------------------------
    splits {
        abi {
            isEnable = true
            reset()
            include("armeabi-v7a", "arm64-v8a")
            isUniversalApk = false
        }
    }

    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
            version = "3.22.1"
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        viewBinding = true
    }

    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }
}

// ------------------------------------------------------------------
// (Opsional) versionCode unik per-ABI split.
// ------------------------------------------------------------------
val abiVersionCodeOffset = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2)

androidComponents {
    onVariants { variant ->
        variant.outputs.forEach { output ->
            val abiName = output.filters
                .find { it.filterType == com.android.build.api.variant.FilterConfiguration.FilterType.ABI }
                ?.identifier
            val offset = abiVersionCodeOffset[abiName]
            if (offset != null) {
                output.versionCode.set(offset * 1_000_000 + appVersionCode)
                output.versionName.set(appVersionName)
            }
        }
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.1.4")
}
