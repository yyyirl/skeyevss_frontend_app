import 'base_model.dart';

/// 树节点模型
/// 用于表示树形结构数据，支持任意类型的原始数据
class TreeNode<T extends BaseModel> {
  /// 节点 ID
  final int id;

  /// 父节点 ID
  final int pid;

  /// 节点名称
  final String name;

  /// 原始数据（可选）
  final T? raw;

  /// 子节点列表（可选）
  final List<TreeNode<T>>? children;

  /// 构造函数
  TreeNode({
    required this.id,
    required this.pid,
    required this.name,
    this.raw,
    this.children,
  });

  /// 从 JSON 创建树节点
  /// [data] JSON 数据
  /// [creator] 模型创建器，用于创建原始数据对象
  factory TreeNode.readFromMap({
    required Map<String, dynamic> data,
    required ModelCreator<T> creator,
  }) {
    return TreeNode<T>(
      id: data['id'] as int,
      pid: data['pid'] as int,
      name: data['name'] as String,
      raw: data['raw'] != null ? creator(data['raw'] as Map<String, dynamic>) : null,
      children: data['children'] != null
          ? (data['children'] as List<dynamic>).map(
              (child) {
                return TreeNode<T>.readFromMap(
                  data: child as Map<String, dynamic>,
                  creator: creator,
                );
              },
            ).toList()
          : null,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pid': pid,
      'name': name,
      'raw': raw?.toMap(),
      'children': children?.map((child) => child.toMap()).toList(),
    };
  }

  /// 复制并修改节点
  /// 返回一个新的节点实例，未指定的字段使用原值
  TreeNode<T> copyWith({
    int? id,
    int? pid,
    String? name,
    T? raw,
    List<TreeNode<T>>? children,
  }) {
    return TreeNode<T>(
      id: id ?? this.id,
      pid: pid ?? this.pid,
      name: name ?? this.name,
      raw: raw ?? this.raw,
      children: children ?? this.children,
    );
  }

  /// 是否为叶子节点（没有子节点）
  bool get isLeaf => children == null || children!.isEmpty;

  /// 是否有子节点
  bool get hasChildren => children != null && children!.isNotEmpty;
}

/// 树节点工具扩展
/// 提供树形结构的常用操作方法
extension TreeNodeTools on TreeNode {
  /// 根据 ID 查找节点
  /// [roots] 根节点列表
  /// [targetId] 目标节点 ID
  /// 返回找到的节点，如果不存在则返回 null
  static TreeNode<T>? findNodeById<T extends BaseModel>(List<TreeNode<T>> roots,
      int targetId,) {
    for (final root in roots) {
      final found = _findNodeInTree(root, targetId);
      if (found != null) return found;
    }
    return null;
  }

  /// 在树中递归查找节点（内部方法）
  static TreeNode<T>? _findNodeInTree<T extends BaseModel>(TreeNode<T> node,
      int targetId,) {
    if (node.id == targetId) return node;
    if (node.children != null) {
      for (final child in node.children!) {
        final found = _findNodeInTree(child, targetId);
        if (found != null) return found;
      }
    }
    return null;
  }

  /// 获取从根到目标节点的完整路径
  /// [roots] 根节点列表
  /// [targetId] 目标节点 ID
  /// 返回路径列表（从根到目标），如果不存在则返回 null
  static List<TreeNode<T>>? getPath<T extends BaseModel>(List<TreeNode<T>> roots,
      int targetId,) {
    for (final root in roots) {
      final path = _buildPath<T>(root, targetId, []);
      if (path != null) return path;
    }
    return null; // 未找到
  }

  /// 构建路径（内部方法）
  static List<TreeNode<T>>? _buildPath<T extends BaseModel>(TreeNode<T> node,
      int targetId,
      List<TreeNode<T>> currentPath,) {
    final newPath = List.of(currentPath)..add(node);
    if (node.id == targetId) {
      return newPath;
    }
    if (node.children != null) {
      for (final child in node.children!) {
        final result = _buildPath(child, targetId, newPath);
        if (result != null) return result;
      }
    }
    return null;
  }

