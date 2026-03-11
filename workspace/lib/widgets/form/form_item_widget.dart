import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/base.dart';
import '../../constants/style.dart';
import '../../repositories/foundations/model/form_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../../repositories/modules/app/app_provider.dart';
import '../../utils/debounce.dart';
import '../../utils/extensions.dart';
import '../../utils/functions.dart';
import '../../utils/timer.dart';
import '../../widgets/common_widget.dart';
import '../checkbox_group_widget.dart';
import '../editor_widget.dart';
import '../file_upload_widget.dart';
import '../markdown_widget.dart';
import '../radio_widget.dart';
import '../select_widget.dart';
import '../textarea_widget.dart';

class FormItemWidget<T> extends BaseFormItemWidget<T> {
  /// 操作类型
  final ActionType actionType;

  /// 最大宽度
  final double? maxWidth;

  /// 表格中的表单
  final bool? tableForm;

  /// 父级padding
  final EdgeInsets? parentPadding;

  /// Simple item
  const FormItemWidget.s({
    super.key,
    required super.config,
    this.actionType = ActionType.insert,
    this.maxWidth,
    this.parentPadding,
    this.tableForm,
  });

  /// list item
  const FormItemWidget.m({
    super.key,
    required super.mConfig,
    this.actionType = ActionType.insert,
    this.maxWidth,
    this.parentPadding,
    this.tableForm,
  });

  @override
  State<FormItemWidget<T>> createState() => FormItemWidgetState<T>();
}

class FormItemWidgetState<T> extends State<FormItemWidget<T>> {
  /// 小屏幕
  late final smallScreen = MediaQuery.of(context).size.width < 500;

  /// 文本输入框
  late TextEditingController textController;

  /// Text Editing Controller加载状态
  bool _controllerInitialized = false;

  /// 密码显示隐藏
  bool passwordObscured = true;

