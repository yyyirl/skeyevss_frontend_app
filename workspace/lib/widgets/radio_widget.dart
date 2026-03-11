import 'package:flutter/material.dart';

import '../constants/style.dart';
import '../repositories/foundations/model/form_model.dart';

/// 单选组件
class RadioGroupWidget<T> extends StatefulWidget {
  /// 表单配置项
  final FormItem<T> config;

  /// 自定义构建每个选项的Widget
  final Widget Function(OptionItemModel<T> option, bool isSelected, bool isReadonly)? optionBuilder;

  /// 自定义构建分组标题的Widget
  final Widget Function(String title)? groupTitleBuilder;

  /// 整个组件的内边距
  final EdgeInsets padding;

  /// 是否显示边框
  final bool showBorder;

  /// 自定义空状态Widget
  final Widget? emptyWidget;

  const RadioGroupWidget({
    super.key,
    required this.config,
    this.optionBuilder,
    this.groupTitleBuilder,
    this.padding = EdgeInsets.zero,
    this.showBorder = false,
    this.emptyWidget,
  });

  @override
  State<RadioGroupWidget<T>> createState() => _RadioGroupWidgetState<T>();
}

class _RadioGroupWidgetState<T> extends State<RadioGroupWidget<T>> {
  late T? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.config.value ?? widget.config.defaultValue;
  }

  @override
  void didUpdateWidget(covariant RadioGroupWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.value != widget.config.value) {
      setState(() {
        _selectedValue = widget.config.value ?? widget.config.defaultValue;
      });
    }
  }

  /// 处理值变化
  void _handleValueChange(T? newValue) {
    if (newValue == null) return;
    if (widget.config.readonly ?? false) return;

    setState(() {
      _selectedValue = newValue;
    });

    // 触发回调
    widget.config.setValue?.call(newValue);
  }

  /// 构建分组标题
  Widget _buildGroupTitle(String title) {
    if (widget.groupTitleBuilder != null) {
      return widget.groupTitleBuilder!(title);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: optionTitleStyle,
      ),
    );
  }

  /// 构建单个选项（默认样式）
  Widget _buildDefaultOption(
    OptionItemModel<T> option,
    bool isSelected,
    bool isReadonly,
    Color? activeColor,
  ) {
    return GestureDetector(
      onTap: isReadonly ? null : () => _handleValueChange(option.value),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? activeColor ?? Theme.of(context).primaryColor : Colors.grey.shade400,
                  width: 4,
                ),
              ),
            ),
            Text(
              option.label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建RadioListTile选项（用于垂直布局）
  Widget _buildRadioListTile(
    OptionItemModel<T> option,
    bool isSelected,
    bool isReadonly,
    Color? activeColor,
  ) {
    return RadioListTile<T>(
      title: Text(
        option.label,
        style: TextStyle(
          color: Colors.grey.shade600,
        ),
      ),
      value: option.value as T,
      groupValue: _selectedValue,
      onChanged: isReadonly ? null : _handleValueChange,
      activeColor: activeColor,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  /// 构建所有选项
  List<Widget> _buildOptions(OptionParams<T> params) {
    final items = params.options;
    final isReadonly = widget.config.readonly ?? false;
    final vertical = params.direction == Axis.vertical;
    final List<Widget> widgets = [];
    bool hasPreviousGroup = false;

    for (int i = 0; i < items.length; i++) {
      final option = items[i];

      // 处理分组标题
      if (option.isGroup) {
        if (hasPreviousGroup && i > 0) {
          widgets.add(const SizedBox(height: 16));
        }
        widgets.add(_buildGroupTitle(option.label));
        hasPreviousGroup = true;
        continue;
      }

      // 处理选项
      if (option.isItem) {
        final isSelected = _selectedValue == option.value;

        Widget optionWidget;

        if (widget.optionBuilder != null) {
          // 使用自定义构建器
          optionWidget = widget.optionBuilder!(option, isSelected, isReadonly);
        } else if (vertical) {
          // 垂直布局使用 RadioListTile
          optionWidget = _buildRadioListTile(
            option,
            isSelected,
            isReadonly,
            params.activeColor,
          );
        } else {
          // 水平布局使用默认样式
          optionWidget = _buildDefaultOption(
            option,
            isSelected,
            isReadonly,
            params.activeColor,
          );
        }

        widgets.add(optionWidget);

        // 添加间距（水平布局时）
        if (!vertical && i < items.length - 1 && items[i + 1].isItem) {
          widgets.add(SizedBox(width: params.spacing.horizontal));
        }
      }
    }

    return widgets;
  }

  /// 构建布局
  Widget _buildLayout({
    required List<Widget> children,
    required bool vertical,
    required bool wrap,
    required EdgeInsets spacing,
  }) {
    if (vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }

    if (wrap) {
      return Wrap(
        spacing: spacing.horizontal,
        runSpacing: spacing.vertical,
        children: children,
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final params = widget.config.optionParams;

    // 空状态处理
    if (params == null || params.options.isEmpty) {
      return widget.emptyWidget ?? _buildEmptyState();
    }

    // 构建内容
    final options = _buildOptions(params);
    final content = _buildLayout(
      children: options,
      vertical: params.direction == Axis.vertical,
      wrap: params.wrap,
      spacing: params.spacing,
    );

    // 添加边框（如果需要）
    if (widget.showBorder) {
      return Container(
        padding: widget.padding,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: content,
      );
    }

    return Padding(
      padding: widget.padding,
      child: content,
    );
  }

  /// 默认空状态
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          '暂无选项',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ),
    );
  }
}
