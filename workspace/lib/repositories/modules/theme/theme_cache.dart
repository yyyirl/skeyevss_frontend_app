import 'package:flutter/material.dart';

import '../../foundations/cache/base_mode.dart';
import 'theme_model.dart';

/// 主题缓存
/// 用于持久化存储用户选择的主题模式
class ThemeCache extends BaseCacheMode {
  /// 单例实例
  static final ThemeCache _instance = ThemeCache._internal();

  /// 获取单例实例
  factory ThemeCache() {
    return _instance;
  }

  /// 私有构造函数
  ThemeCache._internal();

  /// 获取单例实例（静态访问）
  static ThemeCache get instance => _instance;

  @override
  String getKey() => 'app-theme';

  /// 设置主题模式
  /// [mode] 主题模式（light/dark/system）
  void set(ThemeMode mode) {
    setCache(ThemeModel(mode: mode).toMap());
  }

  /// 获取主题模式
  /// 返回缓存的主题模式，如果不存在则返回系统默认模式
  ThemeMode? get() {
    final result = getCache<Map<String, dynamic>>();
    if (result is Map<String, dynamic>) {
      return ThemeModel.readFromMap(result).mode;
    }

    return ThemeMode.system;
  }
}
