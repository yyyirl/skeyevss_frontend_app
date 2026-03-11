import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../repositories/modules/theme/theme_provider.dart';
import '../../repositories/modules/user/user_cache.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';
import '../../widgets/list_item_tile_border_widget.dart';

class SettingMainPage extends StatelessWidget {
  final iconSizedBoxWidth = const SizedBox(width: 20);
  final fontSize = const TextStyle(fontSize: 16);
  final linePadding = const EdgeInsets.only(left: 16.0, right: 16.0);

  @override
  Widget build(BuildContext context) {
    final themeState = Provider.of<ThemeProvider>(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListItemTileBorderWidget(
                  title: '服务器ip设置',
                  icon: Icons.eighteen_up_rating_outlined,
                  onTap: () {
                    RouterManager().go(context, routes[RouteKey.serverHostSet]!.path);
                  },
                ),
                ListItemTileBorderWidget(
                  title: themeState.isDarkMode ? '设置为浅色主题' : '设置深色主题',
                  icon: themeState.isDarkMode ? Icons.sunny : Icons.dark_mode,
                  onTap: () {
                    themeState.toggle(!themeState.isDarkMode);
                  },
                ),
                ListItemTileBorderWidget(
                  title: '退出登录',
                  icon: Icons.logout,
                  onTap: () {
                    UserCache.instance.clearToken();
                    context.go(routes[RouteKey.login]!.path);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
