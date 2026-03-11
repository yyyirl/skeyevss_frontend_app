import 'package:flutter/material.dart';

enum RestRequestListParamsEvent { clear, update }

/// 列表数据筛选变化
class RestRequestListParamsChangedProvider extends ChangeNotifier {
  RestRequestListParamsEvent? _type;

  RestRequestListParamsEvent? get type => _type;

  bool get isClear => _type == RestRequestListParamsEvent.clear;

  bool get isUpdate => _type == RestRequestListParamsEvent.update;

  void set(RestRequestListParamsEvent v) {
    _type = v;
    notifyListeners();
  }
}
