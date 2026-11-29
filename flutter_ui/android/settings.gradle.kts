// Flutter 工程的 Gradle 入口（Kotlin DSL，与 Flutter 现在的模板一致）。
// local.properties 由 flutter 工具在构建时写好，仓库里不提交。
//
// 版本不是随手写的：Flutter 要求 Gradle >= 9.3.1，而它自己声明「已知且 Kotlin 支持完整」
// 的 AGP 上限是 9.3.1，配套 Kotlin 插件 2.4.20。改这三个值时三个要一起对。
pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

include(":app")
