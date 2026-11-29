plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // Flutter 的 Gradle 插件必须排在 Android 与 Kotlin 插件之后。
    id("dev.flutter.flutter-gradle-plugin")
}

// 签名：优先用仓库那把 release keystore（CI 从 secret 还原），没有才退回 debug。
// debug 签名在 GitHub 上每次都是「全新机器 + 现场生成的新密钥」，装过上一版再装新版必然
// 报签名冲突（证书不一致）；用固定 keystore 才能覆盖升级。
val signStorePath: String? = System.getenv("SIGNING_STORE_FILE")
val signStorePassword: String? = System.getenv("SIGNING_STORE_PASSWORD")
val signKeyAlias: String? = System.getenv("SIGNING_KEY_ALIAS")
val signKeyPassword: String? = System.getenv("SIGNING_KEY_PASSWORD")
val releaseSigningReady: Boolean =
    signStorePath != null &&
        java.io.File(signStorePath).exists() &&
        !signStorePassword.isNullOrBlank() &&
        !signKeyAlias.isNullOrBlank() &&
        !signKeyPassword.isNullOrBlank()

// compileSdk / targetSdk 跟着 Flutter 自己声明的版本走，写死会在下次升级工具链时炸。
android {
    namespace = "ui.mobilegl.plugin"
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // 用户指定的包名：与旧的 ui.mobilegl.plugin.plus 并行安装，方便对照。
        applicationId = "ui.mobilegl.plugin"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseSigningReady) {
            create("release") {
                storeFile = file(signStorePath!!)
                storePassword = signStorePassword
                keyAlias = signKeyAlias
                keyPassword = signKeyPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (releaseSigningReady) {
                signingConfigs.getByName("release")
            } else {
                // 本地/没配 secret 的构建仍可出包，只是这次的包不能覆盖上一版。
                signingConfigs.getByName("debug")
            }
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
