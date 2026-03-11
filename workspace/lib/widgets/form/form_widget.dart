import 'package:flutter/material.dart';

import '../../constants/base.dart';
import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/model/form_model.dart';
import '../../repositories/foundations/types/base.dart';
import 'form_item_widget.dart';

class FormWidget<T extends BaseModel> extends StatefulWidget {
  final List<Widget> columnWidgets;
  final FormItemsType items;
  final List<Widget> actions;
  final double maxWidth;
  final Widget? submitButton;
  final bool modalInnerState;
  final bool innerTable;

  /// 操作类型
  final ActionType actionType;

  const FormWidget.table({
    super.key,
    required this.columnWidgets,
    this.submitButton,
    this.maxWidth = 600,
    this.modalInnerState = false,
    this.actionType = ActionType.insert,
    this.actions = const <Widget>[],
  })  : items = const [],
        innerTable = true;

  const FormWidget({
    super.key,
    required this.items,
    this.submitButton,
    this.maxWidth = 600,
    this.modalInnerState = false,
    this.actionType = ActionType.insert,
    this.actions = const <Widget>[],
  })  : columnWidgets = const <Widget>[],
        innerTable = false;

  @override
  State<FormWidget<T>> createState() => FormWidgetState<T>();
}

class FormWidgetState<T extends BaseModel> extends State<FormWidget<T>> {
  double _maxWidth = 0;

  double get maxWidth => MediaQuery.of(context).size.width < _maxWidth ? 400 : _maxWidth;

  set maxWidth(double v) => _maxWidth = v;

  @override
  void initState() {
    super.initState();

    maxWidth = widget.maxWidth;
  }

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.all(16.0);
    Widget content;
    if (widget.innerTable == true) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: widget.columnWidgets,
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...widget.items.map((item) {
            if (item is FormItem) {
              return FormItemWidget.s(
                config: item,
                actionType: widget.actionType,
                maxWidth: maxWidth,
                parentPadding: padding,
              );
            }

            return FormItemWidget.m(
              mConfig: item as MFormItem,
              actionType: widget.actionType,
              maxWidth: maxWidth,
              parentPadding: padding,
            );
          }),
          const SizedBox(height: 20)
        ],
      );
    }

    if (widget.modalInnerState) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              content,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Spacer(),
                  ...widget.actions,
                  if (widget.submitButton != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: widget.submitButton,
                    ),
                  if (!isDesktop) const Spacer(),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      );
    }

    // page 中使用
    return Scaffold(
      body: Center(
        child: Padding(
          padding: padding,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: double.infinity,
                    child: Row(
                      children: [
                        const Spacer(),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          child: content,
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Spacer(),
                    ...widget.actions,
                    Padding(
                      padding: const EdgeInsets.only(left: 20, top: 20),
                      child: widget.submitButton,
                    ),
                    if (!isDesktop) const Spacer(),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
