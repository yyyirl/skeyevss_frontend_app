import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../repositories/modules/app/app_cache.dart';
import '../repositories/modules/user/user_cache.dart';
import '../widgets/common_widget.dart';
import '../widgets/layout/layout_main.dart';
import 'app_routes.dart';

final goRouter = GoRouter(
  initialLocation: routes[RouteKey.login]!.path,

  /// 路由拦截器
  redirect: (context, state) async {
    final currentPath = state.uri.toString();
    // 设置服务ip
    if (!serverSetState() || currentPath == routes[RouteKey.serverHostSet]!.path) {
      return routes[RouteKey.serverHostSet]!.path;
    }

    // 检测登录状态
    final isLoggedIn = UserCache.instance.isUserLoggedIn();
    if (!isLoggedIn) {
      return currentPath != routes[RouteKey.login]!.path ? routes[RouteKey.login]!.path : null;
    }

    return isLoggedIn && currentPath == routes[RouteKey.login]!.path ? routes[RouteKey.home]!.path : null;
  },
  routes: [
    GoRoute(
      path: routes[RouteKey.login]!.path,
      pageBuilder: (context, state) {
        return MaterialPage(
          child: routes[RouteKey.login]!.widget!,
        );
      },
    ),
    // inner page
    ShellRoute(
      builder: (context, state, child) => buildWithProvider(LayoutMain(child: child)),
      routes: routes.values.where((item) => item.useHeaderBar).map(
        (item) {
          return GoRoute(
            path: item.path + (item.extParams ?? ''),
            pageBuilder: (context, state) => MaterialPage(child: item.widget ?? item.builder?.call(context, state) ?? Text('undefined page')),
          );
        },
      ).toList(),
    ),
  ],
);
