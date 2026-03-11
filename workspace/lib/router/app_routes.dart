import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../pages/devices/channels_page.dart';
import '../pages/devices/devices_page.dart';
import '../pages/home/home_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/profile/server_host_page.dart';
import '../pages/profile/setting_main_page.dart';
import '../pages/signin/login_page.dart';
import '../pages/video_preview/channel_page.dart';
import '../pages/video_preview/device_page.dart';
import '../widgets/video/stream_play.dart';

enum RouteKey {
  home,
  login,
  profile,
  setting,
  videoPreview,
  videoPreviewChannel,
  streamPlay,
  devices,
  channels,
  serverHostSet,
}

class RouteConfig {
  final String? extParams;
  final String path;
  final String label;

  final int index;

  final bool useFooterBar;
  final bool useHeaderBar;
  final bool useGoback;
  final bool useRefresh;
  final bool useSetting;

  final Widget? widget;
  final Widget Function(BuildContext context, GoRouterState state)? builder;
  final Widget? icon;
  final Widget? activeIcon;

  const RouteConfig({
    required this.label,
    required this.path,
    required this.widget,
    this.useHeaderBar = true,
    this.builder,
    this.useFooterBar = true,
    this.useGoback = true,
    this.useRefresh = true,
    this.index = -1,
    this.icon,
    this.extParams,
    this.activeIcon,
    this.useSetting = true,
  });

  const RouteConfig.b({
    required this.label,
    required this.path,
    required this.builder,
    this.useHeaderBar = true,
    this.widget,
    this.useFooterBar = true,
    this.useGoback = true,
    this.useRefresh = true,
    this.index = -1,
    this.icon,
    this.extParams,
    this.activeIcon,
    this.useSetting = true,
  });
}

final Map<RouteKey, RouteConfig> routes = {
  RouteKey.login: const RouteConfig(
    path: '/login',
    label: '登录',
    widget: LoginPage(),
    useFooterBar: false,
    useHeaderBar: false,
    useGoback: false,
  ),
  RouteKey.home: const RouteConfig(
    path: '/',
    index: 0,
    label: '首页',
    widget: HomePage(),
    icon: Icon(Icons.home_outlined),
    activeIcon: Icon(Icons.home),
    useGoback: false,
    useRefresh: false,
    useSetting: false,
  ),
  RouteKey.videoPreview: const RouteConfig(
    path: '/video-preview',
    index: 1,
    label: '视频调阅',
    widget: DevicePage(),
    icon: Icon(Icons.video_collection),
    activeIcon: Icon(Icons.video_collection_outlined),
    useGoback: false,
  ),
  RouteKey.devices: const RouteConfig(
    path: '/devices',
    index: 2,
    label: '设备管理',
    widget: DevicesPage(),
    icon: Icon(Icons.emergency_recording),
    activeIcon: Icon(Icons.emergency_recording_outlined),
    useGoback: false,
  ),
  RouteKey.channels: RouteConfig.b(
    extParams: '/:deviceUniqueId',
    path: '/channels',
    label: '',
    useFooterBar: false,
    useRefresh: false,
    builder: (context, state) => ChannelsPage(deviceUniqueId: state.pathParameters['deviceUniqueId']!),
  ),
  RouteKey.profile: const RouteConfig(
    path: '/profile',
    index: 3,
    label: '系统信息',
    widget: ProfilePage(),
    icon: Icon(Icons.info_outline),
    activeIcon: Icon(Icons.info),
    useGoback: false,
  ),
  RouteKey.setting: RouteConfig(
    path: '/setting',
    label: '设置',
    widget: SettingMainPage(),
    useFooterBar: false,
  ),
  RouteKey.serverHostSet: RouteConfig(
    path: '/server-host',
    label: '服务器ip设置',
    widget: ServerHostPage(),
    useFooterBar: false,
    useGoback: false,
    useRefresh: false,
    useSetting: false,
  ),
  RouteKey.videoPreviewChannel: RouteConfig.b(
    extParams: '/:deviceUniqueId',
    path: '/video-preview-channels',
    label: '',
    builder: (context, state) => ChannelPage(deviceUniqueId: state.pathParameters['deviceUniqueId']!),
    useFooterBar: false,
    useRefresh: false,
  ),
  RouteKey.streamPlay: RouteConfig.b(
    extParams: '/:deviceUniqueId/:channelUniqueId',
    path: '/stream-play',
    label: '',
    builder: (context, state) => StreamPlayWidget(
      channelUniqueId: state.pathParameters['channelUniqueId']!,
      deviceUniqueId: state.pathParameters['deviceUniqueId']!,
    ),
    useFooterBar: false,
    useRefresh: false,
  ),
};

RouteConfig pickRouteWithPath(String path) {
  return routes.values.firstWhere(
    (item) => item.path == path || (item.extParams != null && path.indexOf(item.path) == 0),
    orElse: () => routes[RouteKey.login]!,
  );
  // return routes.values.where((item) => item.path == path).first;
}

RouteConfig pickRouteWithIndex(int index) {
  return routes.values.firstWhere(
    (item) => item.index == index,
    orElse: () => routes[RouteKey.login]!,
  );
}
