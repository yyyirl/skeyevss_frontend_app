import 'package:flutter/material.dart';

import 'theme_cache.dart';

/// 主题提供者
/// 用于管理应用主题模式，通过 ChangeNotifier 通知 UI 更新
class ThemeProvider extends ChangeNotifier {
  /// 当前主题模式
  ThemeMode _themeMode = ThemeCache.instance.get() ?? ThemeMode.system;

  /// 获取当前主题模式
  ThemeMode get themeMode => _themeMode;

  /// 设置主题模式
  /// [value] 新的主题模式
  /// 设置后会保存到缓存并通知所有监听者
  set themeMode(ThemeMode value) {
    if (_themeMode == value) {
      return;
    }

    _themeMode = value;
    _onThemeChanged();
  }

  /// 检查是否为深色模式
  /// 如果主题模式为 system，则根据系统设置判断
  bool get isDarkMode {
    return _themeMode == ThemeMode.system
        ? WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark
        : _themeMode == ThemeMode.dark;
  }

  /// 主题变更处理
  /// 保存到缓存并通知监听者
  void _onThemeChanged() {
    ThemeCache.instance.set(_themeMode);
    notifyListeners();
  }

  /// 切换主题
  /// [isDark] true 表示切换到深色模式，false 表示切换到浅色模式
  void toggle(bool isDark) {
    themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  /// 设置为跟随系统主题
  void setSystemTheme() {
    themeMode = ThemeMode.system;
  }

  /// 设置为浅色主题
  void setLightTheme() {
    themeMode = ThemeMode.light;
  }

  /// 设置为深色主题
  void setDarkTheme() {
    themeMode = ThemeMode.dark;
  }
}
