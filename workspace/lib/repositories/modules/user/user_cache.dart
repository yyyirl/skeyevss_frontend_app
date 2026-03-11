import '../../foundations/cache/base_mode.dart';
import 'user_model.dart';

/// 用户缓存
/// 用于存储用户登录信息和认证令牌
class UserCache extends BaseCacheMode {
  /// 单例实例
  static final UserCache _instance = UserCache._internal();

  /// 获取单例实例
  factory UserCache() {
    return _instance;
  }

  /// 私有构造函数
  UserCache._internal();

  /// 获取单例实例（静态访问）
  static UserCache get instance => _instance;

  @override
  String getKey() => 'user-token';

  /// 设置用户令牌
  /// [data] 用户登录模型，包含令牌和过期时间
  /// 如果未指定过期时间，默认缓存 2 天
  void setToken(UserLoginModel data) {
    setCacheWithExpiry(
      data.toMap(),
      duration: data.expire == null ? Duration(days: 2) : Duration(milliseconds: data.expire!),
    );
  }

  /// 获取用户令牌
  /// 返回用户登录模型，如果不存在或已过期则返回 null
  UserLoginModel? getToken() {
    final result = getCache<Map<String, dynamic>>();
    if (result != null && result.containsKey('_value')) {
      return UserLoginModel.readFromMap(result['_value'] as Map<String, dynamic>);
    } else if (result is Map<String, dynamic>) {
      return UserLoginModel.readFromMap(result);
    }

    return null;
  }

  /// 检查用户是否已登录
  /// 返回 true 表示已登录，false 表示未登录
  bool isUserLoggedIn() {
    return getToken() != null;
  }

  /// 清除用户令牌
  /// 删除缓存的登录信息
  void clearToken() {
    deleteCache();
  }
}
