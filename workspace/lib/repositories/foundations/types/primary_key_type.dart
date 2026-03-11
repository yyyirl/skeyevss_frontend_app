/// 主键类型抽象类
/// 支持字符串和数字两种主键类型
/// 使用密封类模式，确保类型安全
abstract class PrimaryKeyType {
  /// 构造函数
  const PrimaryKeyType();

  /// 创建字符串类型主键
  factory PrimaryKeyType.string(String value) = PrimaryKeyString._;

  /// 创建数字类型主键
  factory PrimaryKeyType.num(num value) = PrimaryKeyNumber._;

  /// 模式匹配方法
  /// 根据主键类型执行不同的回调函数
  /// [string] 字符串类型主键的处理函数
  /// [num] 数字类型主键的处理函数
  R when<R>({
    required R Function(String value) string,
    required R Function(num value) num,
  });
}

/// 字符串类型主键
class PrimaryKeyString extends PrimaryKeyType {
  /// 主键值
  final String value;

  /// 私有构造函数
  const PrimaryKeyString._(this.value);

  @override
  R when<R>({
    required R Function(String value) string,
    required R Function(num value) num,
  }) {
    return string(value);
  }
}

/// 数字类型主键
class PrimaryKeyNumber extends PrimaryKeyType {
  /// 主键值
  final num value;

  /// 私有构造函数
  const PrimaryKeyNumber._(this.value);

  @override
  R when<R>({
    required R Function(String value) string,
    required R Function(num value) num,
  }) {
    return num(value);
  }
}
