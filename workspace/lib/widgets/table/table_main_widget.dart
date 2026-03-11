import 'package:flutter/material.dart';
import 'package:horizontal_data_table/horizontal_data_table.dart';
import 'package:provider/provider.dart';

import '../../constants/base.dart';
import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/model/table_model.dart';
import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/foundations/rest/rest_provider.dart';
import '../../repositories/foundations/types/base.dart';
import '../../repositories/foundations/types/checked_all_state_type.dart';
import '../../repositories/foundations/types/operator_type.dart';
import '../../repositories/modules/theme/theme_provider.dart';
import '../../utils/confirm.dart';
import '../../utils/debounce.dart';
import '../../utils/extensions.dart';
import '../../utils/functions.dart';
import '../../widgets/table/row_cell_widget.dart';
import '../../widgets/table/table_form_widget.dart';
import '../common_widget.dart';
import '../hint_widget.dart';
import '../select_state_widget.dart';
import 'head_cell_widget.dart';
import 'table_body_left_cell_widget.dart';
import 'table_cell_render_widget.dart';
import 'table_footer_widget.dart';
import 'table_form_footer_widget.dart';

class TableMainWidget<T extends XModel, PT> extends BaseTableWidget<T, PT> {
  const TableMainWidget({
    super.key,
    required super.columns,
    required super.dataService,
    required super.initialModel,
    super.useForm,
    super.useUpdate,
    super.rowHeight,
    super.defaultPageSize,
  });

  @override
  State<TableMainWidget<T, PT>> createState() => TableMainWidgetState<T, PT>();
}

class TableMainWidgetState<T extends XModel, PT> extends State<TableMainWidget<T, PT>> {
  /// 列表
  List<T> records = <T>[];

  /// 总条数
  int total = 0;

  /// 高亮背景色
  final highlightBackgroundColor = hexToColor('#98D8EF', opacity: 0.2);

  ////////////////// 选中行记录
  List<T> _checkedRecords = <T>[];

  List<T> get checkedRecords => _checkedRecords;

  set checkedRecords(List<T> list) {
    _checkedRecords = list.where((item) => item.deletable()).toList();
  }

  ////////////////// 选中行记录

  /// 全选状态
  SelectAllState get selectAllState => SelectAllState.fromCounts(checkedRecords.length, records.length);

  /// 加载状态
  bool tableLoading = true;

  /// 底部删除按钮加载状态
  bool deleteLoading = false;

  /// 列表请求参数
  late RestRequestListParams fetchListParams = RestRequestListParams(limit: widget.defaultPageSize);

  /// 表单key
  late final GlobalKey<TableFormWidgetState<T, PT>> tableFormKey = GlobalKey();

  /// 表格刷新唯一值
  final String tableOnAppBarRefreshUniqueId = uniqueId();

  /////////////////////////////////////////
  //////////////// 表单状态 ////////////////
  /////////////////////////////////////////

  /// 表单状态
  ///
  /// 在模态框中无法直接更新上层组件,采用通知方式更新
  late TableFormState<T, PT> tableFormState = TableFormState<T, PT>();

  /// 最后插入id
  PT? _lastInsertId;

  PT? get lastInsertId => _lastInsertId;

  set lastInsertId(PT? v) {
    _lastInsertId = v;
    if (_lastInsertId != null) {
      Debounce.instance.call(
        () {
          if (!mounted) return;
          _lastInsertId = null;
          setState(() {});
        },
        ms: 3000,
        key: '_lastInsertId',
      );
    }
  }

  /// 最后更新id
  PT? _lastModifyId;

  PT? get lastModifyId => _lastModifyId;

  set lastModifyId(PT? v) {
    _lastModifyId = v;
    if (_lastModifyId != null) {
      Debounce.instance.call(
        () {
          if (!mounted) return;
          _lastModifyId = null;
          setState(() {});
        },
        ms: 3000,
        key: '_lastModifyId',
      );
    }
  }

  /// 表单提交按钮加载状态
  bool formSubmitButtonLoading = false;

