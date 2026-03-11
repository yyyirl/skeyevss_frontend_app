import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

/// 安全地将多种类型的 [value] 转换为整数（[int]）。
///
/// 该方法尝试从不同类型的输入中提取一个有效的整数值，若转换失败或值无效，
/// 则返回指定的 [defaultValue]（默认为 `0`）。
///
/// 支持的输入类型及转换规则：
/// - **`null`**：返回 [defaultValue]
/// - **`int`**：直接返回原值
/// - **`double`**：
///   - 若为 `NaN` 或 `Infinity`，返回 [defaultValue]
///   - 若为整数形式（如 `3.0`），转换为 `int`
///   - 若为小数（如 `3.14`），视为无效，返回 [defaultValue]
/// - **`String`**：
///   - 空白字符串（经 `trim()` 后为空）返回 [defaultValue]
///   - 尝试按整数解析（如 `"123"` → `123`）
///   - 若失败，再尝试按浮点数解析：
///     - 若浮点数是整数形式（如 `"45.0"`），转为 `int`
///     - 否则（如 `"45.6"`）视为无效，返回 [defaultValue]
/// - **`bool`**：
///   - `true` → `1`
///   - `false` → `0`
/// - **其他类型**：返回 [defaultValue]
///
/// ### 示例
/// ```dart
/// parseInt(42);            // 42
/// parseInt("  789  ");     // 789
/// parseInt("12.0");        // 12
/// parseInt("12.5");        // 0 (默认值，因非整数)
/// parseInt(true);          // 1
/// parseInt(null);          // 0
/// parseInt("abc");         // 0
/// parseInt(3.14);          // 0
/// parseInt("3.0");         // 3
/// parseInt(false, -1);     // 0（注意：bool 转 int 不受 defaultValue 影响逻辑，但 false → 0）
/// ```
///
/// {@macro 注意}
/// 此方法**不会四舍五入**小数，仅接受数学意义上的整数值（即小数部分为 0）。
///
/// @param value 要转换的值，支持多种类型
/// @param defaultValue 转换失败时返回的默认整数值，默认为 `0`
/// @returns 转换后的整数，或 [defaultValue]
int parseInt(dynamic value, {int defaultValue = 0}) {
  if (value == null) return defaultValue;

  if (value is int) return value;

  if (value is double) {
    if (value.isNaN || value.isInfinite) return defaultValue;

    // 检查是否为整数形式（例如 5.0 是整数，5.1 不是）
    if (value.truncateToDouble() == value) {
      return value.toInt();
    }

    return defaultValue;
  }

  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return defaultValue;

    try {
      // 先尝试直接解析为整数
      return int.parse(trimmed);
    } catch (e) {
      // 如果失败，尝试解析为 double 再判断是否为整数
      try {
        final d = double.parse(trimmed);
        if (d.isNaN || d.isInfinite) return defaultValue;

        if (d.truncateToDouble() == d) {
          return d.toInt();
        }
      } catch (_) {
        // double 解析也失败，忽略异常
      }
      return defaultValue;
    }
  }

  if (value is bool) {
    return value ? 1 : 0;
  }

  // 不支持的类型
  return defaultValue;
}

/// 将一个任意对象解析为布尔值
bool parseBool(Object? input, {bool defaultValue = false}) {
  if (input is bool) {
    return input;
  }

  // 处理字符串类型
  if (input is String) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return defaultValue;
    }

    final normalized = trimmed.toLowerCase();
    const truthy = {'true', '1', 'yes', 'on', 'y'};
    const falsy = {'false', '0', 'no', 'off', 'n'};

    if (truthy.contains(normalized)) return true;
    if (falsy.contains(normalized)) return false;

    return defaultValue;
  }

  // 处理数字类型
  if (input is num) {
    return input != 0;
  }

  return defaultValue;
}

/// 将 6 位十六进制颜色字符串（不含 #）和透明度转换为 Color
///
/// - [hex]：6 位十六进制颜色，例如 "FFFDCE"（不带 #）
/// - [opacity]：透明度，0.0（完全透明）～ 1.0（完全不透明）
///
/// 示例：
///   hexToColor("FFFDCE", 1.0) → Color(0xFFFFFDCE)
///   hexToColor("FF0000", 0.5) → 半透明红色
Color hexToColor(String hex, {double opacity = 1.0}) {
  if (hex == '' || hex == 'null' || (hex as Object?) == null) {
    hex = '#000000';
  }

  // 去掉开头的 #
  String cleanHex = hex.startsWith('#') ? hex.substring(1) : hex;
  if (cleanHex.length != 6) {
    throw ArgumentError('hex must be 6 characters long (e.g. "#FFFDCE" or "FFFDCE")');
  }
  if (opacity < 0.0 || opacity > 1.0) {
    opacity = 1;
  }

  final r = int.parse(cleanHex.substring(0, 2), radix: 16);
  final g = int.parse(cleanHex.substring(2, 4), radix: 16);
  final b = int.parse(cleanHex.substring(4, 6), radix: 16);
  final a = (opacity * 255).round();

  return Color.fromARGB(a, r, g, b);
}

/// Color 转rgb 十六进制颜色
String colorToHex(Color color) => '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

/// 检测字符串是否为纯数字
/// 包括整数和小数，但不包括科学计数法
bool isNumeric(String str) {
  if (str.isEmpty) return false;
  return double.tryParse(str) != null;
}

/// 检测是否是合法ipv4地址
bool isIPv4(String input) => RegExp(r'^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$').hasMatch(input);

/// 获取唯一id
String uniqueId() => const Uuid().v4();

/// 完全隐藏 状态栏和导航栏
void setImmersiveMode(bool visible) {
  if (!visible) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    // 滑动边缘可以临时显示
    // SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    return;
  }

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);
}

/// 横竖屏切换
void switchScreenDirection([bool v = false]) {
  if (v) {
    // 横屏
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    return;
  }

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
}
