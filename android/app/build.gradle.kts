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
        // 비어 있으면 baseline 라이브러리 기본값(NUBIZ_HELP_DESK_CHANNEL) 사용
        projectValue("notificationChannelId").takeIf { it.isNotEmpty() }?.let {
            resValue("string", "notification_channel_id", it)
        }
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
    // baseline 공통 네이티브 코드 (채널, 유틸, 모델, 공통 SDK 의존성)
    implementation(project(":baseline"))

    // Hilt
    implementation("com.google.dagger:hilt-android:2.61")
    ksp("com.google.dagger:hilt-android-compiler:2.61")

    // Desugaring
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
