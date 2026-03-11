import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RouterManager {
  static final RouterManager _instance = RouterManager._internal();

  factory RouterManager() => _instance;

  RouterManager._internal();

  final List<String> _history = [];

  int _currentIndex = -1;

  void go(BuildContext context, String path) {
    if (_currentIndex < _history.length - 1) {
      _history.removeRange(_currentIndex + 1, _history.length);
    }

    if (_history.isEmpty || _history.last != path) {
      _history.add(path);
    }
    _currentIndex = _history.length - 1;

    if (context.mounted) {
      context.go(path);
    }
  }

  /// 是否可以返回
  bool canPop() {
    return _currentIndex >= 0;
  }

  /// 回到上一个记录的路由
  void pop(BuildContext context) {
    if (!canPop()) {
      debugPrint('⚠️ Cannot pop: already at root');
      return;
    }

    _currentIndex--;
    if (_currentIndex < 0) return;

    final previousPath = _history[_currentIndex];

    if (context.mounted) {
      context.go(previousPath);
    }
  }

  /// 获取当前路由
  String? currentPath() {
    if (_currentIndex >= 0 && _currentIndex < _history.length) {
      return _history[_currentIndex];
    }
    return null;
  }

  /// 清空历史
  void clearHistory([String? initialPath, bool? isRoot]) {
    _history.clear();
    if (initialPath != null) _history.add(initialPath);
    _currentIndex = isRoot == true ? 1 : 0;
  }

  /// 打印当前历史
  void debugPrintHistory() {
    debugPrint('PageRoute History: $_history');
    debugPrint('Current Index: $_currentIndex');
  }
}