  /// 表单类型
  TableFormItemType? get getType => widget.config?.type ?? widget.mConfig?.type;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    _initializeControllers(LifecycleType.init);
  }

  @override
  void didUpdateWidget(FormItemWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controllerInitialized) return;

      // 延迟到下一帧检查
      // 判断刷新页面执行更新 阻止setState频繁更新
      // TODO 重置值
      if (widget.config?.value != oldWidget.config?.value && context.read<RefreshChangedProvider>().done) {
        Debounce.instance.call(() => _initializeControllers(LifecycleType.parentUpdated), ms: 1000, key: widget.config?.dataIndex);
      }
    });
  }

  @override
  void dispose() {
    _initializeControllers(LifecycleType.dispose);
    if (widget.config?.dataIndex != null) Debounce.instance.cancel(widget.config!.dataIndex!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.config == null && widget.mConfig == null) {
      return const Text('config, mConfig 不能同时为空');
    }

    final leading = widget.config?.leading ?? widget.mConfig?.leading;
    final content = widget.config?.expand ?? widget.mConfig?.expand;
    final label = widget.config?.label ?? widget.mConfig?.label;
    final labelWidth = widget.config?.labelWidth ?? widget.mConfig?.labelWidth ?? 120;
    final labelWidgets = Row(
      children: [
        emptyWidget,
        if (leading != null) ...[
          SizedBox(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(padding: const EdgeInsetsGeometry.only(top: 10), child: leading),
            ),
          ),
          if (label != null)
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsetsGeometry.only(top: 13, left: 13, right: 13),
                child: Row(children: [label, const Text(' :')]),
              ),
            ),
        ] else if (label != null)
          SizedBox(
            width: 80,
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(children: [
                const SizedBox(height: 12),
                Row(children: [label, const Text(' :')])
              ]),
            ),
          ),
      ],
    );
    final screenWidth = MediaQuery.of(context).size.width;
    double? contentWidth;
    if (widget.parentPadding != null && widget.maxWidth != null) {
      final padding = (widget.parentPadding?.left ?? 0) + (widget.parentPadding?.right ?? 0);
      final width = screenWidth - padding;
      if (widget.maxWidth! >= width) {
        contentWidth = width - 40;
      } else {
        contentWidth = widget.maxWidth! - padding;
      }
    }

    Widget contentWidget;
    if (smallScreen || widget.tableForm == true) {
      contentWidget = Column(
        children: [
          labelWidgets,
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.topLeft,
            child: content ?? _makeItem(),
          ),
        ],
      );
    } else {
      contentWidget = Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: labelWidth,
          child: labelWidgets,
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: content ?? _makeItem(),
          ),
        ),
      ]);
    }

    if (widget.tableForm == true) {
      return Column(
        children: [
          Padding(
            padding: (widget.config?.padding ?? widget.mConfig?.padding)!,
            child: contentWidget,
          ),
        ],
      );
    }

    return IntrinsicWidth(
      stepWidth: contentWidth,
      child: IntrinsicHeight(
        child: Padding(
          padding: (widget.config?.padding ?? widget.mConfig?.padding)!,
          child: contentWidget,
        ),
      ),
    );
  }

  Widget _makeItem() {
    bool readonly = widget.config?.readonly ?? widget.mConfig?.readonly ?? false;
    if (readonly && widget.actionType.isInsert == true) {
      readonly = false;
    }

    switch (getType) {
      case TableFormItemType.input:
        return TextField(
          controller: textController,
          readOnly: readonly,
          decoration: InputDecoration(
            // contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
            hintText: widget.config?.placeholder,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: tableTextFontSize,
            ),
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue[200]!),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: readonly ? Colors.transparent : Colors.blue[400]!),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: readonly ? Colors.transparent : Colors.blue,
                width: readonly ? 1.0 : 2.0,
              ),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        );

      case TableFormItemType.password:
        return TextField(
          readOnly: readonly,
          controller: textController,
          obscureText: passwordObscured,
          decoration: InputDecoration(
            // contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
            hintText: widget.config?.placeholder,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: tableTextFontSize,
            ),
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue[200]!),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: readonly ? Colors.transparent : Colors.blue[400]!),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: readonly ? Colors.transparent : Colors.blue,
                width: readonly ? 1.0 : 2.0,
              ),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            prefixIcon: const Icon(Icons.lock, size: tableTextFontSize + 3),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            suffixIcon: IconButton(
              icon: Icon(
                passwordObscured ? Icons.visibility : Icons.visibility_off,
                size: tableTextFontSize + 3,
              ),
              onPressed: () => setState(() => passwordObscured = !passwordObscured),
            ),
          ),
          keyboardType: TextInputType.visiblePassword,
        );

      case TableFormItemType.textarea:
        return TextareaWidget(
          controller: textController,
          hintText: widget.config?.placeholder,
          maxLines: widget.config?.maxLines,
          minLines: widget.config?.minLines,
          maxLength: widget.config?.maxLength,
          autoExpand: false,
          padding: const EdgeInsets.all(16.0),
        );

      case TableFormItemType.radio:
        return RadioGroupWidget<T>(
          config: widget.config!,
          padding: const EdgeInsets.symmetric(vertical: 8),
        );

      case TableFormItemType.select:
        return SelectWidget<T>(
          config: widget.config!,
          enableSearch: true,
          searchHintText: widget.config?.placeholder,
          dropdownMaxHeight: 400,
        );

      case TableFormItemType.checkbox:
        return CheckboxGroupWidget<T>(
          config: widget.mConfig!,
          padding: const EdgeInsets.all(12),
        );

      case TableFormItemType.file:
        return FileUploadWidget<T>(config: widget.config!);

      case TableFormItemType.colorPicker:
        return ColorPicker(
          color: hexToColor('${widget.config!.value}'),
          onColorChanged: (Color color) => widget.config!.setValue?.call(colorToHex(color) as T),
          width: 28,
          height: 28,
          borderRadius: 22,
          spacing: 5,
          runSpacing: 5,
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
          // wheelDiameter: 200,
          colorCodeReadOnly: readonly,
        );

      case TableFormItemType.switchx:
        return Container(
          width: 51 * 0.8,
          height: 51 * 0.8,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(),
          padding: const EdgeInsets.only(top: 2, left: 0),
          child: Transform.scale(
            scale: 0.8,
            child: CupertinoSwitch(
              key: const ValueKey('switch'),
              value: parseBool('${widget.config!.value}'),
              onChanged: (bool v) {
                dynamic val;
                if (T == String) {
                  val = v ? '1' : '0';
                } else if (T == bool) {
                  val = v;
                } else {
                  val = v ? 1 : 0;
                }
                widget.config!.setValue?.call(val as T);
              },
            ),
          ),
        );

      case TableFormItemType.number:
        return TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          readOnly: readonly,
          decoration: InputDecoration(
            // contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
            hintText: widget.config?.placeholder,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: tableTextFontSize,
            ),
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue[200]!),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: readonly ? Colors.transparent : Colors.blue[400]!),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: readonly ? Colors.transparent : Colors.blue,
                width: readonly ? 1.0 : 2.0,
              ),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        );

      case TableFormItemType.inputReadonly:
        var content = widget.config?.value ?? widget.config?.defaultValue;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12.0),
            Text(content == null ? '-' : '$content', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12.0),
            Divider(height: 1, color: Colors.grey[50]),
          ],
        );

      case TableFormItemType.contentReadonly:
        var content = widget.config?.value ?? widget.config?.defaultValue;
        return Text(content == null ? '-' : '$content', style: const TextStyle(fontSize: 16));

      case TableFormItemType.datePicker:
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              if (widget.config?.value != null) ...[
                Text(parseInt(widget.config?.value).toStandardString()),
                const SizedBox(width: 20),
              ],
              makeOutlinedButton(
                label: '选择日期',
                bgColor: Colors.orange.withValues(alpha: .9),
                icon: Icons.date_range_rounded,
                onPressed: () async {
                  DateTimePicker.date(
                    context: context,
                    defaultValue: widget.config?.value ?? DateTime.now(),
                    useTime: widget.config?.useTimeSecondTimestampPicker == true || widget.config?.useMillisecondsTimestampPicker == true,
                  ).then((date) {
                    if (date == null) return;
                    widget.config?.setValue?.call(
                      DateTimePicker.toTimestamp(date, useMilliseconds: widget.config?.useMillisecondsTimestampPicker == true) as T,
                    );
                  });
                },
              )
            ],
          ),
        );

      case TableFormItemType.dateRangePicker:
        DateTime startTime = DateTime.now();
        DateTime endTime = DateTime.now();
        if (widget.config?.value != null && widget.config?.value is List<int>) {
          final v = widget.config?.value as List<int>;
          if (v.length == 2) {
            startTime = v[0].toDateTime();
            endTime = v[1].toDateTime();
          }
        }

        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            children: [
              makeOutlinedButton(
                label: '开始时间',
                bgColor: Colors.orange.withValues(alpha: .9),
                icon: Icons.date_range_rounded,
                onPressed: () async {
                  DateTimePicker.date(
                    context: context,
                    defaultValue: startTime,
                    useTime: widget.config?.useTimeSecondTimestampPicker == true || widget.config?.useMillisecondsTimestampPicker == true,
                  ).then((date) {
                    if (date == null) return;
                    widget.config?.setValue?.call(
                      [
                        DateTimePicker.toTimestamp(date, useMilliseconds: widget.config?.useMillisecondsTimestampPicker == true),
                        DateTimePicker.toTimestamp(endTime, useMilliseconds: widget.config?.useMillisecondsTimestampPicker == true),
                      ] as T,
                    );
                  });
                },
              ),
              const SizedBox(width: 20),
              makeOutlinedButton(
                label: '结束时间',
                bgColor: Colors.orange.withValues(alpha: .9),
                icon: Icons.date_range_rounded,
                onPressed: () async {
                  DateTimePicker.date(
                    context: context,
                    defaultValue: endTime,
                    useTime: widget.config?.useTimeSecondTimestampPicker == true || widget.config?.useMillisecondsTimestampPicker == true,
                  ).then((date) {
                    if (date == null) return;
                    widget.config?.setValue?.call(
                      [
                        DateTimePicker.toTimestamp(startTime, useMilliseconds: widget.config?.useMillisecondsTimestampPicker == true),
                        DateTimePicker.toTimestamp(date, useMilliseconds: widget.config?.useMillisecondsTimestampPicker == true),
                      ] as T,
                    );
                  });
                },
              ),
              if (widget.config?.value != null) ...[
                const SizedBox(height: 40),
                Row(
                  children: [
                    Text('${DateTimePicker.toTimestamp(startTime).toStandardString()} - ${DateTimePicker.toTimestamp(endTime).toStandardString()}'),
                  ],
                ),
              ]
            ],
          ),
        );

      case TableFormItemType.timePicker:
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              if (widget.config?.value != null) ...[
                Text('${widget.config?.value}'),
                const SizedBox(width: 20),
              ],
              makeOutlinedButton(
                label: '选择时间',
                bgColor: Colors.orange.withValues(alpha: .9),
                icon: Icons.date_range_rounded,
                onPressed: () async {
                  DateTimePicker.time(
                    context: context,
                    defaultValue: widget.config?.value is String ? DateTimeFormat.timeOnly.parse('${widget.config?.value}') : DateTime.now(),
                  ).then((date) {
                    if (date == null) return;

                    widget.config?.setValue?.call('${date.hour}:${date.minute}:${date.second}' as T);
                  });
                },
              )
            ],
          ),
        );

      case TableFormItemType.markdown:
        final value = widget.config?.value == null ? '' : (widget.config?.value is String ? (widget.config?.value as String) : '${widget.config?.value}');
        return MarkdownWidget(
          readonly: widget.config?.readonly ?? false,
          value: value,
          setValue: (value) => widget.config?.setValue?.call(value as T),
        );

      case TableFormItemType.editor:
        final value = widget.config?.value == null ? '' : (widget.config?.value is String ? (widget.config?.value as String) : '${widget.config?.value}');
        return EditorWidget(
          readonly: widget.config?.readonly ?? false,
          value: value,
          setValue: (value) => widget.config?.setValue?.call(value as T),
        );

      case TableFormItemType.custom:
        if (widget.config?.itemRender == null) {
          return const Text('未设置 item render');
        }

        return widget.config?.itemRender?.call(widget.config!) ?? const Text('未设置 item render[null]');

      default:
        return Text('不支持的类型$getType');
    }
  }

  void _onChange() {
    switch (getType) {
      case TableFormItemType.input:
        widget.config?.setValue?.call(textController.text as T);
        break;

      case TableFormItemType.number:
        int number = parseInt(textController.text);
        if (!isNumeric(textController.text)) {
          textController.text = number.toString();
        }

        widget.config?.setValue?.call(number as T);
        break;

      default:
        break;
    }
  }

  void _initializeControllers(LifecycleType type) {
    switch (getType) {
      case TableFormItemType.input:
      case TableFormItemType.number:
      case TableFormItemType.password:
      case TableFormItemType.textarea:
        _inputDispatch(type);
        return;

      default:
        return;
    }
  }

  void _inputDispatch(LifecycleType type) {
    switch (type) {
      case LifecycleType.init:
        String content = widget.config?.value != null ? '${widget.config?.value}' : '';
        String defaultValue = widget.config?.defaultValue != null ? '${widget.config?.defaultValue}' : '';
        textController = TextEditingController(text: content == '' ? (defaultValue.isEmpty ? '' : defaultValue) : content);
        textController.addListener(_onChange);
        break;

      case LifecycleType.dispose:
        textController.dispose();
        textController.removeListener(_onChange);
        break;

      case LifecycleType.parentUpdated:
        textController.text = widget.config?.value?.toString() ?? '';
        break;
    }

    _controllerInitialized = true;
  }
}
