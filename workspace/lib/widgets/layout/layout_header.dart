import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/base.dart';
import '../../repositories/modules/app/app_provider.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';
import '../../utils/functions.dart';

class LayoutHeader extends StatefulWidget implements PreferredSizeWidget {
  final RouteConfig currentRouteConfig;
  final bool isRefreshing;
  final VoidCallback onRefreshRequested;
  final BuildContext context;

  const LayoutHeader({
    super.key,
    required this.currentRouteConfig,
    required this.isRefreshing,
    required this.onRefreshRequested,
    required this.context,
  });

  @override
  State<LayoutHeader> createState() => _LayoutHeaderState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _LayoutHeaderState extends State<LayoutHeader> {
  @override
  Widget build(BuildContext context) {
    final goback = IconButton(
      icon: const Icon(Icons.arrow_back_ios_new),
      onPressed: () {
        // 初始化appbar
        Provider.of<AppBarProvider>(context, listen: false).setRightWidgets([]);
        Provider.of<AppBarProvider>(context, listen: false).setVisible(true);
        setImmersiveMode(true);
        // 恢复竖屏
        switchScreenDirection(false);
        RouterManager().pop(context);
      },
    );

    final title = widget.currentRouteConfig.label == '' ? context.read<AppBarProvider>().title : widget.currentRouteConfig.label;
    final rightWidgets = Provider.of<AppBarProvider>(context).rightWidgets;
    return AppBar(
      backgroundColor: Colors.blue,
      elevation: 4.0,
      centerTitle: true,
      title: Text(title),
      foregroundColor: Colors.white,
      leading: widget.currentRouteConfig.useGoback ? goback : null,
      actions: [
        if (isDesktop && widget.currentRouteConfig.useRefresh)
          IconButton(
            icon: widget.isRefreshing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh),
            onPressed: () {
              if (widget.isRefreshing) return;

              // 自定义刷新
              if (onAppBarRefresher.isNotEmpty) {
                onAppBarRefresher.forEach((key, value) => value());
                return;
              }

              widget.onRefreshRequested();
            },
            tooltip: '刷新',
          ),
        if (widget.currentRouteConfig.useRefresh)
          IconButton(
            tooltip: '系统设置',
            icon: const Icon(Icons.settings),
            onPressed: () {
              RouterManager().go(context, routes[RouteKey.setting]!.path);
            },
          ),
        if (rightWidgets.isNotEmpty) ...rightWidgets,
      ],
    );
  }
}
