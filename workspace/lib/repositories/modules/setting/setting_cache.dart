import '../../foundations/cache/base_mode.dart';
import 'setting_model.dart';

/// 系统配置缓存
/// 用于缓存系统配置信息，避免频繁请求服务器
class SystemConfigCache extends BaseCacheMode {
  /// 单例实例
  static final SystemConfigCache _instance = SystemConfigCache._internal();

  /// 获取单例实例
  factory SystemConfigCache() {
    return _instance;
  }

  /// 私有构造函数
  SystemConfigCache._internal();

  /// 获取单例实例（静态访问）
  static SystemConfigCache get instance => _instance;

  @override
  String getKey() => 'setting-config';

  /// 删除配置缓存
  void delete() {
    deleteCache();
  }

  /// 设置系统配置
  /// [data] 系统配置模型
  void set(SystemConfigModel data) {
    setCache(data.toMap());
  }

  /// 获取系统配置
  /// 返回缓存的系统配置模型，如果不存在则返回 null
  SystemConfigModel? get() {
    final result = getCache<Map<String, dynamic>>();
    if (result != null && result.containsKey('_value')) {
      return SystemConfigModel.readFromMap(result['_value'] as Map<String, dynamic>);
    } else if (result is Map<String, dynamic>) {
      return SystemConfigModel.readFromMap(result);
    }

    return null;
  }
}
