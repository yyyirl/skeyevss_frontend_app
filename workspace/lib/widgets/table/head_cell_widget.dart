import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/base.dart';
import '../../repositories/foundations/model/table_model.dart';
import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/foundations/rest/rest_provider.dart';
import '../../repositories/foundations/types/sort_type.dart';
import '../search_overlay_box_widget.dart';

class HeaderCellWidget extends StatefulWidget {
  /// 字段索引
  final int index;

  /// 当前排序值
  final String? sortColumn;

  /// 字段model
  final ColumnItemModel columnItemModel;

  /// cell height
  final double height;

  /// 排序回调
  final Function(String sortColumn, SortType sortType) onSort;

  /// 搜索回调
  final Function(String searchColumn, String value) onSearch;

  /// 列表筛选参数
  final RestRequestListParams fetchListParams;

  const HeaderCellWidget({
    super.key,
    required this.index,
    required this.columnItemModel,
    required this.height,
    required this.onSort,
    required this.sortColumn,
    required this.onSearch,
    required this.fetchListParams,
  });

  @override
  State<HeaderCellWidget> createState() => HeaderCellWidgetState();
}

class HeaderCellWidgetState extends State<HeaderCellWidget> {
  /// 筛选参数变化
  late RestRequestListParamsChangedProvider requestListParamsChangedProvider;

  /// 排序值
  late SortType sortType;

  /// 搜索关键词
  late String keyword;

  /// 搜索激活状态
  bool searchState = false;

  /// 定位搜索图标的 GlobalKey
  final GlobalKey _searchIconKey = GlobalKey();

  /// 搜索浮层
  late final searchOverlay = SearchOverlayBoxWidget(
    context: context,
    boxWidth: 200,
    widgetKey: _searchIconKey,
    column: widget.columnItemModel.column,
    onSearch: (value) {
      if (!mounted) return;
      setState(() => keyword = value.trim());
      widget.onSearch(widget.columnItemModel.column, value);
    },
    onClose: () {
      if (!mounted || !searchState) return;
      setState(() => searchState = false);
    },
  );

  /// 排序图标
  IconData get sortIconData {
    if (widget.columnItemModel.column != widget.sortColumn) return Icons.sort;
    if (sortType.isAsc) return Icons.arrow_upward;
    if (sortType.isDesc) return Icons.arrow_downward;
    return Icons.sort;
  }

  @override
  void initState() {
    super.initState();
    sortType = widget.columnItemModel.column == widget.sortColumn ? SortType.desc : SortType.def;
    keyword = '';

    requestListParamsChangedProvider = Provider.of<RestRequestListParamsChangedProvider>(context, listen: false);
    requestListParamsChangedProvider.addListener(onFilter);
  }

  @override
  void dispose() {
    searchState = false;
    if (mounted) searchOverlay.close();

    requestListParamsChangedProvider.removeListener(onFilter);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.columnItemModel.width,
      height: widget.height,
      padding: widget.index == 0 ? const EdgeInsets.only(left: 4) : const EdgeInsets.only(left: 8),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text(
            widget.columnItemModel.label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 4),
          if (widget.columnItemModel.useSort == true) ...[sort()],
          if (widget.columnItemModel.useSearch == true) search(),
        ],
      ),
    );
  }

  /// 排序图标
  Widget sort() {
    if (widget.columnItemModel.useSort != true) {
      return emptyWidget;
    }

    final activate = widget.columnItemModel.column == widget.sortColumn;
    return GestureDetector(
      onTap: () {
        setState(() => sortType = !activate ? SortType.asc : sortType.toggle());
        widget.onSort(widget.columnItemModel.column, sortType);
      },
      child: Tooltip(
        message: sortType.isDef ? '排序' : (sortType.isDesc ? '倒序' : '正序'),
        child: Icon(
          sortIconData,
          size: 16,
          color: activate && !sortType.isDef ? Colors.blue : null,
        ),
      ),
    );
  }

  /// 搜索图标
  Widget search() {
    if (widget.columnItemModel.useSearch != true) {
      return emptyWidget;
    }

    return GestureDetector(
      onTap: () {
        if (!mounted) return;

        final state = !searchState;
        state ? searchOverlay.open(keyword) : searchOverlay.close();
        setState(() => searchState = state);
      },
      child: Tooltip(
        message: '搜索',
        child: Padding(
          padding: const EdgeInsetsGeometry.all(4),
          child: Icon(Icons.search, size: 20, key: _searchIconKey, color: searchState || keyword != '' ? Colors.blue : null),
        ),
      ),
    );
  }

  /// 筛选监听
  void onFilter() {
    if (widget.columnItemModel.useSearch == true && context.read<RestRequestListParamsChangedProvider>().isClear) {
      setState(() {
        searchState = false;
        keyword = '';
      });

      // 检测搜索
      // bool isSet = false;
      // for (var item in widget.fetchListParams.conditions) {
      //   if (widget.columnItemModel.column != item.column && item.operator != XOperator.like) continue;
      //   isSet = true;
      // }
      //
      // if (!isSet && mounted) {
      //   setState(() {
      //     searchState = false;
      //     keyword = '';
      //   });
      // }
    }
  }
}
