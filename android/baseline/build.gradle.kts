// baseline 공통 네이티브 코드 라이브러리 (baseline 소유). 모든 프로젝트에서 같은 경로·패키지로 유지해 merge 충돌을 없앤다.
import java.nio.file.Paths
import java.util.Properties

plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.plugin.serialization")
}

// 공통 코드가 Flutter 엔진 API(BinaryMessenger, FlutterFragmentActivity 등)를 컴파일하기 위한 참조.
// 실행 시 엔진은 앱 모듈(Flutter Gradle 플러그인)이 제공하므로 compileOnly로 둔다.
val flutterEngineVersion: String = run {
    val properties = Properties()
    rootProject.file("local.properties").inputStream().use { properties.load(it) }
    val flutterSdk = properties.getProperty("flutter.sdk")
    "1.0.0-" + Paths.get(flutterSdk, "bin", "cache", "engine.stamp").toFile().readText().trim()
}

android {
    namespace = "com.brownik.baseline.core"
    compileSdk = 36

    defaultConfig {
        minSdk = 28
        consumerProguardFiles("consumer-rules.pro")
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        viewBinding = true
        dataBinding = true
    }
}

dependencies {
    compileOnly("io.flutter:flutter_embedding_release:$flutterEngineVersion")

    api("androidx.browser:browser:1.9.0")
    api("androidx.appcompat:appcompat:1.7.1")
    api("androidx.core:core-ktx:1.17.0")

    // Firebase
    api(platform("com.google.firebase:firebase-bom:34.19.0"))
    api("com.google.firebase:firebase-analytics")
    api("com.google.firebase:firebase-crashlytics")
    api("com.google.firebase:firebase-config")
    api("com.google.firebase:firebase-messaging")

    // Legacy
    api("androidx.legacy:legacy-support-core-utils:1.0.0")

    // UI
    api("androidx.constraintlayout:constraintlayout:2.2.1")
    api("androidx.fragment:fragment-ktx:1.8.9")

    // ViewModel
    api("androidx.lifecycle:lifecycle-viewmodel-ktx:2.9.4")
    api("androidx.lifecycle:lifecycle-livedata-ktx:2.9.4")

    // Security
    api("androidx.security:security-crypto:1.1.0")

    // Coroutine
    api("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")

    // Network
    api("com.squareup.retrofit2:retrofit:3.0.0")
    api("com.squareup.retrofit2:converter-gson:3.0.0")
    api("com.squareup.moshi:moshi-kotlin:1.15.2")
    api("com.squareup.okhttp3:logging-interceptor:5.3.2")

    // Lottie
    api("com.airbnb.android:lottie:6.7.1")

    // Restore Credentials (Google Play Zero-Tap Sign-In 복원, 2027-04 필수). 1.5.0 이상 필요
    api("androidx.credentials:credentials:1.6.0")
    api("androidx.credentials:credentials-play-services-auth:1.6.0")

    // Serialization
    api("org.jetbrains.kotlinx:kotlinx-serialization-json:1.9.0")

    // Social
    api("com.navercorp.nid:oauth:5.11.0")
    api("com.kakao.sdk:v2-user:2.26.0")
    api("com.kakao.sdk:v2-share:2.26.0")
    api("com.kakao.sdk:v2-navi:2.26.0")

    // Window
    api("androidx.window:window:1.5.1")
    api("androidx.window:window-java:1.5.1")

    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
