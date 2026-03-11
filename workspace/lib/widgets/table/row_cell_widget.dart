import 'package:flutter/material.dart';

class RowCellWidget extends StatefulWidget {
  final double width;
  final double height;
  final Widget content;

  final Function()? onTap;

  const RowCellWidget({
    Key? key,
    required this.width,
    required this.height,
    required this.content,
    this.onTap,
  }) : super(key: key);

  @override
  State<RowCellWidget> createState() => RowCellWidgetState();
}

class RowCellWidgetState extends State<RowCellWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.fromLTRB(8, 0, 20, 0),
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => widget.onTap?.call(),
        child: widget.content,
      ),
    );
  }
}
