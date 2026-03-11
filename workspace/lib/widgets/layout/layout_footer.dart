import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../constants/base.dart';
import '../../repositories/modules/theme/theme_provider.dart';
import '../../router/app_routes.dart';

class LayoutFooter extends StatelessWidget {
  final RouteConfig currentRoute;

  const LayoutFooter({
    required this.currentRoute,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeState = Provider.of<ThemeProvider>(context);

    return BottomNavigationBar(
      currentIndex: currentRoute.index,
      onTap: (index) => context.go(pickRouteWithIndex(index).path),
      // 选中颜色
      selectedItemColor: Colors.blue,
      // 未选中颜色
      unselectedItemColor: Colors.grey,
      // 显示选中标签
      showSelectedLabels: true,
      // 显示未选中标签
      showUnselectedLabels: true,
      // 固定样式
      type: BottomNavigationBarType.fixed,
      // 背景色
      backgroundColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .15) : Colors.white,
      // 阴影高度
      elevation: 8,
      items: routes.values.where((item) => item.useFooterBar).map(
        (item) {
          return BottomNavigationBarItem(
            icon: item.icon ?? emptyWidget,
            activeIcon: item.activeIcon,
            label: item.label,
          );
        },
      ).toList(),
    );
  }
}
