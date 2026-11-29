// 这个文件不能省：Flutter 工具用「Gradle 根目录里有没有 build.gradle(.kts)」判断这是不是
// 一个 Gradle 工程；没有它，工具会去 android/AndroidManifest.xml 找清单，找不到就判成
// 已删除的 v1 embedding，直接中止构建。
//
// 其余内容与 Flutter 模板一致：把产物统一收到 flutter_ui/build 下。
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
