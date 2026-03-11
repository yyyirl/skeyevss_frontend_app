import 'package:flutter/material.dart';

import 'user_model.dart';

/// 用户提供者
/// 用于管理当前登录用户的状态，通过 ChangeNotifier 通知 UI 更新
class UserProvider extends ChangeNotifier {
  /// 当前用户模型
  UserModel? _item;

  /// 获取当前用户模型
  UserModel? get item => _item;

  /// 设置当前用户
  /// [item] 用户模型
  /// 设置后会通知所有监听者
  void set(UserModel item) {
    _item = item;
    notifyListeners();
  }
}
