import 'package:flutter/material.dart';

import '../utils/functions.dart';

class CircleProgressBarWidget extends StatelessWidget {
  /// 进度 0.0 到 1.0
  final double progress;

  /// 圆角
  final double radius;
  final Color backgroundColor;
  final double strokeWidth = 8;

  final VoidCallback? cancel;

  const CircleProgressBarWidget({
    Key? key,
    required this.progress,
    required this.radius,
    this.cancel,
    this.backgroundColor = const Color(0x50000000), // 默认半透明黑色
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(radius),
          ),
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: strokeWidth,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[300]!),
                ),
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: () => cancel?.call(),
            child: Icon(
              Icons.cancel_outlined,
              color: hexToColor('#FF0000', opacity: .5),
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}
