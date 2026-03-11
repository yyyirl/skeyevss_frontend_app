import 'package:flutter/material.dart';

import '../../constants/style.dart';
import '../../utils/functions.dart';

class TableFooterWidget extends StatefulWidget {
  final int total;
  final int limit;
  final int page;
  final List<Widget>? operations;
  final Function(int page) onPressed;

  const TableFooterWidget({
    Key? key,
    required this.total,
    required this.limit,
    required this.onPressed,
    required this.page,
    this.operations,
  }) : super(key: key);

  @override
  State<TableFooterWidget> createState() => TableFooterWidgetState();
}

class TableFooterWidgetState extends State<TableFooterWidget> {
  @override
  Widget build(BuildContext context) {
    final totalPages = (widget.total / widget.limit).ceil();
    if (totalPages <= 1 && widget.operations == null) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.operations?.isNotEmpty == true) ...[...widget.operations!, const SizedBox(width: 12)],
        // 小于等于1 设置占位
        if (totalPages <= 1) const Expanded(child: SizedBox.shrink()),
        // 横向滚动 分页
        if (totalPages > 1)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(totalPages, (i) {
                  final page = i + 1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: buttonMinimumSizeSecondary,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        backgroundColor: widget.page == page ? Colors.blue : hexToColor('FFFFFF', opacity: 1),
                        foregroundColor: widget.page == page ? Colors.white : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: buttonBorderRadius,
                        ),
                        side: const BorderSide(color: Colors.transparent),
                      ),
                      onPressed: () => widget.onPressed(page),
                      child: Text('$page'),
                    ),
                  );
                }),
              ),
            ),
          ),
      ],
    );
  }
}
