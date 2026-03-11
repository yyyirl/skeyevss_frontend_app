import 'package:flutter/material.dart';

import '../constants/style.dart';

class TextareaWidget extends StatefulWidget {
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool showCounter;
  final bool autoExpand;
  final EdgeInsetsGeometry? padding;

  const TextareaWidget({
    super.key,
    this.maxLines = 5,
    this.minLines = 3,
    this.maxLength = 500,
    this.hintText,
    this.controller,
    this.onChanged,
    this.showCounter = true,
    this.autoExpand = true,
    this.padding,
  });

  @override
  State<TextareaWidget> createState() => _TextareaWidgetState();
}

class _TextareaWidgetState extends State<TextareaWidget> {
  late TextEditingController _controller;
  int _currentLength = 0;
  int _currentLineCount = 1;
  double _textAreaHeight = 120.0;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _currentLength = _controller.text.length;
    _calculateLineCount(_controller.text);
    _calculateHeight();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _calculateLineCount(String text) {
    // 空字符串算1行
    if (text.isEmpty) {
      setState(() {
        _currentLineCount = 1;
      });
      return;
    }

    // 计算行数：按换行符分割
    final lineCount = '\n'.allMatches(text).length + 1;
    setState(() {
      _currentLineCount = lineCount;
    });
  }

  void _calculateHeight() {
    if (!widget.autoExpand) return;

    // 根据行数动态计算高度
    // 每行高度约 24.0（默认字体） + 上下间距
    const baseHeight = 24.0;
    const padding = 16.0; // 上下padding
    final minHeight = widget.minLines! * baseHeight + padding;
    final maxHeight = widget.maxLines! * baseHeight + padding;

    // 实际高度基于当前行数，但不能超过最大高度
    final calculatedHeight = _currentLineCount * baseHeight + padding;

    setState(() {
      _textAreaHeight = calculatedHeight.clamp(minHeight, maxHeight);
    });
  }

  void _onTextChanged(String text) {
    setState(() {
      _currentLength = text.length;
    });

    _calculateLineCount(text);
    _calculateHeight();

    widget.onChanged?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: widget.autoExpand ? _textAreaHeight : null,
          decoration: BoxDecoration(
            border: Border.all(
              color: _currentLength > widget.maxLength! ? Colors.red : Colors.grey[300]!,
              width: 0,
            ),
            borderRadius: BorderRadius.circular(8.0),
            color: Colors.grey[50],
          ),
          child: TextField(
            controller: _controller,
            maxLines: widget.autoExpand ? null : widget.maxLines,
            minLines: widget.autoExpand ? widget.minLines : null,
            maxLength: widget.maxLength,
            onChanged: _onTextChanged,
            decoration: InputDecoration(
              hintText: widget.hintText ?? '请输入内容...',
              counterText: '',
              // 禁用默认计数器
              alignLabelWithHint: true,
              contentPadding: const EdgeInsets.all(16),
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontSize: tableTextFontSize,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        if (widget.showCounter) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Spacer(),
              // 字数显示
              Text(
                '$_currentLength/${widget.maxLength}',
                style: TextStyle(
                  fontSize: 12,
                  color: _currentLength > widget.maxLength! ? Colors.red : Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
