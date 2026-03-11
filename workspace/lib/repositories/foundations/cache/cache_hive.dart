import 'dart:convert';

import 'package:hive_flutter/adapters.dart';

/// Hive 缓存实现类
/// 使用 Hive 作为本地存储引擎，提供键值对存储功能
/// 单例模式，确保全局只有一个缓存实例
class CacheHive {
  /// 单例实例
  static final CacheHive _instance = CacheHive._internal();

  /// 获取单例实例
  factory CacheHive() {
    return _instance;
  }

  /// 私有构造函数
  CacheHive._internal();

  /// 获取单例实例（静态访问）
  static CacheHive get instance => _instance;

  /// Hive Box 实例
  late Box<String> _box;

  /// 是否已初始化
  bool _isInitialized = false;

  /// 初始化 Hive 缓存
  /// [boxName] 可选的 Box 名称，默认为 'local-cache'
  Future<void> init({String? boxName}) async {
    if (_isInitialized) return;

    await Hive.initFlutter();
    _box = await Hive.openBox<String>(boxName ?? 'local-cache');
    _isInitialized = true;
  }

  /// 检查是否已初始化
  bool get isInitialized => _isInitialized;

  /// 设置缓存
  /// [key] 缓存键
  /// [value] 缓存值（会自动序列化为 JSON）
  Future<void> set<T>(String key, T value) async {
    if (!_isInitialized) {
      await init();
    }

    final String content;
    if (value is String) {
      content = value;
    } else if (value is num) {
      content = value.toString();
    } else {
      content = jsonEncode(value);
    }

    await _box.put(key, content);
  }

  /// 获取缓存（使用 fromJson 转换）
  /// [key] 缓存键
  /// [fromJson] JSON 转换函数，用于将 Map 转换为目标类型
  /// 返回解析后的数据，如果不存在或解析失败则返回 null
  T? get<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    if (!_isInitialized) return null;

    final jsonString = _box.get(key);
    if (jsonString == null) return null;

    try {
      return fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
    } catch (e) {
      // 解析失败，删除损坏的数据
      _box.delete(key);
      return null;
    }
  }

  /// 获取原始缓存数据（不转换）
  /// [key] 缓存键
  /// 返回原始 JSON 数据，如果不存在或解析失败则返回 null
  T? getRaw<T>(String key) {
    if (!_isInitialized) return null;

    final data = _box.get(key);
    if (data == null) return null;

    if (T.toString() == 'String' || T.toString() == 'num') {
      return data as T;
    }

    try {
      return jsonDecode(data) as T;
    } catch (e) {
      // 解析失败，删除损坏的数据
      _box.delete(key);
      return null;
    }
  }

  /// 获取字符串缓存
  /// [key] 缓存键
  /// 返回字符串值，如果不存在则返回 null
  String? getString(String key) {
    if (!_isInitialized) return null;
    return _box.get(key);
  }

  /// 获取数字缓存
  /// [key] 缓存键
  /// 返回数字值，如果不存在或解析失败则返回 null
  num? getNumber(String key) {
    if (!_isInitialized) return null;

    final value = _box.get(key);
    if (value == null) return null;

    try {
      return num.parse(value);
    } catch (e) {
      return null;
    }
  }

  /// 获取布尔缓存
  /// [key] 缓存键
  /// 返回布尔值，如果不存在或解析失败则返回 null
  bool? getBool(String key) {
    if (!_isInitialized) return null;

    final value = _box.get(key);
    if (value == null) return null;

    try {
      return value.toLowerCase() == 'true';
    } catch (e) {
      return null;
    }
  }

  /// 删除缓存
  /// [key] 缓存键
  Future<void> delete(String key) async {
    if (!_isInitialized) return;
    await _box.delete(key);
  }

  /// 清空所有缓存
  Future<void> clear() async {
    if (!_isInitialized) return;
    await _box.clear();
  }

  /// 获取缓存大小（缓存项数量）
  Future<int> getSize() async {
    if (!_isInitialized) return 0;
    return _box.length;
  }

  /// 获取所有缓存键
  /// 返回所有缓存键的列表
  List<String> getKeys() {
    if (!_isInitialized) return [];
    return _box.keys.cast<String>().toList();
  }

  /// 检查键是否存在
  /// [key] 缓存键
  /// 返回 true 表示存在，false 表示不存在
  bool containsKey(String key) {
    if (!_isInitialized) return false;
    return _box.containsKey(key);
  }

  /// 批量删除缓存
  /// [keys] 要删除的缓存键列表
  Future<void> deleteMultiple(List<String> keys) async {
    if (!_isInitialized) return;

    for (final key in keys) {
      await _box.delete(key);
    }
  }

  /// 根据前缀删除缓存
  /// [prefix] 键前缀
  /// 删除所有以指定前缀开头的缓存项
  Future<void> deleteWithPrefix(String prefix) async {
    if (!_isInitialized) return;

    final keysToDelete = _box.keys.cast<String>().where((key) => key.startsWith(prefix)).toList();

    for (final key in keysToDelete) {
      await _box.delete(key);
    }
  }

  /// 关闭缓存
  /// 关闭 Hive Box，释放资源
  Future<void> close() async {
    if (!_isInitialized) return;
    await _box.close();
    _isInitialized = false;
  }
}
