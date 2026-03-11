import 'dart:async';

/// 登录超时事件
/// 当用户登录状态过期时触发
class LoginTimeoutEvent {}

/// 应用事件总线
/// 用于在应用内传递全局事件，采用单例模式
class AppEventBus {
  /// 单例实例
  static final AppEventBus _instance = AppEventBus._internal();

  /// 获取单例实例
  factory AppEventBus() => _instance;

  /// 私有构造函数
  AppEventBus._internal();

  /// 登录超时事件流控制器
  final StreamController<LoginTimeoutEvent> _loginTimeoutController = StreamController<LoginTimeoutEvent>.broadcast();

  /// 登录超时事件流
  /// 监听此流以响应登录超时事件
  Stream<LoginTimeoutEvent> get onLoginTimeout => _loginTimeoutController.stream;

  /// 通知登录超时
  /// 触发登录超时事件
  void notifyLoginTimeout() {
    _loginTimeoutController.add(LoginTimeoutEvent());
  }

  /// 释放资源
  /// 关闭所有事件流控制器
  void dispose() {
    _loginTimeoutController.close();
  }
}

/// 全局应用事件总线实例
final appEventBus = AppEventBus();
