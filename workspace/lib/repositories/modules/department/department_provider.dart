import 'package:flutter/material.dart';

import '../../foundations/model/tree_model.dart';
import 'department_model.dart';

/// 部门提供者
/// 用于管理部门树形结构数据，通过 ChangeNotifier 通知 UI 更新
class DepartmentProvider extends ChangeNotifier {
  /// 部门树列表
  List<TreeNode<DepartmentModel>>? _trees;

  /// 部门映射表（以 ID 为键）
  Map<int, TreeNode<DepartmentModel>>? _maps;

  /// 获取部门树列表
  List<TreeNode<DepartmentModel>>? get trees => _trees;

  /// 获取部门映射表
  /// 返回以部门 ID 为键的映射表，方便快速查找
  Map<int, TreeNode<DepartmentModel>> get maps => _maps ?? {};

  /// 设置部门树
  /// [item] 部门树列表
  /// 设置后会自动生成映射表并通知所有监听者
  void setTree(List<TreeNode<DepartmentModel>> item) {
    _trees = item;
    _maps = TreeNodeTools.toMap(_trees ?? []);

    notifyListeners();
  }
}
