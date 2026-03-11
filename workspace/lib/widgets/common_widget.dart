import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../constants/style.dart';
import '../repositories/foundations/types/base.dart';
import '../repositories/modules/app/app_provider.dart';
import '../repositories/modules/department/department_provider.dart';
import '../repositories/modules/user/user_provider.dart';
import 'hint_widget.dart';

/// button 创建
///
/// 参数说明:
/// - [label]:按钮上显示的文本
/// - [bgColor]:按钮背景颜色
/// - [icon]:可选的左侧图标
/// - [iconRotate]:图标旋转角度
/// - [iconColor]:图标颜色,默认为白色
/// - [foregroundColor]:文本和边框颜色,默认为白色
/// - [loading]:是否处于加载状态 若为 true,按钮将禁用并显示加载动画
/// - [onPressed]:点击回调函数 当 [loading] 为 true 时不会触发
/// - [padding]:按钮内边距,默认为水平 12,垂直 12
Widget makeOutlinedButton({
  required String label,
  required Color bgColor,
  IconData? icon,
  double? iconRotate,
  Direction? iconDirection = Direction.left,
  Color? iconColor = Colors.white,
  Color? foregroundColor = Colors.white,
  bool loading = false,
  Future<void> Function()? onPressed,
  EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
}) {
  Widget? iconWidget;
  if (icon != null) {
    iconWidget = Icon(icon, size: 16, color: iconColor);
    if (iconRotate != null) {
      iconWidget = Transform.rotate(
        angle: iconRotate * 3.1415926535 / 180,
        child: iconWidget,
      );
    }
  }

  final simpleContent = Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (iconWidget != null && iconDirection == Direction.left) iconWidget,
      if (icon != null && iconDirection == Direction.left) const SizedBox(width: 4),
      Text(label),
      if (icon != null && iconDirection == Direction.right) const SizedBox(width: 4),
      if (iconWidget != null && iconDirection == Direction.right) iconWidget,
    ],
  );
  final loadingContent = SizedBox(
    height: 16,
    width: 16,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      valueColor: AlwaysStoppedAnimation<Color>(
        iconColor ?? foregroundColor ?? Colors.white,
      ),
    ),
  );

  return OutlinedButton(
    style: OutlinedButton.styleFrom(
      minimumSize: buttonMinimumSizePrimary,
      padding: padding,
      backgroundColor: bgColor,
      foregroundColor: foregroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: buttonBorderRadius,
      ),
      side: const BorderSide(color: Colors.transparent),
      enableFeedback: !loading,
    ),
    onPressed: loading ? null : () => onPressed?.call(),
    child: loading ? loadingContent : simpleContent,
  );
}

/// 可点击图标
Widget makeTapIcon({
  required Future<void> Function()? onTap,
  required IconData icon,
  double size = 20,
  double iconSize = 12,
  Color iconColor = Colors.white,
  Color backgroundColor = Colors.blue,
  bool loading = false,
  double loadingSize = 12,
  Color loadingColor = Colors.white,
  Duration animationDuration = const Duration(milliseconds: 200),
  bool showTapEffect = true,
  double? iconRotate,
}) {
  final Widget iconLoadingWidget = SizedBox(
    width: loadingSize,
    height: loadingSize,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      valueColor: AlwaysStoppedAnimation<Color>(loadingColor),
    ),
  );

  Widget iconWidget = Icon(icon, size: iconSize, color: iconColor);
  if (iconRotate != null) {
    iconWidget = Transform.rotate(
      angle: iconRotate * 3.1415926535 / 180,
      child: iconWidget,
    );
  }

  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: loading ? backgroundColor.withValues(alpha: 0.7) : backgroundColor,
          shape: BoxShape.circle,
        ),
        child: AnimatedSwitcher(
          duration: animationDuration,
          child: loading ? iconLoadingWidget : iconWidget,
        ),
      ),
    ),
  );
}

/// 内页公共状态
Widget buildWithProvider(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => UserProvider()),
      ChangeNotifierProvider(create: (_) => RefreshChangedProvider()),
      ChangeNotifierProvider(create: (_) => DepartmentProvider()),
      ChangeNotifierProvider(create: (_) => AppBarProvider()),
    ],
    child: child,
  );
}

/// 表格cell文本
Widget tableText1(String content) {
  return Tooltip(
    message: content,
    child: AutoSizeText(
      content,
      style: tableTextStyle,
      minFontSize: tableTextFontSize,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

Widget makeSMLoading() {
  return Container(
    decoration: const ShapeDecoration(
      shape: CircleBorder(),
      color: loadingBackgroundColor,
    ),
    child: const Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            CupertinoColors.systemGrey,
          ),
        ),
      ),
    ),
  );
}

Widget makeLoading(Color loadingIconColor, [double strokeWidth = 4]) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          valueColor: AlwaysStoppedAnimation(loadingIconColor),
        ),
      ),
    ),
  );
}

Widget makeCompletionFooter({String content = '已全部加载完成'}) {
  return Padding(
    padding: const EdgeInsets.all(8),
    child: Row(
      children: [
        const Spacer(),
        const Icon(Icons.check_circle_rounded, color: Colors.lightGreen),
        const SizedBox(width: 10),
        Text(content),
        const Spacer(),
      ],
    ),
  );
}

Widget makeEmpty({String content = '没有更多数据了'}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          const Spacer(),
          const Icon(Icons.inbox_outlined, color: Colors.grey, size: 32),
          const SizedBox(width: 10),
          Text(content, style: const TextStyle(color: Colors.grey, fontSize: 16)),
          const Spacer(),
        ],
      ),
    ),
  );
}

Widget makeRoundBox({
  required double size,
  Widget? child,
  Color? boxBackgroundColor,
  Color? shadowColor,
}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: boxBackgroundColor ?? Colors.grey.shade50,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: shadowColor ?? Colors.black12,
          blurRadius: 5,
          spreadRadius: 2,
          offset: const Offset(0, 0),
        ),
      ],
    ),
    child: child,
  );
}

Widget makeCopy(BuildContext context, String content, Widget child) {
  return GestureDetector(
    onTap: () {
      Clipboard.setData(ClipboardData(text: content));
      xMessage(context, message: '复制成功', type: MessageType.success);
    },
    child: child,
  );
}
