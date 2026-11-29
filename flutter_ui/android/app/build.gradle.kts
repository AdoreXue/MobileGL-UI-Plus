plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // Flutter 的 Gradle 插件必须排在 Android 与 Kotlin 插件之后。
    id("dev.flutter.flutter-gradle-plugin")
}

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

    buildTypes {
        release {
            // 壳包只用于自己验收，沿用 debug 签名；接回渲核打包时换回仓库的 keystore。
            signingConfig = signingConfigs.getByName("debug")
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
