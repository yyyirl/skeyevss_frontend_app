import 'package:flutter/material.dart';

typedef VoidFutureCallBack = Future<void> Function();

Future<bool?> _showConfirm({
  required BuildContext context,
  String? title,
  required String content,
  String confirmText = '确认',
  String cancelText = '取消',
  Color confirmColor = Colors.blue,
  Color cancelColor = Colors.grey,
  bool barrierDismissible = true,
  bool destructive = false,
  bool showIcon = true,
  IconData? icon,
  Color? iconColor,
  Widget? customContent,
  EdgeInsets? padding,
  double borderRadius = 12,
  Color barrierColor = Colors.black54,
  bool reverseButtons = false,
  bool showCloseButton = false,
  VoidFutureCallBack? onConfirm,
  VoidFutureCallBack? onCancel,
  VoidFutureCallBack? onClose,
}) async {
  return await showDialog<bool?>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    builder: (BuildContext context) {
      final resolvedConfirmColor = destructive ? Colors.red : confirmColor;
      final resolvedIcon = destructive ? Icons.warning_amber_outlined : icon;
      final resolvedIconColor = destructive ? Colors.red : iconColor;

      Widget? titleWidget;
      if (title != null) {
        titleWidget = Row(
          children: [
            if (showIcon && resolvedIcon != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(resolvedIcon, color: resolvedIconColor ?? Theme
                    .of(context)
                    .primaryColor, size: 20),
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

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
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
              if (customContent != null) Text(content, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5)),
            ],
          ),
        ),
        actions: _buildConfirmActions(
          context: context,
          confirmText: confirmText,
          cancelText: cancelText,
          confirmColor: resolvedConfirmColor,
          cancelColor: cancelColor,
          reverseButtons: reverseButtons,
          onConfirm: () async {
            Navigator.of(context).pop(true);
            onConfirm?.call();
          },
          onCancel: () async {
            Navigator.of(context).pop(false);
            onCancel?.call();
          },
        ),
      );
    },
  );
}

/// 确认对话框的按钮
List<Widget> _buildConfirmActions({
  required BuildContext context,
  required String confirmText,
  required String cancelText,
  required Color confirmColor,
  required Color cancelColor,
  required bool reverseButtons,
  required VoidFutureCallBack onConfirm,
  required VoidFutureCallBack onCancel,
}) {
  final confirmButton = TextButton(
    onPressed: onConfirm,
    style: TextButton.styleFrom(
      foregroundColor: confirmColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
    ),
    child: Text(confirmText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
  );

  final cancelButton = TextButton(
    onPressed: onCancel,
    style: TextButton.styleFrom(
      foregroundColor: cancelColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
    ),
    child: Text(cancelText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
  );

  return reverseButtons ? [confirmButton, cancelButton] : [cancelButton, confirmButton];
}

class XConfirm {
  /// 确认对话框
  static Future<bool> show({
    required BuildContext context,
    required String content,
    String? title,
    String confirmText = '确认',
    String cancelText = '取消',
    bool destructive = false,
    VoidFutureCallBack? onConfirm,
    VoidFutureCallBack? onCancel,
  }) async {
    final result = await _showConfirm(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      cancelText: cancelText,
      destructive: destructive,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );

    return result ?? false;
  }

  /// 删除确认
  static Future<bool> delete({
    required BuildContext context,
    required String content,
    String title = '确认删除',
    String confirmText = '删除',
    String cancelText = '取消',
    VoidFutureCallBack? onConfirm,
    VoidFutureCallBack? onCancel,
  }) {
    return show(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      cancelText: cancelText,
      destructive: true,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }

  /// 退出确认
  static Future<bool> exit({
    required BuildContext context,
    required String content,
    String title = '确认退出',
    String confirmText = '退出',
    String cancelText = '取消',
    VoidFutureCallBack? onConfirm,
    VoidFutureCallBack? onCancel,
  }) {
    return show(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      cancelText: cancelText,
      destructive: true,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }

  /// 自定义确认对话框
  static Future<bool> custom({
    required BuildContext context,
    required String content,
    String? title,
    String confirmText = '确认',
    String cancelText = '取消',
    Color confirmColor = Colors.blue,
    Color cancelColor = Colors.grey,
    IconData? icon,
    bool reverseButtons = false,
    VoidFutureCallBack? onConfirm,
    VoidFutureCallBack? onCancel,
  }) async {
    final result = await _showConfirm(
      context: context,
      title: title,
      content: content,
      confirmText: confirmText,
      cancelText: cancelText,
      confirmColor: confirmColor,
      cancelColor: cancelColor,
      icon: icon,
      reverseButtons: reverseButtons,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );

    return result ?? false;
  }
}
