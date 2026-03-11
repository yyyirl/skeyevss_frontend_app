import 'package:flutter/material.dart';

import '../../constants/style.dart';
import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/model/table_model.dart';
import '../../widgets/table/row_cell_widget.dart';
import '../common_widget.dart';
import 'table_cell_render_widget.dart';

class TableBodyLeftCellWidget<T extends XModel, PT> extends BaseTableWidget<T, PT> {
  /// 列表
  final List<T> records;

  /// 行索引
  final int index;

  /// 选中行记录
  final List<T> checkedRecords;

  /// 更新
  final Future<bool> Function({
    required T model,
    required int index,
    required String column,
    required Object value,
  }) update;

  /// 编辑弹窗
  final Future<void> Function() updatePopup;

  /// 删除回调
  final Future<bool> Function() deleteCall;

  /// 显示选择按钮
  final bool showCheckbox;

  /// 显示编辑按钮
  final bool showEdit;

  /// 显示删除按钮
  final bool showDelete;

  /// fixed cell宽度 (修改按钮/删除按钮)
  final double fixedExtraWidth;

  /// 固定栏位宽度
  final double fixedCellWidth;

  /// 更新父级状态
  final SetParentState<T> setParentState;

  const TableBodyLeftCellWidget({
    Key? key,
    required List<ColumnItemModel<T>> columns,
    required TableDataService<T, PT> dataService,
    required T initialModel,
    required this.records,
    required this.index,
    required this.checkedRecords,
    required this.update,
    required this.updatePopup,
    required this.deleteCall,
    required this.showCheckbox,
    required this.showEdit,
    required this.showDelete,
    required this.fixedExtraWidth,
    required this.fixedCellWidth,
    required rowHeight,
    required this.setParentState,
    bool useForm = true,
    bool useUpdate = true,
  }) : super(key: key, columns: columns, rowHeight: rowHeight, initialModel: initialModel, dataService: dataService);

  @override
  State<TableBodyLeftCellWidget<T, PT>> createState() => TableBodyLeftCellWidgetState<T, PT>();
}

class TableBodyLeftCellWidgetState<T extends XModel, PT> extends State<TableBodyLeftCellWidget<T, PT>> {
  /// 删除加载状态
  bool deleteLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leftColumns = widget.columns.where((item) => item.fixed);
    final model = widget.records[widget.index];
    final pk = model.getPKValue().when<PT>(string: (value) => value as PT, num: (value) => value as PT);

    return SizedBox(
      height: widget.rowHeight,
      child: Row(
        children: leftColumns.toList().asMap().entries.map((entry) {
          final key = entry.key;
          // 字段信息
          final columnItem = entry.value;
          // 是否选中
          final isSelected = widget.checkedRecords.any((u) {
            final pk0 = u.getPKValue().when<PT>(string: (value) => value as PT, num: (value) => value as PT);
            return pk0 == pk;
          });

          // 首列设置 checkbox/更新/删除
          if (key == 0) {
            // 字段内容
            final Widget label = Container(
              width: columnItem.width - widget.fixedCellWidth,
              alignment: Alignment.centerLeft,
              child: OverflowBox(
                maxWidth: columnItem.width - widget.fixedCellWidth,
                alignment: Alignment.centerLeft,
                child: columnItem.cellRender != null ? columnItem.cellRender!(model) : Text(model.rowFixedLabel(), style: tableTextStyle),
              ),
            );
            // 选择按钮
            final checkbox = Checkbox(
              value: isSelected,
              onChanged: (bool? value) {
                setState(() {
                  if (value == true && model.deletable()) {
                    widget.checkedRecords.add(model);
                  } else {
                    widget.checkedRecords.removeWhere((u) {
                      final pk0 = u.getPKValue().when<PT>(string: (value) => value as PT, num: (value) => value as PT);
                      return pk0 == pk;
                    });
                  }
                  widget.setParentState(checkedRecords: widget.checkedRecords);
                });
              },
            );
            List<Widget> children = [
              ////////// 选择按钮
              if (!widget.showCheckbox) const SizedBox(width: 12),
              if (widget.showCheckbox) checkbox,
              ////////// 编辑按钮
              if (widget.showEdit && model.editable()) ...[
                makeTapIcon(onTap: widget.updatePopup, icon: Icons.edit),
                const SizedBox(width: 8),
              ],
              ////////// 删除按钮
              if (widget.showDelete && model.deletable()) ...[
                makeTapIcon(
                  loading: deleteLoading,
                  onTap: () async {
                    setState(() => deleteLoading = true);
                    widget.deleteCall().then((state) {}).whenComplete(() {
                      if (!mounted) return;
                      setState(() => deleteLoading = false);
                    });
                  },
                  icon: Icons.delete_forever,
                  backgroundColor: Colors.red,
                ),
                const SizedBox(width: 8),
              ],
              label
            ];

            final content = Container(
              width: columnItem.width + widget.fixedExtraWidth,
              height: widget.rowHeight,
              alignment: Alignment.centerLeft,
              child: Row(children: children),
            );
            if (columnItem.backgroundColor != null) {
              return ColoredBox(color: columnItem.backgroundColor!, child: content);
            }

            return content;
          }

          return RowCellWidget(
            width: columnItem.width,
            height: widget.rowHeight,
            onTap: () => columnItem.onTap?.call(model, columnItem),
            content: TableCellRenderWidget(
              columnItem: columnItem,
              model: model,
              onChange: (value) async {
                return widget.update(model: model, index: widget.index, column: columnItem.column, value: value);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
