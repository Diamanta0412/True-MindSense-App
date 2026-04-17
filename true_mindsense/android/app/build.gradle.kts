plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.true_mindsense"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.true_mindsense"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Corrected Kotlin syntax for lists
        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a", "x86_64")
        } 
    }

    aaptOptions {
        // Corrected Kotlin syntax
        noCompress += "tflite"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    val tfliteVersion = "2.16.1"

    implementation("org.tensorflow:tensorflow-lite:$tfliteVersion")
    implementation("org.tensorflow:tensorflow-lite-api:$tfliteVersion")
    implementation("org.tensorflow:tensorflow-lite-select-tf-ops:$tfliteVersion")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")

}

configurations.all {
    resolutionStrategy {
        force(
            "org.tensorflow:tensorflow-lite:2.16.1",
            "org.tensorflow:tensorflow-lite-api:2.16.1",
            "org.tensorflow:tensorflow-lite-select-tf-ops:2.16.1"
        )
    }
}
