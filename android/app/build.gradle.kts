import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.serialization")
    id("com.google.devtools.ksp")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    id("dev.flutter.flutter-gradle-plugin")
    id("dagger.hilt.android.plugin")
}

// 프로젝트별 고유 값은 android/project.properties(프로젝트 소유)에서 읽는다.
val projectProperties = Properties().apply {
    rootProject.file("project.properties").inputStream().use { load(it) }
}
fun projectValue(key: String): String = projectProperties.getProperty(key, "")

// 릴리즈 서명 정보는 android/key.properties(git 제외)에서 읽는다. 형식은 key.properties.example 참고.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.brownik.baseline"
    ndkVersion = "28.2.13676358"
    compileSdk = 36

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    externalNativeBuild {
        cmake {
            version = "4.0.2"
        }
    }

    packaging {
        resources {
            excludes += "META-INF/**"
        }
    }

    androidComponents {
        onVariants { variant ->
            val appName = projectValue("apkName")
            val buildType = variant.buildType
            val versionName = variant.outputs.first().versionName.get()
            val apkName = "${appName}-${buildType}-v${versionName}.apk"

            variant.outputs.forEach { output ->
                (output as? com.android.build.api.variant.impl.VariantOutputImpl)?.outputFileName?.set(
                    apkName
                )
            }
        }
    }

    defaultConfig {
        applicationId = projectValue("applicationId")
        minSdk = 28
        targetSdk = 36
        versionCode = projectValue("versionCode").toInt()
        versionName = projectValue("versionName")

        resValue("string", "app_name", projectValue("appLabel"))
        resValue("string", "scheme", projectValue("scheme"))
        resValue("string", "native_app_key", projectValue("kakaoNativeAppKey"))
        resValue("string", "kakao_app_key", "kakao" + projectValue("kakaoNativeAppKey"))
        resValue("string", "client_id", projectValue("naverClientId"))
        resValue("string", "client_secret", projectValue("naverClientSecret"))
        resValue("string", "client_name", projectValue("naverClientName"))
    }

    signingConfigs {
        create("release") {
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
        }
    }

    buildTypes {
        debug {
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            signingConfig = signingConfigs.getByName("release")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    buildFeatures {
        // project.properties 값을 문자열 리소스로 생성 (AGP 9 기본 비활성)
        resValues = true
        viewBinding = true
        dataBinding = true
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.browser:browser:1.9.0")
    implementation("androidx.appcompat:appcompat:1.7.1")
    implementation("androidx.core:core-ktx:1.17.0")

    // Hilt
    implementation("com.google.dagger:hilt-android:2.61")
    ksp("com.google.dagger:hilt-android-compiler:2.61")

    // Firebase
    implementation(platform("com.google.firebase:firebase-bom:34.19.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-crashlytics")
    implementation("com.google.firebase:firebase-config")
    implementation("com.google.firebase:firebase-messaging")

    // Legacy
    implementation("androidx.legacy:legacy-support-core-utils:1.0.0")

    // UI
    implementation("androidx.constraintlayout:constraintlayout:2.2.1")
    implementation("androidx.fragment:fragment-ktx:1.8.9")

    // ViewModel
    implementation("androidx.lifecycle:lifecycle-viewmodel-ktx:2.9.4")
    implementation("androidx.lifecycle:lifecycle-livedata-ktx:2.9.4")

    // Security
    implementation("androidx.security:security-crypto:1.1.0")

    // Coroutine
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")

    // Network
    implementation("com.squareup.retrofit2:retrofit:3.0.0")
    implementation("com.squareup.retrofit2:converter-gson:3.0.0")
    implementation("com.squareup.moshi:moshi-kotlin:1.15.2")
    implementation("com.squareup.okhttp3:logging-interceptor:5.3.2")

    // Lottie
    implementation("com.airbnb.android:lottie:6.7.1")

    // Serialization
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.9.0")

    // Social
    implementation("com.navercorp.nid:oauth:5.11.0")
    implementation("com.kakao.sdk:v2-user:2.26.0")
    implementation("com.kakao.sdk:v2-share:2.26.0")
    implementation("com.kakao.sdk:v2-navi:2.26.0")

    // Desugaring
    implementation("androidx.window:window:1.5.1")
    implementation("androidx.window:window-java:1.5.1")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
