import 'package:flutter/material.dart';

import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/model/table_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../common_widget.dart';
import '../hint_widget.dart';
import 'table_form_widget.dart';

class TableFormFooterWidget<T extends XModel, PT> extends BaseTableWidget<T, PT> {
  /// 表单key
  final GlobalKey<TableFormWidgetState<T, PT>> tableFormKey;

  /// 表单状态
  final TableFormState<T, PT> tableFormState;

  /// 关闭表单
  final VoidCallback close;

  /// 获取列表
  final VoidCallback fetchList;

  /// 操作类型
  final ActionType actionType;

  const TableFormFooterWidget({
    Key? key,
    required ColumnItems<T> columns,
    required TableDataService<T, PT> dataService,
    required T initialModel,
    required this.tableFormKey,
    required this.tableFormState,
    required this.close,
    required this.fetchList,
    required this.actionType,
  }) : super(key: key, columns: columns, initialModel: initialModel, dataService: dataService);

  @override
  State<TableFormFooterWidget<T, PT>> createState() => TableFormFooterWidgetState<T, PT>();
}

class TableFormFooterWidgetState<T extends XModel, PT> extends State<TableFormFooterWidget<T, PT>> {
  /// 表单提交按钮加载状态
  bool loading = false;

  @override
  void initState() {
    widget.tableFormState.addListener(formState);
    super.initState();
  }

  @override
  void dispose() {
    widget.tableFormState.removeListener(formState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _submitButton(),
        const SizedBox(width: 16, height: 50),
      ],
    );
  }

  /// 提交按钮
  Widget _submitButton() {
    return makeOutlinedButton(
      label: widget.actionType.isInsert ? '提交' : '更新',
      bgColor: widget.actionType.isInsert ? Colors.blue : Colors.green,
      icon: widget.actionType.isInsert ? Icons.add_circle_outlined : Icons.edit,
      loading: loading,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      onPressed: () async {
        if (loading) return;
        widget.tableFormState.submitButtonLoading = true;
        void callback() {
          widget.tableFormState.submitButtonLoading = false;
        }

        widget.tableFormKey.currentState?.formData(true).then((res) {
          if (!res.state) {
            callback();
            widget.tableFormKey.currentState?.showSafeSnackBar(
              res.message.isEmpty ? '表单校验失败' : res.message,
              MessageType.warning,
            );
            return;
          }

          if (res.data.isEmpty) {
            callback();
            widget.tableFormKey.currentState?.showSafeSnackBar('表单记录不能为空', MessageType.warning);
            return;
          }

          // 添加记录
          if (widget.actionType.isInsert) {
            widget.dataService.insert?.call(res.data).then((data) {
              widget.tableFormState.submitButtonLoading = false;
              widget.tableFormState.lastInsertId = data;
              widget.close();
              showSafeSnackBar('创建成功', MessageType.success);
              // 获取列表
              widget.fetchList();
            }).catchError((err) {
              callback();
              widget.tableFormKey.currentState?.showSafeSnackBar('${err.message}', MessageType.error);
            });
            return;
          }

          // 指定更新字段
          List<String> columns = widget.columns.where((item) {
            return item.formItem != null && item.formItem?.readonly != true;
          }).map((item) {
            return item.column;
          }).toList();
          // 更新记录
          widget.dataService.update?.call(widget.initialModel.copyWith(res.data) as T, columns: columns).then((data) {
            widget.tableFormState.submitButtonLoading = false;
            widget.tableFormState.lastModifyId = widget.initialModel.getPKValue().when<PT>(string: (value) => value as PT, num: (value) => value as PT);
            widget.close();
            showSafeSnackBar('更新成功', MessageType.success);
            // 获取列表
            widget.fetchList();
          }).catchError((err) {
            callback();
            widget.tableFormKey.currentState?.showSafeSnackBar('${err.message}', MessageType.error);
          });
        }).catchError((err) {
          callback();
          widget.tableFormKey.currentState?.showSafeSnackBar('${err.message}', MessageType.error);
        });
      },
    );
  }

  /// 表单状态
  void formState() {
    if (!mounted) return;
    setState(() {
      loading = widget.tableFormState.submitButtonLoading;
    });
  }

  /// 提示信息
  void showSafeSnackBar(String message, MessageType type) {
    xMessage(context, message: 'message', type: type);
  }
}
