import 'package:flutter/material.dart';

import '../repositories/foundations/types/checked_all_state_type.dart';

/// 全选状态图标组件
///
/// 根据 [state] 显示不同图标：
/// - [SelectAllState.none] 空心方框
/// - [SelectAllState.partial] 减号方框
/// - [SelectAllState.all] 勾选方框
class SelectAllStateWidget extends StatelessWidget {
  final SelectAllState state;
  final Color? color;
  final double? size;

  const SelectAllStateWidget({
    super.key,
    required this.state,
    this.color,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    IconData iconData;
    switch (state) {
      case SelectAllState.none:
        iconData = Icons.check_box_outline_blank;
        break;
      case SelectAllState.partial:
        iconData = Icons.indeterminate_check_box;
        break;
      case SelectAllState.all:
        iconData = Icons.check_box;
        break;
    }

    return Icon(
      iconData,
      color: color ?? Theme.of(context).colorScheme.secondary,
      size: size ?? 24,
    );
  }
}
