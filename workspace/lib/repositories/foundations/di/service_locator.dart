/// 服务定位器模式（简单版）
/// 用于依赖注入，替代全局单例
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._();
  factory ServiceLocator() => _instance;
  ServiceLocator._();

  final Map<Type, dynamic> _services = {};
  final Map<Type, dynamic Function()> _factories = {};

  /// 注册单例服务
  void registerSingleton<T>(T instance) {
    _services[T] = instance;
  }

  /// 注册工厂方法
  void registerFactory<T>(T Function() factory) {
    _factories[T] = factory;
  }

  /// 获取服务
  T get<T>() {
    if (_services.containsKey(T)) {
      return _services[T] as T;
    }
    if (_factories.containsKey(T)) {
      final instance = _factories[T]!() as T;
      _services[T] = instance; // 缓存工厂创建的对象
      return instance;
    }
    throw Exception('Service $T not registered');
  }

  /// 检查服务是否已注册
  bool isRegistered<T>() {
    return _services.containsKey(T) || _factories.containsKey(T);
  }

  /// 清除所有服务（主要用于测试）
  void reset() {
    _services.clear();
    _factories.clear();
  }
}

/// 全局服务定位器实例
final serviceLocator = ServiceLocator();
