import 'package:flutter/material.dart';

import '../constants/style.dart';

class SSelectWidget<T> extends StatefulWidget {
  final List<DropdownMenuEntry<T>> dropdownMenuEntries;
  final T? initialSelection;
  final void Function(T?)? onSelected;
  final MenuStyle? menuStyle;
  final bool loading;
  final Widget? loadingIndicator;

  const SSelectWidget({
    super.key,
    required this.dropdownMenuEntries,
    this.initialSelection,
    this.onSelected,
    this.menuStyle,
    this.loading = false,
    this.loadingIndicator,
  });

  @override
  State<SSelectWidget> createState() => _SSelectWidgetState();
}

class _SSelectWidgetState<T> extends State<SSelectWidget<T>> {
  T? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialSelection;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 主下拉框
        DropdownMenu<T>(
          menuStyle: widget.menuStyle,
          initialSelection: _selectedValue,
          onSelected: (value) {
            if (widget.loading) return;
            setState(() {
              _selectedValue = value;
            });
            widget.onSelected?.call(value);
          },
          dropdownMenuEntries: widget.dropdownMenuEntries,
        ),

        // Loading覆盖层
        if (widget.loading)
          Positioned.fill(
            child: Container(
              color: loadingBackgroundColor,
              child: Center(
                child: widget.loadingIndicator ?? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
          ),
      ],
    );
  }
}
