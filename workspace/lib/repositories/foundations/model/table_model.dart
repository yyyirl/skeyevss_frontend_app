import 'package:flutter/cupertino.dart';

import '../rest/rest_model.dart';
import '../types/option_type.dart';
import 'base_model.dart';
import 'form_model.dart';

typedef ColumnBuilder<T extends XModel> = Widget Function(T item);

typedef ColumnItems<T extends XModel> = List<ColumnItemModel<T>>;

typedef SetParentState<T extends XModel> = Function({List<T>? checkedRecords});

enum ColumnType {
  /// 默认 render
  def,

  /// 时间戳类型 将被格式化为 YMDHis
  timestamp,

  /// 状态类型
  state,

  /// 单选
  radio,

  /// 切换开关
  switchx,

  /// 下拉菜单
  select,

  /// 输入框
  input
}

class ColumnItemModel<T extends XModel> {
  /// 固定左侧
  final bool fixed;

  /// 字段宽度
  final double width;

  /// 字段名称
  final String label;

  /// 字段键值
  final String column;

  /// 复制
  final bool useCopy;

  /// 需要复制的内容
  final String? copyContent;

  /// 字段类型
  final ColumnType? type;

  /// 选项
  final List<OptionItem>? options;

  /// 单元格
  final ColumnBuilder<T>? cellRender;

  /// placeholder
  final String? placeholder;

  /// placeholder
  final bool? useSearch;

  /// 排序
  final bool? useSort;

  /// cell 背景色
  final Color? backgroundColor;

  /// 点击触发
  final Function(T model, ColumnItemModel<T> columnItemModel)? onTap;

  /// 不在表格中显示(如果设置了表单选项,同时不显示在表格中时使用)
  final bool? hidden;

  /// 表单配置项 为空不设置表单字段
  final FormItem? formItem;
  final MFormItem? mFormItem;

  const ColumnItemModel({
    Key? key,
    required this.width,
    required this.label,
    required this.column,
    this.cellRender,
    this.fixed = false,
    this.useSearch = false,
    this.useCopy = false,
    this.useSort = false,
    this.type = ColumnType.def,
    this.options,
    this.placeholder,
    this.onTap,
    this.formItem,
    this.mFormItem,
    this.backgroundColor,
    this.hidden,
    this.copyContent,
  });
}

/// 数据操作接口
///
/// 泛型说明：
/// - T: 数据Model,必须继承 [XModel]
/// - PT: 主键类型(如 int、String)
class TableDataService<T extends XModel, PT> {
  /// 获取列表
  final ListFetcher<T> list;

  /// 获取详情
  final RowFetcher<T, PT>? row;

  /// 更新记录
  final UpdateHandler<T>? update;

  /// 删除记录
  ///
  /// 不设置将不会显示选择框
  final DeleteHandler? delete;

  /// 创建记录
  ///
  /// 不设置将不会显示创建按钮
  final InsertHandler<PT>? insert;

  const TableDataService({
    required this.list,
    this.row,
    this.update,
    this.delete,
    this.insert,
  });

  const TableDataService._internal({
    required this.list,
    this.row,
    this.update,
    this.delete,
    this.insert,
  });

  /// 创建以 [int] 为主键的服务
  static TableDataService<T, int> I<T extends XModel>({
    required ListFetcher<T> list,
    RowFetcher<T, int>? row,
    UpdateHandler<T>? update,
    DeleteHandler? delete,
    InsertHandler<int>? insert,
  }) {
    return TableDataService<T, int>._internal(
      list: list,
      row: row,
      update: update,
      delete: delete,
      insert: insert,
    );
  }

  /// 创建以 [String] 为主键的服务
  static TableDataService<T, String> S<T extends XModel>({
    required ListFetcher<T> list,
    RowFetcher<T, String>? row,
    UpdateHandler<T>? update,
    DeleteHandler? delete,
    InsertHandler<String>? create,
  }) {
    return TableDataService<T, String>._internal(
      list: list,
      row: row,
      update: update,
      delete: delete,
      insert: create,
    );
  }
}

/// table base
abstract class BaseTableWidget<T extends XModel, PT> extends StatefulWidget {
  /// 初始化model 这是一个空model
  final T initialModel;

  /// 列字段
  final ColumnItems<T> columns;

  /// 行高 >= 60
  final double rowHeight;

  /// 默认分页条数
  final int defaultPageSize;

  /// 数据操作接口
  final TableDataService<T, PT> dataService;

  /// 是否使用表单
  ///
  /// 需要配合 dataService中的create update
  final bool useForm;

  /// 是否使用更新 需要配合 dataService中的update
  ///
  /// 表单中false 不显示更新按钮
  /// 表格中false 不显示行记录更新按钮
  final bool useUpdate;

  const BaseTableWidget({
    super.key,
    required this.columns,
    required this.dataService,
    required this.initialModel,
    double rowHeight = 60,
    this.defaultPageSize = 20,
    this.useForm = true,
    this.useUpdate = true,
  }) : rowHeight = rowHeight <= 60 ? 60 : rowHeight;
}

/// 表格表单状态
class TableFormState<T extends XModel, PT> with ChangeNotifier {
  /// 表单提交按钮加载状态
  bool _submitButtonLoading = false;

  /// 最后插入id
  PT? _lastInsertId;

  /// 最后更新id
  PT? _lastModifyId;

  bool get submitButtonLoading => _submitButtonLoading;

  PT? get lastInsertId => _lastInsertId;

  PT? get lastModifyId => _lastModifyId;

  set submitButtonLoading(bool value) {
    if (_submitButtonLoading != value) {
      _submitButtonLoading = value;
      notifyListeners();
    }
  }

  set lastInsertId(PT? value) {
    if (_lastInsertId != value) {
      _lastInsertId = value;
      notifyListeners();
    }
  }

  set lastModifyId(PT? value) {
    if (_lastModifyId != value) {
      _lastModifyId = value;
      notifyListeners();
    }
  }
}
