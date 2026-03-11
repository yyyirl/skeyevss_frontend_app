import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimePicker {
  /// 显示日期时间选择器
  static Future<DateTime?> date({
    required BuildContext context,
    dynamic defaultValue,
    bool useTime = false,
    String dateHelpText = '选择日期',
    String timeHelpText = '选择时间',
  }) async {
    final DateTime defaultDateTime = _parseDefaultValue(defaultValue);

    // 选择日期
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: defaultDateTime,
      firstDate: DateTime(1989),
      lastDate: DateTime(2100),
      helpText: dateHelpText,
      cancelText: '取消',
      confirmText: '确定',
    );

    if (selectedDate == null) return null;

    // 如果不选择时间，返回日期（时间为0）
    if (!useTime) {
      return DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      );
    }

    // 选择时间
    final selectedTime = await time(
      context: context,
      defaultValue: defaultDateTime,
      timeHelpText: timeHelpText,
    );

    if (selectedTime == null) return null;

    // 合并日期和时间
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
      selectedTime.second,
    );
  }

  /// 显示时间选择器
  static Future<DateTime?> time({
    required BuildContext context,
    dynamic defaultValue,
    String timeHelpText = '选择时间',
    bool includeSeconds = false,
  }) async {
    final DateTime defaultDateTime = _parseDefaultValue(defaultValue);

    // 选择时间
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(defaultDateTime),
      helpText: timeHelpText,
      cancelText: '取消',
      confirmText: '确定',
    );

    if (selectedTime == null) return null;

    return DateTime(
      defaultDateTime.year,
      defaultDateTime.month,
      defaultDateTime.day,
      selectedTime.hour,
      selectedTime.minute,
      includeSeconds ? defaultDateTime.second : 0,
    );
  }

  /// 解析默认值
  static DateTime _parseDefaultValue(dynamic value) {
    if (value == null) return DateTime.now();

    if (value is DateTime) return value;

    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }

    if (value is int) {
      // 判断毫秒还是秒
      return value > 1000000000000
          ? DateTime.fromMillisecondsSinceEpoch(value) // 毫秒
          : DateTime.fromMillisecondsSinceEpoch(value * 1000); // 秒
    }

    if (value is double) {
      return _parseDefaultValue(value.toInt());
    }

    return DateTime.now();
  }

  /// 转换为时间戳
  static int toTimestamp(DateTime? dateTime, {bool useMilliseconds = true}) {
    if (dateTime == null) return 0;
    return useMilliseconds ? dateTime.millisecondsSinceEpoch : dateTime.millisecondsSinceEpoch ~/ 1000;
  }

  /// 从时间戳转换为 DateTime
  static DateTime fromTimestamp(dynamic timestamp) {
    return _parseDefaultValue(timestamp);
  }

  /// 格式化时间为字符串
  static String format(DateTime? dateTime, {String pattern = 'yyyy-MM-dd HH:mm:ss'}) {
    if (dateTime == null) return '';

    // 简单的格式化（可以使用 intl 包更强大）
    final year = dateTime.year;
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');

    return pattern
        .replaceAll('yyyy', year.toString())
        .replaceAll('MM', month)
        .replaceAll('dd', day)
        .replaceAll('HH', hour)
        .replaceAll('mm', minute)
        .replaceAll('ss', second);
  }

  /// 获取日期的开始时间（00:00:00）
  static DateTime startOfDay(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  /// 获取日期的结束时间（23:59:59）
  static DateTime endOfDay(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day, 23, 59, 59);
  }

  /// 判断是否是同一天
  static bool isSameDay(DateTime? date1, DateTime? date2) {
    if (date1 == null || date2 == null) return false;
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }
}

enum DateTimeFormat {
  // 标准格式
  standard('yyyy-MM-dd HH:mm:ss'),
  compact('yyyyMMddHHmmss'),

  // 日期格式
  dateOnly('yyyy-MM-dd'),
  dateCompact('yyyyMMdd'),
  dateWithSlash('yyyy/MM/dd'),
  dateChinese('yyyy年MM月dd日'),

  // 时间格式
  timeOnly('HH:mm:ss'),
  timeCompact('HHmmss'),
  time12Hour('hh:mm:ss a'),

  // ISO 格式
  iso8601('yyyy-MM-ddTHH:mm:ss'),
  iso8601WithMilliseconds('yyyy-MM-ddTHH:mm:ss.SSS'),

  // 可读格式
  readable('MMM dd, yyyy HH:mm'),
  readableChinese('MM月dd日 HH:mm'),
  fullReadable('EEEE, MMMM dd, yyyy HH:mm:ss'),

  // 文件名格式
  fileName('yyyy_MM_dd_HH_mm_ss'),

  // 特定场景
  apiRequest('yyyy-MM-ddTHH:mm:ssZ'),
  logFormat('yyyy/MM/dd HH:mm:ss.SSS'),
  chatTime('MM-dd HH:mm'),
  shortChatTime('HH:mm'),

  // 时间差格式
  relativeTime(''),

  // 只有年/月
  yearMonth('yyyy-MM'),
  yearOnly('yyyy');

  final String pattern;

  const DateTimeFormat(this.pattern);

  /// 格式化当前时间
  String formatNow() {
    if (this == relativeTime) {
      return _formatRelativeTime(DateTime.now());
    }
    return DateFormat(pattern).format(DateTime.now());
  }

