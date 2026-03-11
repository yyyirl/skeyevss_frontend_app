import 'cache_hive.dart';

/// 缓存基类
/// 提供统一的缓存操作接口，支持普通缓存和带过期时间的缓存
abstract class BaseCacheMode {
  /// 获取缓存键名
  /// 子类必须实现此方法以提供唯一的缓存键
  String getKey();

  /// 设置缓存值
  /// [value] 要缓存的值
  Future<void> setCache<T>(T value) async {
    final key = getKey();
    await CacheHive.instance.set(key, value);
  }

  /// 设置带过期时间的缓存
  /// [value] 要缓存的值
  /// [duration] 缓存有效期
  Future<void> setCacheWithExpiry<T>(
    T value, {
    required Duration duration,
  }) async {
    await CacheHive.instance.set(getKey(), {
      '_value': value,
      '_expiry': DateTime.now().add(duration).millisecondsSinceEpoch,
      '_type': 'expiring_cache',
    });
  }

  /// 获取缓存值
  /// [fromJson] 可选的 JSON 转换函数，用于将 Map 转换为目标类型
  /// 返回缓存的值，如果不存在或已过期则返回 null
  T? getCache<T>({T Function(Map<String, dynamic>)? fromJson}) {
    if (T.toString() == 'String' || T.toString() == 'num') {
      return CacheHive.instance.getRaw<T>(getKey());
    }

    // 先获取原始数据
    final rawData = CacheHive.instance.getRaw<Map<String, dynamic>>(getKey());
    if (rawData == null) {
      return null;
    }

    // 检查是否是带过期时间的缓存
    if (rawData.containsKey('_type') && rawData['_type'] == 'expiring_cache') {
      final expiry = rawData['_expiry'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;

      if (now > expiry) {
        // 缓存已过期，删除
        deleteCache();
        return null;
      }

      final value = rawData['_value'];
      if (value is T) {
        return value;
      }

      if (T is Map<String, dynamic> && value is Map) {
        return value as T;
      }

      return null;
    }

    // 普通缓存，使用fromJson转换
    if (fromJson != null) {
      return CacheHive.instance.get<T>(getKey(), fromJson);
    }

    // 如果没有提供fromJson，尝试直接返回
    if (rawData is T) {
      return rawData as T;
    }

    return null;
  }

  /// 删除缓存值
  Future<void> deleteCache() async {
    await CacheHive.instance.delete(getKey());
  }

  /// 检查是否存在有效缓存
  /// 对于带过期时间的缓存，会自动检查是否过期
  /// 返回 true 表示缓存存在且有效，false 表示不存在或已过期
  Future<bool> checkCacheExists() async {
    final rawData = CacheHive.instance.getRaw<Map<String, dynamic>>(getKey());
    if (rawData == null) return false;

    // 检查是否是带过期时间的缓存
    if (rawData.containsKey('_type') && rawData['_type'] == 'expiring_cache') {
      final expiry = rawData['_expiry'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;

      if (now > expiry) {
        // 缓存已过期，删除
        await deleteCache();
        return false;
      }

      return true;
    }

    return true;
  }

  /// 获取缓存过期时间（毫秒时间戳）
  /// 如果不存在或永不过期则返回 null
  int? getCacheExpiryTime() {
    final rawData = CacheHive.instance.getRaw<Map<String, dynamic>>(getKey());
    if (rawData == null || !rawData.containsKey('_type') || rawData['_type'] != 'expiring_cache') {
      return null;
    }

    return rawData['_expiry'] as int?;
  }

  /// 检查缓存是否已过期
  /// 返回 true 表示已过期，false 表示未过期或永不过期
  bool isExpired() {
    final expiryTime = getCacheExpiryTime();
    if (expiryTime == null) return false;

    return DateTime.now().millisecondsSinceEpoch > expiryTime;
  }

  /// 清除所有缓存
  static Future<void> clearAll() async {
    await CacheHive.instance.clear();
  }

  /// 获取缓存大小（缓存项数量）
  static Future<int> getCacheSize() async {
    return await CacheHive.instance.getSize();
  }

  /// 获取所有缓存键
  static List<String> getAllKeys() {
    return CacheHive.instance.getKeys();
  }
}
