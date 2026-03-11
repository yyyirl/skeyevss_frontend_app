import 'package:flutter/material.dart';

typedef VoidFutureCallBack = Future<void> Function();

Future<bool?> _showAlert({
  required BuildContext context,
  String? title,
  required String content,
  String confirmText = '确认',
  Color confirmColor = Colors.blue,
  bool barrierDismissible = true,
  bool showIcon = true,
  IconData? icon,
  Color? iconColor,
  Widget? customContent,
  EdgeInsets? padding,
  double borderRadius = 12,
  Color barrierColor = Colors.black54,
  bool showCloseButton = false,
  VoidFutureCallBack? onConfirm,
  VoidFutureCallBack? onClose,
}) async {
  Widget? titleWidget;
  if (title != null) {
    titleWidget = Row(
      children: [
        if (showIcon && icon != null)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(icon, color: iconColor ?? Theme.of(context).primaryColor, size: 20),
          ),
        Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
        if (showCloseButton)
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              Navigator.of(context).pop(false);
              onClose?.call();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
      ],
    );
  }

  return await showDialog<bool?>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        insetPadding: padding ?? const EdgeInsets.all(24),
        titlePadding: title != null ? const EdgeInsets.only(left: 24, right: 24, top: 20, bottom: 8) : EdgeInsets.zero,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
        title: titleWidget,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (customContent != null) customContent,
              if (customContent == null) Text(content, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(true);
              onConfirm?.call();
            },
            style: TextButton.styleFrom(
              foregroundColor: confirmColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            ),
            child: Text(confirmText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ),
        ],
      );
    },
  );
}

class XAlert {
  /// 成功
  static Future<bool?> success({
    required BuildContext context,
    required String content,
    String title = '成功',
    String confirmText = '知道了',
    VoidFutureCallBack? onConfirm,
  }) {
    return _showAlert(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      confirmColor: Colors.green,
      icon: Icons.check_circle_outline,
      iconColor: Colors.green,
    );
  }

  /// 错误
  static Future<bool?> error({
    required BuildContext context,
    required String content,
    String title = '错误',
    String confirmText = '确认',
    VoidFutureCallBack? onConfirm,
  }) {
    return _showAlert(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      confirmColor: Colors.red,
      icon: Icons.error_outline,
      iconColor: Colors.red,
    );
  }

  /// 警告
  static Future<bool?> warning({
    required BuildContext context,
    required String content,
    String title = '警告',
    String confirmText = '确认',
    VoidFutureCallBack? onConfirm,
  }) {
    return _showAlert(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      confirmColor: Colors.orange,
      icon: Icons.warning_amber_outlined,
      iconColor: Colors.orange,
    );
  }

  /// 信息
  static Future<bool?> info({
    required BuildContext context,
    required String content,
    String title = '提示',
    String confirmText = '知道了',
    VoidFutureCallBack? onConfirm,
  }) {
    return _showAlert(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      icon: Icons.info_outline,
    );
  }
}
