/// 全选状态枚举
enum SelectAllState {
  /// 无任何记录被选中
  none,

  /// 部分记录被选中
  partial,

  /// 所有记录都被选中
  all;

  bool get isAll => this == all;

  bool get isNone => this == none;

  bool get isPartial => this == partial;

  SelectAllState toggle() {
    switch (this) {
      case none:
        return all;

      case all:
      case partial:
        return none;
    }
  }

  /// 根据选中数量和总数推断状态
  static SelectAllState fromCounts(int selectedCount, int totalCount) {
    if (totalCount == 0) return none;
    if (selectedCount == 0) return none;
    if (selectedCount == totalCount) return all;
    return partial;
  }
}
