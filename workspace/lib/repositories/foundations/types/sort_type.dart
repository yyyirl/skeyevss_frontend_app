/// 排序类型枚举
///
/// 用于指定数据的排序方式：
/// - [def]：默认不排序
/// - [asc]：升序
/// - [desc]：降序
enum SortType {
  /// 默认排序
  def,

  /// 升序排序
  asc,

  /// 降序排序
  desc;

  /// 是否为升序
  bool get isAsc => this == asc;

  /// 是否为降序
  bool get isDesc => this == desc;

  /// 是否为默认（无排序）
  bool get isDef => this == def;

  /// 切换排序方向
  ///
  /// - def -> asc
  /// - asc -> desc
  /// - desc -> def
  SortType toggle() {
    switch (this) {
      case def:
        return asc;

      case asc:
        return desc;

      case desc:
        return def;
    }
  }

  /// 转字符串
  String? toReqString() {
    switch (this) {
      case def:
        return null;

      case asc:
        return 'asc';

      case desc:
        return 'desc';
    }
  }

  /// 从字符串解析为 SortType（忽略大小写）'asc', 'ascending', 'desc', 'descending', null/empty → def
  static SortType fromString(String? value) {
    if (value == null || value.isEmpty) {
      return SortType.def;
    }
    final lower = value.toLowerCase();
    switch (lower) {
      case 'asc':
      case 'ascending':
        return SortType.asc;
      case 'desc':
      case 'descending':
        return SortType.desc;
      default:
        return SortType.def;
    }
  }
}
