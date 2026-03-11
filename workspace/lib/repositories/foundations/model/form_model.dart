import 'package:flutter/material.dart';

class FormException implements Exception {
  final String message;

  final int? code;

  FormException(this.message, {this.code});

  @override
  String toString() => message;
}

/// 选项项模型
/// 用于表单选项、下拉列表等场景
class OptionItemModel<T> {
  /// 类型：'item' 表示选项项,'group' 表示分组
  final String type;

  /// 显示标签
  final String label;

  /// 选项值
  final T? value;

  /// 图标组件（可选）
  final Widget? icon;

  /// 描述信息（可选）
  final String? description;

  const OptionItemModel({
    this.type = 'item',
    required this.label,
    this.value,
    this.icon,
    this.description,
  });

  /// 是否为分组
  bool get isGroup => type == 'group';

  /// 是否为选项项
  bool get isItem => type == 'item';
}

/// 选项参数模型
/// 用于配置选项列表的显示方式
class OptionParams<T> {
  /// 选项列表
  final List<OptionItemModel<T>> options;

  /// 排列方向（水平或垂直）
  final Axis direction;

  /// 选项间距
  final EdgeInsets spacing;

  /// 是否换行
  final bool wrap;

  /// 选中颜色
  final Color? activeColor;

  const OptionParams({
    required this.options,
    this.direction = Axis.horizontal,
    this.spacing = const EdgeInsets.only(right: 4.0),
    this.wrap = true,
    this.activeColor,
  });

  /// 性别选项列表
  static List<OptionItemModel<int>> genders() {
    return [
      const OptionItemModel<int>(type: 'item', label: '保密', value: 0),
      const OptionItemModel<int>(type: 'item', label: '男', value: 1),
      const OptionItemModel<int>(type: 'item', label: '女', value: 2),
    ];
  }

  /// 状态选项列表
  static List<OptionItemModel<int>> states() {
    return [
      const OptionItemModel<int>(type: 'item', label: '未启用', value: 0),
      const OptionItemModel<int>(type: 'item', label: '已启用', value: 1),
    ];
  }
}

enum TableFormItemType {
  /// 文本输入框
  input,

  /// 单选
  radio,

  /// 单行只读文本
  inputReadonly,

  /// 多行只读文本
  contentReadonly,

  /// 密码
  password,

  /// 多行文本
  textarea,

  /// 下拉菜单
  select,

  /// 复选
  checkbox,

  /// 文件上传
  file,

  /// 文件上传
  fileList,

  /// 颜色选择
  colorPicker,

  /// 切换开关
  switchx,

  /// markdown
  markdown,

  /// 富文本编辑器
  editor,

  /// 日期选择
  timePicker,

  /// 日期选择
  datePicker,

  // 日期范围选择
  dateRangePicker,

  /// 数字选择器
  number,

  /// 自定义
  custom,
}

/// 表单项的基础抽象组件（不包含value相关属性）
abstract class BaseFormItem<T> {
  /// 左侧图标或自定义控件
  Widget? leading;

  /// 表单项的标题
  Widget? label;

  /// 表单项的标题宽度
  double? labelWidth;

  /// 右侧主要内容区域
  Widget? expand;

  /// 数据字段名
  String? dataIndex;

  /// 是否为只读模式
  bool? readonly;

  /// 表单项类型
  TableFormItemType? type;

  /// 选项类控件的参数配置
  OptionParams<T>? optionParams;

  /// 整个表单项的内边距
  EdgeInsetsGeometry padding;

  /// placeholder
  String? placeholder;

  /// 最大行数
  int maxLines;

  /// 最小行数
  int minLines;

  /// 最大长度
  int maxLength;

  /// 自动拓展高度
  bool autoExpand;

  /// 文件上传 文件类型限制
  List<String>? allowedExtensions;

  /// 是否使用 秒
  bool? useTimeSecondTimestampPicker;

  /// 是否使用 毫秒
  bool? useMillisecondsTimestampPicker;

