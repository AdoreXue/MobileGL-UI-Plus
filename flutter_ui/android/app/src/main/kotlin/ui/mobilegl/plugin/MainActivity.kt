// SPDX-License-Identifier: LGPL-3.0-only
package ui.mobilegl.plugin

import io.flutter.embedding.android.FlutterActivity

/**
 * 壳这一版只负责把 Flutter 那层挂起来。
 *
 * 渲核注入（NativeEnv）、配置读写、自检这些能力还在旧模块里，等对应页面重做时再通过
 * MethodChannel 接回来——现在没有任何 channel，所以这里不需要额外代码。
 */
class MainActivity : FlutterActivity()
