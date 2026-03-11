import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../constants/style.dart';
import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/model/table_model.dart';
import '../../repositories/foundations/types/option_type.dart';
import '../../utils/extensions.dart';
import '../../utils/functions.dart';
import '../common_widget.dart';
import '../simple_select_widget.dart';
import 'input_cell_widget.dart';

class TableCellRenderWidget<T extends XModel> extends StatefulWidget {
  /// 字段记录
  final ColumnItemModel<T> columnItem;

  /// 原始数据
  final T model;

  /// 字段设置回调
  final Future<bool> Function(dynamic value) onChange;

  const TableCellRenderWidget({
    Key? key,
    required this.columnItem,
    required this.model,
    required this.onChange,
  }) : super(key: key);

  @override
  State<TableCellRenderWidget<T>> createState() => TableCellRenderWidgetState<T>();
}

class TableCellRenderWidgetState<T extends XModel> extends State<TableCellRenderWidget<T>> {
  /// 默认值
  dynamic currentValue;

  /// 更新加载状态
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    if (widget.columnItem.cellRender != null) {
      return widget.columnItem.cellRender!(widget.model);
    }

    final map = widget.model.toMap();
    currentValue = map[widget.columnItem.column];

    // 是否可更新
    final editable = widget.model.editable();

    switch (widget.columnItem.type) {
      case ColumnType.timestamp:
        if (currentValue <= 0) return Text('-');
        return Text(parseInt(currentValue).toStandardString());

      case ColumnType.state:
        final state = parseInt(currentValue);

        return Row(
          children: [
            Icon(
              state == 1 ? Icons.check_circle : Icons.cancel,
              color: state == 1 ? Colors.green : Colors.red,
              size: 18,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Row(children: [Text(state == 1 ? '已启用' : '未启用')]),
            )
          ],
        );

      case ColumnType.radio:
        if (!editable) {
          return uneditableWithOptions();
        }

        if (widget.columnItem.options == null || widget.columnItem.options!.isEmpty) {
          return const Text('未设置options', style: TextStyle(color: Colors.red));
        }

        return Row(
          children: widget.columnItem.options!.map(
            (v) {
              return Row(
                children: [
                  Radio(
                    value: v.value,
                    groupValue: currentValue,
                    onChanged: completion,
                  ),
                  Text(v.label),
                ],
              );
            },
          ).toList(),
        );

      case ColumnType.switchx:
        if (!editable) {
          return Text('-');
        }

        final switchContent = CupertinoSwitch(
          key: const ValueKey('switch'),
          value: parseInt(currentValue) == 1,
          onChanged: completion,
        );
        return Transform.scale(
          scale: 0.7,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: loading ? makeSMLoading() : switchContent,
          ),
        );

      case ColumnType.select:
        if (!editable) {
          return uneditableWithOptions();
        }

        if (widget.columnItem.options == null || widget.columnItem.options!.isEmpty) {
          return const Text('未设置options', style: TextStyle(color: Colors.red));
        }

        final options = widget.columnItem.options!.map((item) => OptionItem(item.label, item.value.toString()));
        final initialSelection = options.firstWhere(
          (item) => item.value == currentValue.toString(),
          orElse: () => options.first,
        );
        return Transform.scale(
          scale: 0.8,
          child: SSelectWidget(
            loading: loading,
            initialSelection: initialSelection.value,
            onSelected: completion,
            dropdownMenuEntries: options.map((v) {
              return DropdownMenuEntry(value: v.value.toString(), label: v.label);
            }).toList(),
            menuStyle: MenuStyle(
              backgroundColor: WidgetStateColor.resolveWith((states) => selectBackground),
            ),
          ),
        );

      case ColumnType.input:
        if (!editable) {
          return Text('$currentValue');
        }

        return InputCellWidget(
          loading: loading,
          columnItem: widget.columnItem,
          model: widget.model,
          completion: completion,
        );

      case ColumnType.def:
        return Text('$currentValue');

      case null:
        return const Text('ColumnType.def case null');
    }
  }

  Widget uneditableWithOptions() {
    final OptionItem? optionItem = widget.columnItem.options?.firstWhereOrNull(
      (item) => item.value.toString() == currentValue.toString(),
    );

    return Text(optionItem?.label ?? '-');
  }

  void completion(dynamic value) async {
    if (loading) return;

    setState(() => loading = true);
    widget.onChange(value).then((state) {
      if (mounted) setState(() => currentValue = value);
    }).whenComplete(() {
      if (mounted) setState(() => loading = false);
    });
  }
}