  BaseFormItem({
    this.leading,
    this.label,
    this.expand,
    this.dataIndex,
    this.readonly,
    this.type,
    this.optionParams,
    this.allowedExtensions,
    this.padding = const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    this.placeholder,
    this.maxLines = 6,
    this.minLines = 3,
    this.maxLength = 300,
    this.labelWidth = 120,
    this.autoExpand = false,
    this.useTimeSecondTimestampPicker,
    this.useMillisecondsTimestampPicker,
  });
}

typedef ItemRender<T> = Widget Function(FormItem<T> data);
typedef FormItemsType<T extends BaseFormItem> = List<T>;

/// 单值表单项
class FormItem<T> extends BaseFormItem<T> {
  /// 默认值
  T? defaultValue;

  /// 当前字段的值
  T? value;

  /// 值变更回调函数
  void Function(T)? setValue;

  /// 自定义渲染 结合 type = custom生效
  ItemRender<T>? itemRender;

  FormItem({
    required this.value,
    required super.label,
    required super.dataIndex,
    required super.type,
    this.defaultValue,
    this.setValue,
    this.itemRender,
    super.leading,
    super.expand,
    super.readonly,
    super.optionParams,
    super.padding,
    super.placeholder,
    super.maxLines,
    super.minLines,
    super.maxLength,
    super.autoExpand,
    super.allowedExtensions,
    super.useTimeSecondTimestampPicker,
    super.useMillisecondsTimestampPicker,
    super.labelWidth,
  });

  /// 表格中使用
  FormItem.t({
    required super.type,
    this.defaultValue,
    this.value,
    this.setValue,
    this.itemRender,
    super.dataIndex,
    super.expand,
    super.leading,
    super.label,
    super.padding,
    super.readonly,
    super.optionParams,
    super.placeholder,
    super.maxLines,
    super.minLines,
    super.maxLength,
    super.autoExpand,
    super.allowedExtensions,
    super.useTimeSecondTimestampPicker,
    super.useMillisecondsTimestampPicker,
    super.labelWidth,
  });

  FormItem.s({
    required this.value,
    required this.setValue,
    required super.optionParams,
    this.defaultValue,
    this.itemRender,
    super.label,
    super.dataIndex,
    super.type,
    super.leading,
    super.expand,
    super.readonly,
    super.padding,
    super.placeholder,
    super.maxLines,
    super.minLines,
    super.maxLength,
    super.autoExpand,
    super.allowedExtensions,
    super.useTimeSecondTimestampPicker,
    super.useMillisecondsTimestampPicker,
    super.labelWidth,
  });
}

/// 多值表单项
class MFormItem<T> extends BaseFormItem<T> {
  /// 默认值
  List<T>? defaultValue;

  /// 当前字段的值
  List<T>? value;

  /// 值变更回调函数
  void Function(List<T>)? setValue;

  /// 自定义渲染 结合 type = custom生效
  Widget? Function({List<T>? value, void Function(List<T>)? setValue})? itemRender;

  MFormItem({
    this.defaultValue,
    this.value,
    this.setValue,
    this.itemRender,
    super.leading,
    super.label,
    super.expand,
    super.dataIndex,
    super.readonly,
    super.type,
    super.optionParams,
    super.padding,
    super.placeholder,
    super.maxLines,
    super.minLines,
    super.maxLength,
    super.autoExpand,
    super.allowedExtensions,
    super.labelWidth,
  });

  /// 表格中使用
  MFormItem.t({
    required super.type,
    this.defaultValue,
    this.value,
    this.setValue,
    this.itemRender,
    super.dataIndex,
    super.expand,
    super.leading,
    super.label,
    super.padding,
    super.readonly,
    super.optionParams,
    super.placeholder,
    super.maxLines,
    super.minLines,
    super.maxLength,
    super.autoExpand,
    super.allowedExtensions,
    super.useTimeSecondTimestampPicker,
    super.useMillisecondsTimestampPicker,
    super.labelWidth,
  });
}

/// 表单项的基础抽象组件
abstract class BaseFormItemWidget<T> extends StatefulWidget {
  /// 字段配置项
  final FormItem<T>? config;
  final MFormItem<T>? mConfig;

  const BaseFormItemWidget({
    super.key,
    this.config,
    this.mConfig,
  });
}
