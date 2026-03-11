import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

import '../constants/base.dart';
import '../repositories/foundations/types/base.dart';
import 'common_widget.dart';

void hintWidget({required bool mounted, required BuildContext context, required String message}) {
  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

/// 卡片风格弹窗
///
/// - [body]: 内容区域
/// - [header]: 头部区域
/// - [footer]: 底部区域组件
/// - [heightFactor]: 浮窗高度占屏幕比例
/// - [contentBackgroundColor]: 内容区域背景色
Future<dynamic> cardModal({
  required BuildContext context,
  required Widget body,
  Widget Function(VoidCallback close)? header,
  Widget Function(VoidCallback close)? footer,
  double? heightFactor,
  Color? contentBackgroundColor,
}) {
  heightFactor ??= isDesktop ? 0.95 : 0.9;
  final screenHeight = MediaQuery.of(context).size.height;
  final contentPadding = (1.0 - heightFactor) * screenHeight;
  final headerPadding = EdgeInsets.fromLTRB(16, 16, 16, isDesktop ? 0 : 16);
  // 关闭按钮
  Widget closeButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.close, size: 20),
      onPressed: () => Navigator.of(context).pop(),
    );
  }

  EdgeInsets padding = EdgeInsets.only(top: contentPadding, left: 16, right: 16);
  if (!isDesktop) padding = EdgeInsets.only(top: contentPadding);

  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    // backgroundColor: Colors.transparent,
    backgroundColor: Colors.red,
    builder: (context) => SizedBox.expand(
      child: Padding(
        padding: padding,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.elliptical(20, 20)),
          child: Container(
            width: double.infinity,
            // color: contentBackgroundColor ?? Theme.of(context).cardColor,
            color: Colors.blue,
            height: screenHeight * heightFactor!,
            child: Column(
              children: [
                // 顶部操作栏
                Container(
                  height: isDesktop ? null : 48,
                  padding: headerPadding,
                  child: Row(
                    children: [
                      const Spacer(),
                      // 顶部拖拽指示器 / 关闭按钮
                      if (isDesktop) ...[closeButton(context)] else ...[dragBar, const Spacer()]
                    ],
                  ),
                ),
                // 头部
                if (header != null) header(() => Navigator.of(context).pop()),
                // 内容区域
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 32),
                      child: body,
                    ),
                  ),
                ),
                if (footer != null) Row(children: [const Spacer(), footer(() => Navigator.of(context).pop())]),
                if (!isDesktop) const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// 全局消息提示
///
/// 支持 info / success / warning / error 四种类型
/// 默认显示在顶部，3 秒后自动消失
///
/// Flushbar 文档地址
/// https://pub.dev/packages/another_flushbar
void xMessage(
  BuildContext context, {
  required String message,
  MessageType type = MessageType.info,
  EdgeInsets margin = const EdgeInsets.symmetric(vertical: 8),
  FlushbarPosition position = FlushbarPosition.TOP,
  Duration duration = const Duration(seconds: 3),
  double borderRadius = 8.0,
  double width = 350,
}) {
  final IconData iconData;
  final Color? backgroundColor;
  final Color? textColor;

  switch (type) {
    case MessageType.success:
      iconData = Icons.check_circle;
      backgroundColor = Colors.green[400];
      textColor = Colors.white;
      break;

    case MessageType.warning:
      iconData = Icons.warning;
      backgroundColor = Colors.orange[400];
      textColor = Colors.white;
      break;

    case MessageType.error:
      iconData = Icons.error;
      backgroundColor = Colors.red[300];
      textColor = Colors.white;
      break;

    default:
      iconData = Icons.info;
      backgroundColor = Colors.grey[400];
      textColor = Colors.white;
  }

  Flushbar(
    maxWidth: width,
    margin: margin,
    borderRadius: BorderRadius.circular(borderRadius),
    reverseAnimationCurve: Curves.linear,
    flushbarPosition: position,
    messageText: Text(
      message,
      style: TextStyle(fontSize: 14, color: textColor),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    ),
    icon: Icon(iconData, size: 18, color: textColor),
    backgroundColor: backgroundColor!,
    duration: duration,
  ).show(context);
}

void simpleModal({
  required BuildContext context,
  required String title,
  required Widget Function(BuildContext context) body,
  Widget Function(VoidCallback close)? completion,
  bool useScroll = false,
  double? height,
  double? width,
  Color? contentBackgroundColor,
}) {
  width = width ?? (MediaQuery.of(context).size.width < 600 ? 400 : 600);
  height = height ?? (MediaQuery.of(context).size.height * 0.7);
  final padding = const EdgeInsetsGeometry.symmetric(vertical: 10, horizontal: 12);

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        child: SizedBox(
          width: width,
          height: height,
          child: Column(
            children: [
              // 顶部操作栏
              Padding(
                padding: padding,
                child: Row(
                  children: [
                    const SizedBox(width: 40),
                    const Spacer(),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
              ),
              // 内容区域
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: padding,
                    child: useScroll ? SingleChildScrollView(scrollDirection: Axis.vertical, child: body(context)) : body(context),
                  ),
                ),
              ),
              Padding(
                padding: padding,
                child: Row(
                  children: [
                    const Spacer(),
                    makeOutlinedButton(
                      label: '取消',
                      bgColor: Colors.grey,
                      icon: Icons.cancel,
                      onPressed: () async {
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(width: 12),
                    if (completion != null) completion(() => Navigator.of(context).pop()),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    },
  );
}
