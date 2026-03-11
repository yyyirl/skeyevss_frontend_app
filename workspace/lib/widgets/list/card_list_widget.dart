import 'package:flutter/material.dart';
import 'package:flutter_cards_reel/sliver_cards_reel.dart';

import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../common_widget.dart';
import '../hint_widget.dart';

class CardListWidget<T> extends StatefulWidget {
  /// 卡片item高度
  final double itemHeight;

  /// 每页显示条数
  final int pageSize;

  /// 列表获取接口
  final ListFetcher<T> fetchList;

  /// 卡片标题显示范围
  final double itemHeaderExtent;

  /// 卡片圆角
  final BorderRadius borderRadius;

  /// item render
  final Widget Function(T item, int index) itemRender;

  /// simple
  final bool simple;

  const CardListWidget({
    super.key,
    required this.itemHeight,
    required this.fetchList,
    required this.itemRender,
    this.borderRadius = const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
    this.pageSize = 10,
    this.simple = false,
    this.itemHeaderExtent = 200,
  });

  @override
  CardListWidgetState<T> createState() => CardListWidgetState<T>();
}

class CardListWidgetState<T> extends State<CardListWidget<T>> {
  /// 滚动条
  final ScrollController _scrollController = ScrollController();

  /// 列表
  List<T> records = [];

  /// 总条数
  int total = 0;

  /// page
  int page = 0;

  /// 加载状态
  bool loading = false;

  @override
  void initState() {
    super.initState();
    // 初始加载数据
    fetchList();

    // 监听滚动事件，实现滚动到底部加载更多
    _scrollController.addListener(scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final delegate = SliverChildBuilderDelegate(
      (context, index) {
        return Padding(
          padding: const EdgeInsets.all(10),
          child: SizedBox(
            height: widget.itemHeight,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: widget.borderRadius,
              child: widget.itemRender(records[index], index),
            ),
          ),
        );
      },
      childCount: records.length,
    );

    return Column(
      children: [
        if (records.isEmpty) ...[
          const Spacer(),
          makeEmpty(),
          const Spacer(),
        ] else ...[
          Expanded(
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                if (widget.simple) SliverList(delegate: delegate),
                if (!widget.simple)
                  SliverCardsReel(
                    itemExtent: widget.itemHeight,
                    itemHeaderExtent: widget.itemHeaderExtent,
                    delegate: delegate,
                  ),
              ],
            ),
          ),
          if (loading) makeLoading(Colors.blue.shade300),
          if (records.isNotEmpty && records.length >= total) makeCompletionFooter(),
        ]
      ],
    );
  }

  // 滚动监听
  void scrollListener() {
    if (loading || total <= widget.pageSize) return;

    final currentScroll = _scrollController.position.pixels;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll.isInfinite || currentScroll.isInfinite) {
      return;
    }

    if (!maxScroll.isInfinite && !currentScroll.isInfinite && currentScroll + widget.itemHeight >= maxScroll && !loading) {
      fetchList();
    }
  }

  /// 获取列表
  Future<void> fetchList({RestRequestListParams? requestParams, bool clear = false}) async {
    if (loading || (records.isNotEmpty && records.length >= total && !clear)) return;

    if (total > 0 && page * widget.pageSize >= total && !clear) return;

    if (clear) {
      records = [];
      page == 0;
    }

    page += 1;
    loading = true;
    _setState();

    // 请求参数
    RestRequestListParams params = RestRequestListParams(
      limit: widget.pageSize,
      page: page,
    );
    if (requestParams != null) {
      params = requestParams;
    }

    widget.fetchList(params).then((data) {
      records = [...records, ...(data?.list ?? [])];
      total = data?.count ?? 0;
      _setState();
    }).catchError((err) {
      hint('获取失败 ${err.message}', MessageType.error);
    }).whenComplete(() {
      Future.delayed(const Duration(seconds: 1), () {
        loading = false;
        _setState();
      });
    });
  }

  void _setState() {
    if (!mounted) return;

    setState(() {});
  }

  void hint(String message, MessageType type) {
    xMessage(context, message: message, type: type);
  }
}
