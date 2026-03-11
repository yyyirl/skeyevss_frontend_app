import 'package:flutter/material.dart';

import '../constants/style.dart';

class SearchOverlayBoxWidget {
  /// context
  final BuildContext context;

  /// 定位值
  final GlobalKey widgetKey;

  /// 搜索字段
  final String column;

  /// 搜索回调
  final ValueChanged<String> onSearch;

  /// 搜索框宽度
  final double boxWidth;

  /// 搜索框高度
  final double boxHeight;

  /// 关闭回调
  final VoidCallback? onClose;

  /// 浮层
  OverlayEntry? _overlayEntry;

  SearchOverlayBoxWidget({
    required this.context,
    required this.widgetKey,
    required this.column,
    required this.onSearch,
    this.onClose,
    this.boxWidth = 200,
    this.boxHeight = 40,
  });

  /// 浮层是否已创建
  get createdState => _overlayEntry != null;

  /// 创建浮层
  void open([String initialKeyword = '']) {
    close();

    final iconContext = widgetKey.currentContext;
    if (iconContext == null) return;

    final iconBox = iconContext.findRenderObject() as RenderBox?;
    if (iconBox == null || !iconBox.attached) return;

    final overlay = Overlay.of(context);

    final RenderObject? ancestor = overlay.context.findRenderObject();
    final Offset iconPosition = iconBox.localToGlobal(Offset.zero, ancestor: ancestor);

    final iconSize = iconBox.size;
    final screenWidth = MediaQuery.of(context).size.width;

    final double left = iconPosition.dx + boxWidth > screenWidth ? iconPosition.dx + iconSize.width - boxWidth : iconPosition.dx;
    final double top = iconPosition.dy + iconSize.height + 4;

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => _SearchOverlayContent(
        left: left,
        top: top,
        initialKeyword: initialKeyword,
        boxWidth: boxWidth,
        boxHeight: boxHeight,
        onSubmitted: (value) {
          // 回调搜索
          onSearch(value.trim());
          close();
        },
        onClose: close,
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  /// 关闭浮层
  void close() {
    onClose?.call();
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class _SearchOverlayContent extends StatefulWidget {
  /// 左侧距离
  final double left;

  /// 顶部距离
  final double top;

  /// 初始值
  final String initialKeyword;

  /// 提交
  final ValueChanged<String> onSubmitted;

  /// 关闭回调
  final VoidCallback onClose;

  /// 搜索框宽度
  final double boxWidth;

  /// 搜索框高度
  final double boxHeight;

  const _SearchOverlayContent({
    Key? key,
    required this.left,
    required this.top,
    required this.boxWidth,
    required this.initialKeyword,
    required this.boxHeight,
    required this.onSubmitted,
    required this.onClose,
  }) : super(key: key);

  @override
  State<_SearchOverlayContent> createState() => _SearchOverlayContentState();
}

class _SearchOverlayContentState extends State<_SearchOverlayContent> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.initialKeyword);
    _focusNode = FocusNode();
    // 自动聚焦
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNode.canRequestFocus) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: widget.onClose,
            behavior: HitTestBehavior.opaque,
          ),
        ),
        Positioned(
          left: widget.left,
          top: widget.top,
          child: GestureDetector(
            onTap: () {},
            child: Material(
              elevation: 4,
              borderRadius: inputBorderRadius,
              child: SizedBox(
                width: widget.boxWidth,
                height: widget.boxHeight,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: '输入搜索关键词...',
                    hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: tableTextFontSize,
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    isDense: true,
                  ),
                  style: const TextStyle(
                    fontSize: tableTextFontSize,
                    color: Colors.black87,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: widget.onSubmitted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
