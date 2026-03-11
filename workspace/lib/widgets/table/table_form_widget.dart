import 'package:flutter/material.dart';

import '../../constants/base.dart';
import '../../constants/style.dart';
import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/model/form_model.dart';
import '../../repositories/foundations/model/table_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../form/form_item_widget.dart';
import '../form/form_widget.dart';
import '../hint_widget.dart';

class TableFormWidget<T extends XModel, PT> extends BaseTableWidget<T, PT> {
  /// 操作类型
  final ActionType actionType;

  /// 表单状态
  final TableFormState<T, PT> tableFormState;

  const TableFormWidget({
    super.key,
    required super.columns,
    required super.dataService,
    required super.initialModel,
    required this.actionType,
    required this.tableFormState,
  });

  @override
  State<TableFormWidget<T, PT>> createState() => TableFormWidgetState<T, PT>();
}

class TableFormWidgetState<T extends XModel, PT> extends State<TableFormWidget<T, PT>> {
  /// 表单数据
  Map<String, dynamic> data = {};

  /// 表单项
  late final items = widget.columns.where((item) => item.formItem != null || item.mFormItem != null);

  @override
  void initState() {
    super.initState();

    // widget.tableFormState.addListener(formState);
    final maps = widget.actionType.isInsert ? widget.initialModel.empty().toMap() : widget.initialModel.toMap();
    // 设置默认值
    for (final item in items) {
      data[item.column] = widget.actionType.isInsert ? (item.formItem?.defaultValue ?? maps[item.column]) : maps[item.column];
    }
  }

  @override
  void dispose() {
    // widget.tableFormState.removeListener(formState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> columns = items.map(_itemRender).where((item) => item != null).map((item) => item!).toList();
    if (columns.isEmpty) {
      return const Text('未设置表单字段');
    }

    return FormWidget<T>.table(
      modalInnerState: true,
      actionType: widget.actionType,
      columnWidgets: [...columns, const SizedBox(height: 20)],
    );
  }

  Widget? _itemRender(ColumnItemModel<T> record) {
    final type = record.formItem?.type ?? record.mFormItem?.type;
    final label = record.label.isEmpty ? emptyWidget : Text(record.label, style: formLabelStyle);

    switch (type) {
      case TableFormItemType.password:
      case TableFormItemType.textarea:
      case TableFormItemType.input:
      case TableFormItemType.inputReadonly:
      case TableFormItemType.radio:
      case TableFormItemType.select:
      case TableFormItemType.file:
      case TableFormItemType.colorPicker:
      case TableFormItemType.switchx:
      case TableFormItemType.markdown:
      case TableFormItemType.editor:
      case TableFormItemType.datePicker:
      case TableFormItemType.timePicker:
      case TableFormItemType.dateRangePicker:
      case TableFormItemType.number:
      case TableFormItemType.custom:
        assert(record.formItem != null, 'formItem 未定义');

        final formItem = record.formItem!;
        final dataIndex = formItem.dataIndex ?? record.column;

        formItem.dataIndex = formItem.dataIndex ?? record.column;
        formItem.defaultValue = data[dataIndex];
        formItem.setValue = (v) => setState(() => data[dataIndex] = v);
        formItem.label = label;

        return FormItemWidget.s(config: formItem, actionType: widget.actionType, tableForm: true);

      case TableFormItemType.checkbox:
      case TableFormItemType.fileList:
        assert(record.mFormItem != null, 'mFormItem 未定义');

        final formItem = record.mFormItem!;
        final dataIndex = formItem.dataIndex ?? record.column;

        if (data[dataIndex] != null) {
          assert(data[dataIndex] is List<T>, '[ $dataIndex ] value type error, needed List<T> input ${data[dataIndex].runtimeType}');
        }

        formItem.dataIndex = formItem.dataIndex ?? record.column;
        formItem.defaultValue = data[dataIndex];
        formItem.setValue = (v) => setState(() => data[dataIndex] = v);
        formItem.label = label;

        return FormItemWidget.m(mConfig: formItem, actionType: widget.actionType, tableForm: true);

      case TableFormItemType.contentReadonly:
        final formItem = record.formItem!;
        final dataIndex = formItem.dataIndex ?? record.column;
        final initialValue = data[dataIndex];

        return FormItemWidget.s(
          tableForm: true,
          actionType: widget.actionType,
          config: FormItem<String>(
            defaultValue: formItem.defaultValue,
            dataIndex: dataIndex,
            leading: formItem.leading,
            label: label,
            value: initialValue ?? '',
            setValue: (v) => setState(() => data[dataIndex] = v),
            padding: formItem.padding,
            readonly: true,
            type: TableFormItemType.contentReadonly,
          ),
        );

      case null:
        final formItem = record.formItem ?? record.mFormItem;
        final dataIndex = formItem?.dataIndex ?? record.column;

        throw FormException('字段$dataIndex未设置[form type]属性');
    }
  }

  /// 获取表单数据
  Future<DataValidateResponse> formData(bool? useValidate) async {
    // 加载状态
    widget.tableFormState.submitButtonLoading = true;
    if (useValidate == true) {
      DataValidateResponse res = await widget.initialModel.fromMap(data).dataValidate(widget.actionType);
      res.data = data;
      return res;
    }

    return DataValidateResponse(data, true, '');
  }

  /// 提示信息
  void showSafeSnackBar(String message, MessageType type) {
    xMessage(context, message: message, type: type);
  }
}
