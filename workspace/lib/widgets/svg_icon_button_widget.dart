import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgIconButtonWidget extends StatefulWidget {
  final String svgPath;
  final VoidCallback? onPressed;
  final VoidCallback? onPressedDown;
  final VoidCallback? onPressedUp;
  final double iconSize;
  final Color? iconColor;
  final Color? pressedColor;
  final Color? backgroundColor;
  final double padding;
  final String? tooltip;
  final double? rotate;

  const SvgIconButtonWidget({
    super.key,
    required this.svgPath,
    this.onPressed,
    this.onPressedDown,
    this.onPressedUp,
    this.iconSize = 24,
    this.iconColor,
    this.pressedColor,
    this.backgroundColor,
    this.padding = 8,
    this.tooltip,
    this.rotate,
  });

  @override
  State<SvgIconButtonWidget> createState() => _SvgIconButtonWidgetState();
}

class _SvgIconButtonWidgetState extends State<SvgIconButtonWidget> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    Widget button = InkWell(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        widget.onPressedDown?.call();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressedUp?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: EdgeInsets.all(widget.padding),
        decoration: BoxDecoration(
          color: _isPressed && widget.pressedColor != null ? widget.pressedColor!.withAlpha((255 * 0.1).round()) : widget.backgroundColor ?? Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: SvgPicture.asset(
          widget.svgPath,
          width: widget.iconSize,
          height: widget.iconSize,
          colorFilter: widget.iconColor != null
              ? ColorFilter.mode(_isPressed && widget.pressedColor != null ? widget.pressedColor! : widget.iconColor!, BlendMode.srcIn)
              : null,
        ),
      ),
    );

    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip!, child: button);
    }

    if (widget.rotate != null) {
      button = Transform.rotate(
        angle: widget.rotate! * 3.1415926535 / 180,
        child: button,
      );
    }

    return button;
  }
}