import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'app_cache.dart';

/// 刷新变更提供者
/// 用于管理数据刷新状态
class RefreshChangedProvider extends ChangeNotifier {
  /// 当前刷新标识
  String _item = '';

  /// 检查刷新是否完成
  /// 返回 true 表示刷新已完成，false 表示未完成或未开始
  bool get done {
    final cache = RefreshChangedCache.instance.get();
    if (cache == "" && _item == "") {
      return false;
    }

    return _item != cache;
  }

  /// 触发刷新
  /// 生成新的刷新标识，3 秒后更新缓存
  void set() {
    _item = Uuid().v4();

    Future.delayed(const Duration(seconds: 3), () {
      RefreshChangedCache.instance.set(_item);
    });

    notifyListeners();
  }
}

/// app bar设置
class AppBarProvider extends ChangeNotifier {
  /// 标题
  String _title = '';

  String get title => _title;

  void setTitle(String v) {
    _title = v;
    notifyListeners();
  }

  /// app bar右侧组件
  List<Widget> _rightWidgets = [];

  List<Widget> get rightWidgets => _rightWidgets;

  void setRightWidgets(List<Widget> v) {
    _rightWidgets = v;
    notifyListeners();
  }

  /// 显示隐藏
  int visibleCounter = 0;

  bool _visible = true;

  bool get visible => _visible;

  void setVisible(bool v) {
    _visible = v;
    visibleCounter += 1;
    notifyListeners();
  }
}