  /////////////////////////////////////////
  //////////////// 表单状态 ////////////////
  /////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    // 注册刷新
    onAppBarRefresher[tableOnAppBarRefreshUniqueId] = fetchList;
    // 初始化列表请求参数
    fetchList();
    fetchListParams.addListener(fetchList);
    tableFormState.addListener(setFormState);
  }

  @override
  void dispose() {
    // 移除刷新
    onAppBarRefresher.remove(tableOnAppBarRefreshUniqueId);
    fetchListParams.removeListener(fetchList);
    tableFormState.removeListener(setFormState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RestRequestListParamsChangedProvider()),
      ],
      child: Builder(
        builder: (context) {
          return Column(
            children: [
              Expanded(child: tableLoading ? loadingWidget : _body(context)),
              if (!tableLoading) _footer(context),
            ],
          );
        },
      ),
    );
  }

  /// 表单状态同步
  void setFormState() {
    if (!mounted) return;

    setState(() {
      formSubmitButtonLoading = tableFormState.submitButtonLoading;

      lastInsertId = tableFormState.lastInsertId;
      lastModifyId = tableFormState.lastModifyId;
    });
  }

  /// 获取列表
  void fetchList() {
    if (!mounted) return;

    // 清空选择
    setState(() {
      checkedRecords = [];
      tableLoading = true;
    });

    // 获取列表
    widget.dataService.list(fetchListParams).then((data) {
      if (!mounted) return;

      setState(() {
        records = data?.list ?? [];
        total = data?.count ?? 0;
      });
    }).catchError((err) {
      showSafeSnackBar(err.message, MessageType.warning);
    }).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() => tableLoading = false);
      });
    });
  }

  /// 更新记录
  ///
  /// 更新单个字段
  Future<bool> update({
    required T model,
    required int index,
    required String column,
    required Object value,
  }) async {
    if (await widget.dataService.update?.call(model, updateItem: RestUpdateDataItemModel.S(column, value)) == true) {
      showSafeSnackBar('更新成功', MessageType.success);
      // 更新列表
      setState(() => records[index].updateWithMap({column: value}));

      return Future.delayed(const Duration(milliseconds: 500), () {
        return true;
      });
    }

    showSafeSnackBar('更新失败', MessageType.error);
    return Future.delayed(const Duration(milliseconds: 500), () {
      return false;
    });
  }

  /// 删除记录
  Future<bool> delete(List<T> list, {bool multiple = false}) async {
    return XConfirm.delete(
      context: context,
      content: '确认删除吗',
      onConfirm: () async {
        final state = await widget.dataService.delete?.call([
          ConditionItemModel(
            column: list[0].getPrimaryKey(),
            value: list.map(
              (item) {
                final v = item.getPKValue();
                return v.when<PT>(string: (value) => value as PT, num: (value) => value as PT);
              },
            ).toList(),
          ),
        ]);
        if (state == true) {
          showSafeSnackBar('删除成功', MessageType.success);
          // 更新列表
          fetchList();
          return;
        }

        showSafeSnackBar('删除失败', MessageType.error);
      },
    );
  }

  /// 表格操作
  Future<bool> rowActions(ActionType actionType, [int? index]) async {
    setState(() {
      lastInsertId = null;
      lastModifyId = null;
    });

    final title = Text('${actionType.label}记录', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));

    /////////////// 更新记录 删除记录
    T model = widget.initialModel;
    if (actionType.isUpdate || actionType.isDelete) {
      if (index == null || index < 0) {
        showSafeSnackBar('参数错误[index]', MessageType.error);
        return false;
      }

      T? record = records.getOrNull(index);
      if (record == null) {
        showSafeSnackBar('记录不存在', MessageType.error);
        return false;
      }

      if (actionType.isDelete) {
        return delete([record]);
      }

      model = record;
    }
    /////////////// 更新记录

    /// 表单弹窗
    cardModal(
      context: context,
      body: buildWithProvider(
        TableFormWidget(
          tableFormState: tableFormState,
          actionType: actionType,
          key: tableFormKey,
          columns: widget.columns,
          dataService: widget.dataService,
          initialModel: model,
        ),
      ),
      header: (close) => Row(children: [const Spacer(), title, const Spacer()]),
      footer: (close) => TableFormFooterWidget(
        actionType: actionType,
        tableFormKey: tableFormKey,
        close: close,
        tableFormState: tableFormState,
        fetchList: fetchList,
        columns: widget.columns,
        dataService: widget.dataService,
        initialModel: model,
      ),
    );
    return true;
  }

  /// 提示信息
  void showSafeSnackBar(String message, MessageType type) {
    xMessage(context, message: message, type: type);
  }

  /// 固定栏位宽度
  double fixedCellWidth([double width = 0]) => width + 84;

  /// table header
  List<Widget> _headers() {
    final themeState = Provider.of<ThemeProvider>(context);
    return widget.columns.where((item) => item.hidden != true).toList().asMap().entries.map((entry) {
      final key = entry.key;
      final item = entry.value;
      final content = HeaderCellWidget(
        index: key,
        fetchListParams: fetchListParams,
        columnItemModel: item,
        height: widget.rowHeight,
        sortColumn: fetchListParams.sorts.isNotEmpty ? fetchListParams.sorts[0].column : null,
        onSort: (column, sortType) {
          setState(() => fetchListParams.sorts = sortType.isDef ? [] : [RestSortItemModel.S(column, sortType)]);
        },
        onSearch: (column, value) {
          setState(() {
            // 替换条件
            fetchListParams.conditions = ConditionItemModel.upsertByColumn(
              fetchListParams.conditions,
              ConditionItemModel(
                column: column,
                value: value,
                operator: XOperator.like,
              ),
            );
          });
        },
      );

      Widget cellContent = content;
      if (key == 0 && widget.dataService.delete != null) {
        cellContent = InkWell(
          onTap: () => setState(() {
            checkedRecords = selectAllState.isAll || selectAllState.isPartial ? [] : records;
          }),
          child: Row(children: [
            const SizedBox(width: 12),
            SelectAllStateWidget(state: selectAllState),
            content,
          ]),
        );
      } else {
        cellContent = Row(children: [content]);
      }

      cellContent = item.backgroundColor == null ? cellContent : ColoredBox(color: item.backgroundColor!, child: cellContent);
      return Container(color: themeState.isDarkMode ? Colors.white.withValues(alpha: .1) : Colors.grey[200], child: cellContent);
    }).toList();
  }

  /// 设置高亮背景色等
  Widget _makeCell({required int index, required Widget child}) {
    final model = records[index];
    final pk = model.getPKValue().when<PT>(string: (value) => value as PT, num: (value) => value as PT);
    if (lastInsertId != null && (pk == lastInsertId) || (lastModifyId != null && pk == lastModifyId)) {
      // 更新或者创建后标注cell高亮
      return ColoredBox(
        color: highlightBackgroundColor,
        child: child,
      );
    }

    return child;
  }

  /// table body
  Widget _body(BuildContext context) {
    final leftColumns = widget.columns.where((item) => item.fixed && item.hidden != true);
    final rightColumns = widget.columns.where((item) => !item.fixed && item.hidden != true);
    final themeState = Provider.of<ThemeProvider>(context);

    return ScrollConfiguration(
      // TODO 解决浮动列滚动条显示 设置verticalScrollbarStyle无法影响浮动列
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: HorizontalDataTable(
        // verticalScrollbarStyle: ScrollbarStyle(
        //   isAlwaysShown: false,
        //   thickness: 0.1,
        //   thumbColor: Colors.transparent,
        // ),
        leftHandSideColumnWidth: fixedCellWidth(
          leftColumns.fold<double>(0, (sum, item) => sum + item.width) - 42,
        ),
        rightHandSideColumnWidth: fixedCellWidth(
          rightColumns.fold<double>(0, (sum, item) => sum + item.width) - fixedCellWidth(),
        ),
        isFixedHeader: true,
        leftHandSideColBackgroundColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .1) : Colors.white,
        rightHandSideColBackgroundColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .1) : Colors.white,
        // 表头
        headerWidgets: _headers(),
        // 左侧固定栏位
        leftSideItemBuilder: (context, index) {
          return _makeCell(
            index: index,
            child: TableBodyLeftCellWidget(
              rowHeight: widget.rowHeight,
              fixedCellWidth: fixedCellWidth(-16),
              fixedExtraWidth: fixedCellWidth(-42),
              columns: widget.columns.where((item) => item.hidden != true).toList(),
              dataService: widget.dataService,
              initialModel: widget.initialModel,
              records: records,
              index: index,
              checkedRecords: checkedRecords,
              update: update,
              updatePopup: () => rowActions(ActionType.update, index),
              deleteCall: () async => rowActions(ActionType.delete, index),
              showCheckbox: widget.dataService.delete != null && records[index].deletable(),
              showEdit: widget.useForm && widget.dataService.update != null,
              showDelete: widget.useForm && widget.dataService.update != null,
              setParentState: ({checkedRecords}) => setState(() {
                if (checkedRecords != null) this.checkedRecords = checkedRecords;
              }),
            ),
          );
        },
        // 右侧侧固定栏位
        rightSideItemBuilder: (context, index) {
          final model = records[index];
          return _makeCell(
            index: index,
            child: Row(
              children: rightColumns.map((item) {
                Widget contentWidget = TableCellRenderWidget(
                  columnItem: item,
                  model: model,
                  onChange: (value) async {
                    return update(model: model, index: index, column: item.column, value: value);
                  },
                );
                if (item.useCopy) {
                  contentWidget = DefaultTextStyle(
                    style: const TextStyle(color: Colors.blue),
                    child: makeCopy(context, item.copyContent ?? model.toMap()[item.column], contentWidget),
                  );
                } else if (item.onTap != null) {
                  contentWidget = DefaultTextStyle(
                    style: const TextStyle(color: Colors.blue),
                    child: contentWidget,
                  );
                }

                final content = RowCellWidget(
                  width: item.width,
                  height: widget.rowHeight,
                  content: contentWidget,
                  onTap: () => item.onTap?.call(model, item),
                );

                if (item.backgroundColor != null) {
                  return ColoredBox(color: item.backgroundColor!, child: content);
                }

                return content;
              }).toList(),
            ),
          );
        },
        itemCount: records.length,
        rowSeparatorWidget: const Divider(height: 1, thickness: 0.5),
        itemExtent: widget.rowHeight + 1,
      ),
    );
  }

  /// table footer
  Widget _footer(BuildContext context) {
    Widget box(Widget child) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 14),
          child: child,
        ),
      );
    }

    if (checkedRecords.isEmpty) {
      final List<Widget> operations = [
        if (widget.useForm && widget.dataService.insert != null)
          makeOutlinedButton(
            label: '创建',
            bgColor: Colors.blue,
            loading: formSubmitButtonLoading,
            icon: Icons.add_circle_outlined,
            onPressed: () => rowActions(ActionType.insert),
          ),
        const SizedBox(width: 12),
        if (fetchListParams.filterState)
          makeOutlinedButton(
            label: '清除筛选',
            bgColor: Colors.grey,
            onPressed: () async {
              // 重置筛选条件
              fetchListParams.clear();
              Provider.of<RestRequestListParamsChangedProvider>(context, listen: false).set(
                RestRequestListParamsEvent.clear,
              );

              setState(() {});
            },
          ),
      ];

      if (operations.length <= 1) {
        return emptyWidget;
      }

      return box(
        TableFooterWidget(
          total: total,
          limit: fetchListParams.limit,
          page: fetchListParams.page,
          onPressed: (page) => setState(() => fetchListParams.page = page),
          operations: operations,
        ),
      );
    }

    // 多选删除
    if (widget.dataService.delete == null) return emptyWidget;

    // 操作栏
    return box(
      Row(
        children: [
          Text('已选择 ${checkedRecords.length} 条'),
          const Spacer(),
          makeOutlinedButton(
            label: '删除',
            bgColor: Colors.redAccent,
            icon: Icons.delete,
            loading: deleteLoading,
            onPressed: () async {
              setState(() => deleteLoading = true);
              if (checkedRecords.isEmpty) return;
              delete(checkedRecords, multiple: true).whenComplete(() {
                if (!mounted) return;
                setState(() => deleteLoading = false);
              });
            },
          ),
          const SizedBox(width: 12),
          makeOutlinedButton(
            label: '取消',
            bgColor: Colors.grey,
            icon: Icons.cancel,
            onPressed: () async => setState(() => checkedRecords = []),
          ),
        ],
      ),
    );
  }
}
