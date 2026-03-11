import '../../foundations/cache/base_mode.dart';
import 'app_model.dart';

/// 刷新变更缓存
/// 用于跟踪数据刷新状态，缓存有效期为 1 秒
class RefreshChangedCache extends BaseCacheMode {
  /// 单例实例
  static final RefreshChangedCache _instance = RefreshChangedCache._internal();

  /// 获取单例实例
  factory RefreshChangedCache() {
    return _instance;
  }

  /// 私有构造函数
  RefreshChangedCache._internal();

  /// 获取单例实例（静态访问）
  static RefreshChangedCache get instance => _instance;

  @override
  String getKey() => 'refresh-changed';

  /// 设置刷新标识
  /// [uniqueId] 唯一标识符
  void set(String uniqueId) {
    setCacheWithExpiry(uniqueId, duration: const Duration(seconds: 1));
  }

  /// 获取刷新标识
  /// 返回缓存的唯一标识符，如果不存在则返回空字符串
  String get() => getCache<String>() ?? '';
}

/// 服务器地址
class ServerHostCache extends BaseCacheMode {
  /// 单例实例
  static final ServerHostCache _instance = ServerHostCache._internal();

  /// 获取单例实例
  factory ServerHostCache() {
    return _instance;
  }

  /// 私有构造函数
  ServerHostCache._internal();

  /// 获取单例实例（静态访问）
  static ServerHostCache get instance => _instance;

  @override
  String getKey() => 'server-ip';

  /// [ip] 服务器ip
  void set(String ip) {
    setCache(ip);
  }

  String get() => getCache<String>() ?? '';
}

/// 服务器接口端口
class ServerRestPortCache extends BaseCacheMode {
  /// 单例实例
  static final ServerRestPortCache _instance = ServerRestPortCache._internal();

  /// 获取单例实例
  factory ServerRestPortCache() {
    return _instance;
  }

  /// 私有构造函数
  ServerRestPortCache._internal();

  /// 获取单例实例（静态访问）
  static ServerRestPortCache get instance => _instance;

  @override
  String getKey() => 'server-rest-port';

  /// [port] 服务器port
  void set(String port) {
    setCache(port);
  }

  String get() => getCache<String>() ?? Config.defaultRestPort.toString();
}

/// 服务器地址
class ServerWebPortCache extends BaseCacheMode {
  /// 单例实例
  static final ServerWebPortCache _instance = ServerWebPortCache._internal();

  /// 获取单例实例
  factory ServerWebPortCache() {
    return _instance;
  }

  /// 私有构造函数
  ServerWebPortCache._internal();

  /// 获取单例实例（静态访问）
  static ServerWebPortCache get instance => _instance;

  @override
  String getKey() => 'server-web-port';

  /// [port] 服务器port
  void set(String port) {
    setCache(port);
  }

  String get() => getCache<String>() ?? Config.defaultWebPort.toString();
}

bool serverSetState() => ServerHostCache.instance.get() != '' && ServerRestPortCache.instance.get() != '' && ServerWebPortCache.instance.get() != '';