  /// 遍历树（深度优先）
  /// [roots] 根节点列表
  /// 返回所有节点的列表（按深度优先顺序）
  static List<TreeNode<T>> traverse<T extends BaseModel>(List<TreeNode<T>> roots) {
    final result = <TreeNode<T>>[];
    for (final root in roots) {
      result.addAll(_traverseTree(root));
    }
    return result;
  }

  /// 遍历单个树（内部方法）
  static List<TreeNode<T>> _traverseTree<T extends BaseModel>(TreeNode<T> node) {
    final result = <TreeNode<T>>[node];
    if (node.children != null) {
      for (final child in node.children!) {
        result.addAll(_traverseTree(child));
      }
    }
    return result;
  }

  /// 过滤树
  /// [roots] 根节点列表
  /// [predicate] 过滤条件函数，返回 true 表示保留该节点
  /// 返回过滤后的树结构
  static List<TreeNode<T>> filter<T extends BaseModel>(List<TreeNode<T>> roots,
      bool Function(TreeNode<T>) predicate,) {
    final newRoots = <TreeNode<T>>[];
    for (final root in roots) {
      final filtered = _filterTree(root, predicate);
      if (filtered != null) {
        newRoots.add(filtered);
      }
    }
    return newRoots;
  }

  /// 过滤单个树（内部方法）
  static TreeNode<T>? _filterTree<T extends BaseModel>(TreeNode<T> node,
      bool Function(TreeNode<T>) predicate,) {
    final filteredChildren = <TreeNode<T>>[];
    if (node.children != null) {
      for (final child in node.children!) {
        final filteredChild = _filterTree(child, predicate);
        if (filteredChild != null) {
          filteredChildren.add(filteredChild);
        }
      }
    }

    final shouldKeepSelf = predicate(node);

    if (shouldKeepSelf) {
      return node.copyWith(
        children: filteredChildren.isEmpty ? null : filteredChildren,
      );
    }

    if (filteredChildren.isNotEmpty) {
      return TreeNode<T>(
        id: node.id,
        pid: node.pid,
        name: node.name,
        raw: null,
        children: filteredChildren,
      );
    }

    return null;
  }

  /// 将树列表转换为 Map
  /// [roots] 根节点列表
  /// 返回以节点 ID 为键的 Map
  static Map<int, TreeNode<T>> toMap<T extends BaseModel>(List<TreeNode<T>> roots) {
    final map = <int, TreeNode<T>>{};
    for (final root in roots) {
      map.addAll(_treeToMap(root));
    }
    return map;
  }

  /// 将单个树转换为 Map（内部方法）
  static Map<int, TreeNode<T>> _treeToMap<T extends BaseModel>(TreeNode<T> node) {
    final map = <int, TreeNode<T>>{node.id: node};
    if (node.children != null) {
      for (final child in node.children!) {
        map.addAll(_treeToMap(child));
      }
    }
    return map;
  }

  /// 获取所有叶子节点
  /// [roots] 根节点列表
  /// 返回所有没有子节点的节点列表
  static List<TreeNode<T>> getLeafNodes<T extends BaseModel>(List<TreeNode<T>> roots) {
    final leaves = <TreeNode<T>>[];
    for (final root in roots) {
      leaves.addAll(_getLeaves(root));
    }
    return leaves;
  }

  /// 获取单个树的所有叶子节点（内部方法）
  static List<TreeNode<T>> _getLeaves<T extends BaseModel>(TreeNode<T> node) {
    if (node.isLeaf) {
      return [node];
    }
    final leaves = <TreeNode<T>>[];
    if (node.children != null) {
      for (final child in node.children!) {
        leaves.addAll(_getLeaves(child));
      }
    }
    return leaves;
  }
}
