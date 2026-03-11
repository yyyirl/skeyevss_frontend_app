import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../repositories/modules/app/app_event_bus.dart';
import '../../repositories/modules/app/app_provider.dart';
import '../../repositories/modules/department/department_provider.dart';
import '../../repositories/modules/department/department_rest.dart';
import '../../repositories/modules/setting/setting_cache.dart';
import '../../repositories/modules/setting/setting_rest.dart';
import '../../repositories/modules/user/user_cache.dart';
import '../../repositories/modules/user/user_provider.dart';
import '../../repositories/modules/user/user_rest.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';
import '../../utils/debounce.dart';
import '../../utils/ticker.dart';
import '../../widgets/hint_widget.dart';
import 'layout_footer.dart';
import 'layout_header.dart';

class LayoutMain extends StatefulWidget {
  final Widget child;

  const LayoutMain({
    required this.child,
    super.key,
  });

  @override
  State<LayoutMain> createState() => _LayoutMainState();
}

class _LayoutMainState extends State<LayoutMain> {
  late StreamSubscription _loginTimeoutSub;
  bool _logoutState = false;

  RouteConfig _currentRouteConfig = routes[RouteKey.login]!; // 当前路由
  String _currentRoute = ''; // 当前路由信息

  final String _fetchSettingDebounceKey = 'fetch-setting';
  late final _fetchTicker = Ticker(onTick: onTickCall);

  bool _isRefreshing = false;
  final RefreshController _refreshController = RefreshController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _currentRoute = GoRouterState.of(context).uri.toString();
    syncIndexWithRoute();
  }

  @override
  void initState() {
    super.initState();

    RouterManager().clearHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 定时获取
      onTickCall();
      _fetchTicker.start(intervalSeconds: 20);
    });

    // 监听登录超时事件 退出登录
    _loginTimeoutSub = appEventBus.onLoginTimeout.listen((event) {
      if (!mounted || _currentRoute == routes[RouteKey.serverHostSet]!.path) return;
      Debounce.instance.call(
        () {
          _logoutState = true;
          UserCache.instance.clearToken();
          context.go(routes[RouteKey.login]!.path);
        },
        ms: 500,
        key: _fetchSettingDebounceKey,
      );
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    // 清理定时器相关
    _fetchTicker.dispose();
    Debounce.instance.cancel(_fetchSettingDebounceKey);
    RouterManager().clearHistory();

    // 取消订阅
    _loginTimeoutSub.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    syncIndexWithRoute();
    final headerWidget = LayoutHeader(
      currentRouteConfig: _currentRouteConfig,
      isRefreshing: _isRefreshing,
      onRefreshRequested: onRefresh,
      context: context,
    );

    return Scaffold(
      appBar: context.watch<AppBarProvider>().visible ? (_currentRouteConfig.useHeaderBar ? headerWidget : null) : null,
      // appBar: _currentRouteConfig.useHeaderBar ? headerWidget : null,
      body: SafeArea(
        child: SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          enablePullUp: false,
          onRefresh: onRefresh,
          // physics: const ClampingScrollPhysics(), // 回弹效果
          physics: const BouncingScrollPhysics(),
          // 关闭回弹效果
          header: const ClassicHeader(
            refreshStyle: RefreshStyle.Follow,
            textStyle: TextStyle(color: Colors.blue),
            failedText: '刷新失败',
            completeText: '刷新完成',
            idleText: '下拉刷新',
            releaseText: '释放刷新',
          ),
          child: widget.child,
        ),
      ),
      bottomNavigationBar: _currentRouteConfig.useFooterBar ? LayoutFooter(currentRoute: _currentRouteConfig) : null,
    );
  }

  // 刷新
  Future<void> onRefresh() async {
    setState(() => _isRefreshing = true);
    await fetchSettingConfig();
    await fetchUserInfo();
    await fetchDepartmentTrees();
    _refreshController.refreshCompleted();
    // _refreshController.refreshFailed();

    Future.delayed(const Duration(seconds: 1), () => setState(() => _isRefreshing = false));
    Provider.of<RefreshChangedProvider>(context, listen: false).set();
  }

  // 设置菜单索引
  void syncIndexWithRoute() {
    setState(() {
      _currentRouteConfig = pickRouteWithPath(_currentRoute);
      if (_currentRouteConfig.index >= 0) RouterManager().clearHistory(_currentRouteConfig.path, true);
    });

    // 获取配置
    if (_currentRoute != routes[RouteKey.login]!.path && _currentRoute != routes[RouteKey.serverHostSet]!.path) {
      Debounce.instance.call(() => fetchSettingConfig(), ms: 1000, key: _fetchSettingDebounceKey);
    }
  }

  // 定时器回调
  void onTickCall() {
    if (_currentRoute == routes[RouteKey.serverHostSet]!.path) {
      return;
    }

    fetchUserInfo();
    fetchDepartmentTrees();
  }

  // 提示信息
  void showSafeSnackBar(String message) {
    if (_logoutState) return;
    hintWidget(mounted: mounted, context: context, message: message);
  }
}

/// 数据获取
extension _LayoutMainStateFetch on _LayoutMainState {
  // 获取配置
  Future<void> fetchSettingConfig() async {
    return SettingRest.fetchConfig().then((data) {
      if (data == null) return;
      SystemConfigCache.instance.set(data);
    }).catchError((e) {
      showSafeSnackBar(e.message);
    });
  }

  // 获取用户信息
  Future<void> fetchUserInfo() async {
    return UserRest.info().then((data) {
      if (data == null) return;
      // 更新用户状态
      Provider.of<UserProvider>(context, listen: false).set(data);
    }).catchError((e) {
      showSafeSnackBar(e.message);
    });
  }

  // 获取部门树
  Future<void> fetchDepartmentTrees() async {
    return DepartmentRest.trees().then((data) {
      // 更新部门树
      Provider.of<DepartmentProvider>(context, listen: false).setTree(data ?? []);
    }).catchError((e) {
      showSafeSnackBar(e.message);
    });
  }
}