  /// 格式化指定时间戳
  String formatTimestamp(int timestamp) {
    DateTime date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    if (timestamp.toString().length < 13) {
      date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    }

    if (this == relativeTime) {
      return _formatRelativeTime(date);
    }
    return DateFormat(pattern).format(date);
  }

  /// 格式化 DateTime 对象
  String formatDateTime(DateTime dateTime) {
    if (this == relativeTime) {
      return _formatRelativeTime(dateTime);
    }
    return DateFormat(pattern).format(dateTime);
  }

  /// 相对时间格式化
  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}天前';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()}个月前';
    } else {
      return '${(difference.inDays / 365).floor()}年前';
    }
  }

  /// 从字符串解析为 DateTime
  DateTime? parse(String dateString) {
    if (this == relativeTime) {
      return null; // 相对时间无法解析
    }
    try {
      return DateFormat(pattern).parse(dateString);
    } catch (e) {
      return null;
    }
  }
}

/// 日期时间格式化工具类
class DateTimeFormatter {
  /// 使用枚举格式化
  static String format({
    required DateTime dateTime,
    DateTimeFormat format = DateTimeFormat.standard,
  }) {
    return format.formatDateTime(dateTime);
  }

  /// 使用枚举格式化时间戳
  static String formatTimestamp({
    required int timestamp,
    DateTimeFormat format = DateTimeFormat.standard,
  }) {
    return format.formatTimestamp(timestamp);
  }

  /// 格式化当前时间
  static String formatNow({
    DateTimeFormat format = DateTimeFormat.standard,
  }) {
    return format.formatNow();
  }

  /// 聊天时间格式化
  static String formatChatTime({
    required DateTime dateTime,
    bool showYear = true,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final chatDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (chatDate == today) {
      // 今天：显示时间
      return DateFormat('HH:mm').format(dateTime);
    } else if (chatDate == yesterday) {
      // 昨天：显示"昨天 + 时间"
      return '昨天 ${DateFormat('HH:mm').format(dateTime)}';
    } else if (chatDate.year == now.year) {
      // 今年：显示月日 + 时间
      return DateFormat('MM-dd HH:mm').format(dateTime);
    } else {
      // 往年：根据参数决定是否显示年份
      return showYear ? DateFormat('yyyy-MM-dd HH:mm').format(dateTime) : DateFormat('MM-dd HH:mm').format(dateTime);
    }
  }

  /// 倒计时格式化
  static String formatCountdown(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}天${duration.inHours % 24}小时';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}小时${duration.inMinutes % 60}分钟';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}分钟${duration.inSeconds % 60}秒';
    } else {
      return '${duration.inSeconds}秒';
    }
  }

  /// 时间段格式化
  static String formatDuration({
    required Duration duration,
    bool showMilliseconds = false,
  }) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    if (showMilliseconds) {
      final milliseconds = (duration.inMilliseconds % 1000).toString().padLeft(3, '0');
      return '$hours:$minutes:$seconds.$milliseconds';
    }

    return '$hours:$minutes:$seconds';
  }

  /// 获取星期几的中文表示
  static String getChineseWeekday(DateTime dateTime) {
    const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return weekdays[dateTime.weekday - 1];
  }

  /// 获取月份的中文表示
  static String getChineseMonth(DateTime dateTime) {
    const months = ['一月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '十一月', '十二月'];
    return months[dateTime.month - 1];
  }
}

// final now = DateTime.now();
// final timestamp = DateTime.now().millisecondsSinceEpoch;
// final yesterday = now.subtract(const Duration(days: 1));
// final lastYear = DateTime(2023, 5, 15, 14, 30, 45);
//
// print('=== 使用枚举直接格式化 ===');
// print(DateTimeFormat.standard.formatNow());
// print(DateTimeFormat.dateChinese.formatDateTime(yesterday));
// print(DateTimeFormat.relativeTime.formatDateTime(lastYear));
//
// print('\n=== 使用工具类 ===');
// print(DateTimeFormatter.formatNow(format: DateTimeFormat.fileName));
// print(DateTimeFormatter.formatChatTime(dateTime: yesterday));
// print(DateTimeFormatter.formatCountdown(const Duration(hours: 2, minutes: 30)));
//
// print('\n=== 使用扩展方法 ===');
// print(now.formatWith(DateTimeFormat.iso8601));
// print(now.toStandardString());
// print(now.toRelativeString());
//
// print(timestamp.formatTimestampWith(DateTimeFormat.compact));
// print(timestamp.toChatString());
// print(timestamp.toRelativeString());
//
// print('\n=== 智能聊天时间 ===');
// print('今天: ${DateTimeFormatter.formatChatTime(dateTime: now)}');
// print('昨天: ${DateTimeFormatter.formatChatTime(dateTime: yesterday)}');
// print('去年: ${DateTimeFormatter.formatChatTime(dateTime: lastYear)}');
// print('去年不显示年份: ${DateTimeFormatter.formatChatTime(dateTime: lastYear, showYear: false)}');
//
// print('\n=== 解析日期 ===');
// final dateStr = '2024-01-15 14:30:00';
// final parsedDate = DateTimeFormat.standard.parse(dateStr);
// print('解析结果: $parsedDate');
//
// print('\n=== 获取中文信息 ===');
// print('今天是: ${DateTimeFormatter.getChineseWeekday(now)}');
// print('当前月份是: ${DateTimeFormatter.getChineseMonth(now)}');
