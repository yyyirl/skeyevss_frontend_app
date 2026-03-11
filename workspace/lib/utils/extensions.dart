import 'timer.dart';

///////////////////////////////////////////////////////////////////////////////// DateTime 扩展方法
extension DateTimeExtension on DateTime {
  /// 使用枚举格式化
  String formatWith(DateTimeFormat format) {
    return format.formatDateTime(this);
  }

  /// 常用快捷方法
  String toStandardString() => formatWith(DateTimeFormat.standard);

  String toDateString() => formatWith(DateTimeFormat.dateOnly);

  String toTimeString() => formatWith(DateTimeFormat.timeOnly);

  String toChatString() => formatWith(DateTimeFormat.chatTime);

  String toRelativeString() => formatWith(DateTimeFormat.relativeTime);

  /// 转换为时间戳（毫秒）
  int get millisecondsSinceEpoch => this.millisecondsSinceEpoch;

  /// 是否在同一天
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// 获取当天的开始时间
  DateTime get startOfDay => DateTime(year, month, day);

  /// 获取当天的结束时间
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// 添加天数
  DateTime addDays(int days) => add(Duration(days: days));

  /// 减少天数
  DateTime subtractDays(int days) => subtract(Duration(days: days));
}

///////////////////////////////////////////////////////////////////////////////// int 扩展方法
extension IntExtension on int {
  /// 时间戳转换为 DateTime
  DateTime toDateTime({bool isUtc = false}) {
    return DateTime.fromMillisecondsSinceEpoch(this, isUtc: isUtc);
  }

  /// 使用枚举格式化时间戳
  String formatTimestampWith(DateTimeFormat format) {
    return format.formatTimestamp(this);
  }

  /// 常用快捷方法
  String toStandardString() => formatTimestampWith(DateTimeFormat.standard);

  String toDateString() => formatTimestampWith(DateTimeFormat.dateOnly);

  String toTimeString() => formatTimestampWith(DateTimeFormat.timeOnly);

  String toChatString() => formatTimestampWith(DateTimeFormat.chatTime);

  String toRelativeString() => formatTimestampWith(DateTimeFormat.relativeTime);

  /// 单位转换
  String formatBytes() {
    if (this == 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var i = 0;
    double value = this.toDouble();
    while (value >= 1024 && i < suffixes.length - 1) {
      value /= 1024;
      i++;
    }
    return '${value.toStringAsFixed(1)} ${suffixes[i]}';
  }
}
///////////////////////////////////////////////////////////////////////////////// int 扩展方法
extension DoubleExtension on double {
  /// 单位转换
  String formatBytes() {
    if (this == 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var i = 0;
    double value = this.toDouble();
    while (value >= 1024 && i < suffixes.length - 1) {
      value /= 1024;
      i++;
    }
    return '${value.toStringAsFixed(1)} ${suffixes[i]}';
  }
}

///////////////////////////////////////////////////////////////////////////////// String 扩展方法
extension StringExtension on String {
  /// 去除首字符串
  String replacePrefix(String oldPrefix, String newPrefix) {
    if (startsWith(oldPrefix)) {
      return newPrefix + substring(oldPrefix.length);
    }

    return this;
  }

  /// 去除尾字符串
  String replaceSuffix(String oldPrefix, String newSuffix) {
    if (endsWith(oldPrefix)) {
      return substring(0, length - oldPrefix.length) + newSuffix;
    }
    return this;
  }
}

///////////////////////////////////////////////////////////////////////////////// List 扩展方法
extension SafeListAccess<E> on List<E> {
  /// 安全获取元素, 如果索引越界返回 null
  E? getOrNull(int index) => index >= 0 && index < length ? this[index] : null;

  /// 安全获取元素, 如果索引越界返回默认值
  E getOrElse(int index, E defaultValue) => index >= 0 && index < length ? this[index] : defaultValue;

  /// 安全获取元素, 如果索引越界执行回调
  E getOrCompute(int index, E Function() defaultValue) => index >= 0 && index < length ? this[index] : defaultValue();

  /// 安全地获取第一个匹配项，找不到时返回null
  E? firstWhereOrNull(bool Function(E) test) {
    for (var element in this) {
      if (test(element)) return element;
    }

    return null;
  }

  /// 安全地获取第一个匹配项，找不到时返回默认值
  E firstWhereOrDefault(bool Function(E) test, {required E defaultValue}) {
    for (var element in this) {
      if (test(element)) return element;
    }

    return defaultValue;
  }

  /// 安全地获取第一个匹配项，找不到时执行回调
  E? firstWhereOrElse(
    bool Function(E) test, {
    required E? Function() orElse,
  }) {
    for (var element in this) {
      if (test(element)) return element;
    }

    return orElse();
  }
}
