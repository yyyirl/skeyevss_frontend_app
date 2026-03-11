enum LifecycleType {
  /// 初始化
  init,

  /// 销毁
  dispose,

  /// 更新
  parentUpdated
}

enum MessageType {
  info,
  warning,
  error,
  success,
}

enum ActionType {
  delete,
  update,
  insert;

  bool get isDelete => this == delete;

  bool get isUpdate => this == update;

  bool get isInsert => this == insert;

  get label {
    switch (this) {
      case delete:
        return '删除';

      case update:
        return '更新';

      case insert:
        return '创建';
    }
  }
}

enum Direction { left, right, top, bottom }