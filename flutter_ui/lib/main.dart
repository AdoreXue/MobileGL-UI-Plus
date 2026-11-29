// SPDX-License-Identifier: LGPL-3.0-only
//
// Flutter 壳：这次只做「导航 + 主题」，四个标签页里都是占位，内容等点单后再逐个填。
// 旧版每个页面做过什么，留在仓库的 legacy-examples/ 里做对照，不在这个工程里编译。
//
// 主题特意只写 colorScheme 和底色：AppBarTheme / CardTheme 这些子主题类在各版本里改过名
// （AppBarTheme → AppBarThemeData 之类），写在组件上也够用，省得被 Flutter 版本卡住。

import 'dart:io' show Platform;

import 'package:flutter/material.dart';

/// 品牌主色：图标里那块琥珀橙，和旧版配色同一支。
const Color brandSeed = Color(0xFFA44E00);

/// 壳的版本号；出包时安卓侧的 versionName 由 CI 覆盖。
const String shellVersion = '0.1.0-shell';

void main() => runApp(const MobileGlApp());

class MobileGlApp extends StatelessWidget {
  const MobileGlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MobileGL_UI_Plus',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const ShellPage(),
    );
  }
}

/// 主题只保留旧版的三条决定：品牌色带、浅色底压成纯白、卡片 20dp 圆角。
ThemeData buildTheme(Brightness brightness) {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: brandSeed,
    brightness: brightness,
  );
  final Color pageColor =
      brightness == Brightness.light ? Colors.white : scheme.surface;
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: pageColor,
  );
}

/// 一个标签页的骨架信息：标题、图标，以及旧版这一页是干什么的。
class TabSpec {
  const TabSpec(this.label, this.icon, this.selectedIcon, this.summary);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String summary;
}

const List<TabSpec> shellTabs = <TabSpec>[
  TabSpec(
    '首页',
    Icons.home_outlined,
    Icons.home,
    '旧版打开就看到三行状态：当前后端、包装器是否生效、自检结论。',
  ),
  TabSpec(
    '渲染',
    Icons.memory_outlined,
    Icons.memory,
    '旧版这里是后端选择、关键开关，以及驱动包和自检的入口。',
  ),
  TabSpec(
    '信息',
    Icons.info_outline,
    Icons.info,
    '旧版这里是 SoC、内存、存储、屏幕和渲染核心版本。',
  ),
  TabSpec(
    '设置',
    Icons.settings_outlined,
    Icons.settings,
    '旧版这里是配色来源、主题，以及其它全局开关。',
  ),
];

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color pageColor =
        Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : scheme.surface;
    final TabSpec current = shellTabs[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text(current.label),
        backgroundColor: pageColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: <Widget>[
            _TabPlaceholder(tab: current),
            if (_index == 0) ...<Widget>[
              const SizedBox(height: 12),
              const _BuildInfo(),
            ],
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int value) => setState(() => _index = value),
        backgroundColor: pageColor,
        indicatorColor: scheme.primary.withAlpha(31),
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: <Widget>[
          for (final TabSpec spec in shellTabs)
            NavigationDestination(
              icon: Icon(spec.icon),
              selectedIcon: Icon(spec.selectedIcon),
              label: spec.label,
            ),
        ],
      ),
    );
  }
}

/// 占位卡：说明这一页在旧版里是什么，并标出「还没做」，避免看起来像坏了。
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.tab});

  final TabSpec tab;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(tab.selectedIcon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                '${tab.label}页',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tab.summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '功能待定',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 出包信息：用来确认手里这个包确实是 Flutter 壳，而不是装错了旧包。
class _BuildInfo extends StatelessWidget {
  const _BuildInfo();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Map<String, String> rows = <String, String>{
      '这一版': shellVersion,
      'Dart': Platform.version.split(' ').first,
      '平台': Platform.operatingSystem,
    };

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '构建信息',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final MapEntry<String, String> row in rows.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 72,
                    child: Text(
                      row.key,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.value,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 卡片外观与旧版保持一致：20dp 圆角、细描边、没有投影。
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withAlpha(102)),
      ),
      child: child,
    );
  }
}
