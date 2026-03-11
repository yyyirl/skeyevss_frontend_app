import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/foundations/model/form_model.dart';
import '../repositories/modules/theme/theme_provider.dart';

/// 复选框组件
class CheckboxGroupWidget<T> extends StatefulWidget {
  /// 表单配置项
  final MFormItem<T> config;

  /// 整个组件的内边距
  final EdgeInsets padding;

  const CheckboxGroupWidget({
    super.key,
    required this.config,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<CheckboxGroupWidget<T>> createState() => _CheckboxGroupState<T>();
}

class _CheckboxGroupState<T> extends State<CheckboxGroupWidget<T>> {
  List<T> _selectedValues = [];

  @override
  void initState() {
    super.initState();
    _selectedValues = List<T>.from(widget.config.value ?? widget.config.defaultValue ?? []);
  }

  @override
  void didUpdateWidget(covariant CheckboxGroupWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.value != widget.config.value) {
      setState(() {
        _selectedValues = List<T>.from(widget.config.value ?? widget.config.defaultValue ?? []);
      });
    }
  }

  void _handleCheckboxChange(T value, bool checked) {
    if (widget.config.readonly ?? false) return;

    setState(() {
      if (checked) {
        _selectedValues.add(value);
      } else {
        _selectedValues.remove(value);
      }
    });

    widget.config.setValue?.call(List<T>.from(_selectedValues));
  }

  Widget _buildOption(OptionItemModel<T> option, bool isReadonly) {
    final isChecked = _selectedValues.contains(option.value);
    final themeState = Provider.of<ThemeProvider>(context);

    return GestureDetector(
      onTap: isReadonly ? null : () => _handleCheckboxChange(option.value as T, !isChecked),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isChecked ? Colors.blue[300]! : Colors.grey.shade400,
                  width: isChecked ? 2 : 1,
                ),
                color: isChecked ? Colors.blue.withValues(alpha: 0.1) : Colors.transparent,
              ),
              child: isChecked ? Icon(Icons.check, size: 12, color: Colors.blue[300]!) : null,
            ),
            Text(
              option.label,
              style: TextStyle(
                fontSize: 14,
                color: themeState.isDarkMode
                    ? (isReadonly ? Colors.white.withValues(alpha: .4) : Colors.white.withValues(alpha: .7))
                    : (isReadonly ? Colors.grey.shade600 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptions(OptionParams<T> params) {
    final items = params.options;
    final isReadonly = widget.config.readonly ?? false;
    final List<Widget> widgets = [];

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.isGroup) {
        // 分组标题
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              children: [
                Text(
                  item.label,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[400]!),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      widgets.add(_buildOption(item, isReadonly));
    }

    return Wrap(
      alignment: WrapAlignment.start,
      runAlignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: widgets,
    );
  }

  @override
  Widget build(BuildContext context) {
    final params = widget.config.optionParams;
    if (params == null || params.options.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text('暂无选项', style: TextStyle(color: Colors.grey.shade600)),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: _buildOptions(params),
    );
  }
}
