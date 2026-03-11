import 'package:flutter/material.dart';

import '../../constants/base.dart';
import '../../constants/style.dart';
import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/model/table_model.dart';

class InputCellWidget<T extends XModel> extends StatefulWidget {
  final ColumnItemModel<T> columnItem;
  final T model;
  final bool loading;
  final Function(String value) completion;

  const InputCellWidget({
    Key? key,
    required this.columnItem,
    required this.model,
    required this.completion,
    required this.loading,
  }) : super(key: key);

  @override
  InputCellWidgetState<T> createState() => InputCellWidgetState<T>();
}

class InputCellWidgetState<T extends XModel> extends State<InputCellWidget> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();

    final initialValue = _getInitialValue();
    _controller = TextEditingController(text: initialValue);

    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant InputCellWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_isEditing) {
      return;
    }

    if (oldWidget.model != widget.model || oldWidget.columnItem != widget.columnItem) {
      final newValue = _getInitialValue();
      if (_controller.text != newValue) {
        _controller.text = newValue;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _getInitialValue() {
    try {
      final map = widget.model.toMap();
      final value = map[widget.columnItem.column];
      return value?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) {
      if (_isEditing) widget.completion(_controller.text);
      _isEditing = false;
    } else {
      _isEditing = true;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          enabled: !widget.loading,
          decoration: InputDecoration(
            hintText: widget.columnItem.placeholder ?? '',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: tableTextFontSize,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue, width: 2),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            isDense: true,
          ),
          style: TextStyle(
            fontSize: tableTextFontSize,
            color: widget.loading ? Colors.grey[500] : Colors.black87,
          ),
        ),

        // loading遮罩
        if (widget.loading) inputLoadingWidget,
      ],
    );
  }
}
