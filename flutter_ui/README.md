# Flutter 壳（flutter_ui）

界面重做的起点。这一版只有**导航 + 主题**：四个标签页（首页 / 渲染 / 信息 / 设置），
每页一张占位卡，说明旧版那页做过什么、并标出「功能待定」。

导航两套形态按宽度切换：窄屏用**贴着底边的标准 M3 底栏**，宽到 600dp 以上
（横屏手机 / 平板 / 折叠屏展开）换成**左侧导航轨**，不再占高度。
阈值在 `lib/main.dart` 顶部的 `railBreakpoint` 常量里。

- 包名：`ui.mobilegl.plugin`，与旧的 `ui.mobilegl.plugin.plus` 并行安装，方便对照。
- 渲核注入、配置读写、自检、驱动扫描这些**能力还在旧模块里**，等对应页面重做时通过
  MethodChannel 接回来；这一版没有任何 channel。
- 旧 Compose 界面按约定移到 `legacy-examples/`，只作对照，不参与编译。
- **这一版不带配色**：色带由近乎中性的种子生成，界面只有黑白灰；旧版的「配色来源（品牌/系统）」
  不再实现。

## 构建

只在 GitHub Actions 里构建，见 `.github/workflows/flutter-ui.yml`：

```sh
flutter analyze --no-fatal-infos
flutter build apk --release --target-platform android-arm64 \
  --build-name 26.11.1-shell --build-number <run>
```

版本号与插件模块同一套：`26.11.1-Dev.N`，`versionCode = 年×1e7 + 月×1e5 + 修订×1e3 + N`。
`N` 取 `build-plugin.yml` 与 `flutter-ui.yml` 在 `dev` 上成功次数之和 + 1，所以它始终大于
旧包的 `Dev.25x`；将来把壳的包名改成 `.plus` 接替旧包时，系统不会因为 versionCode 变小而
拒绝升级。界面「构建信息」里的版本通过 `--dart-define=APP_VERSION` 灌进来，与 APK 的
`versionName` 是同一个字符串（本地 `flutter run` 时显示 `dev`）。

`compileSdk` / `targetSdk` 跟着 `flutter.compileSdkVersion` 走，不写死版本号。工具链版本不是
随手选的：Flutter 要求 Gradle ≥ 9.3.1，AGP 用它声明「Kotlin 支持完整」的上限 9.3.1，配套
Kotlin 插件 2.4.20，JDK 21。Gradle wrapper 由 CI 临时生成（仓库不提交 wrapper）。

`android.newDsl=false` / `android.builtInKotlin=false` 是 AGP 9 的两个开关，在这里保持与 Flutter
模板一致的行为，不要删。

## 下一步（待点单）

功能由用户逐项确认后再做，每做一项补一次 CI 出包。可选的下一块：后端选择 + 关键开关 +
写入 `runtime.conf`（最小可用），然后是状态首页、自检与驱动、设备信息、设置、关于。
