import 'dart:io';

import 'package:flutter/material.dart';

import '../repositories/foundations/types/option_type.dart';
import 'style.dart';

const langCN = Locale('zh', 'CN');
const langUS = Locale('en', 'US');

final bool isDesktop = Platform.isMacOS || Platform.isWindows || Platform.isLinux; // 是否是桌面端

final bool isPhone = Platform.isAndroid || Platform.isIOS; // 是否是手机端

final bool isWeb = !Platform.isWindows && !Platform.isMacOS && !Platform.isLinux && !Platform.isAndroid && !Platform.isIOS; // 是否是网页端

const Widget emptyWidget = SizedBox.shrink();

const Widget loadingWidget = Center(child: CircularProgressIndicator());

final Widget inputLoadingWidget = Positioned(
  right: 0,
  top: 0,
  bottom: 0,
  child: Center(
    child: Transform.scale(
      scale: 0.5,
      child: const SizedBox(
        child: CircularProgressIndicator(
          strokeWidth: 5,
          valueColor: AlwaysStoppedAnimation(loadingBackgroundColor),
        ),
      ),
    ),
  ),
);

const videoPlayerSevId = 'videoPlayer';

final List<OptionItem<int>> stateOptions = [const OptionItem<int>('已启用', 1), const OptionItem<int>('禁用', 0)];

final Widget dragBar = Container(
  width: 40,
  alignment: Alignment.center,
  child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2))),
);

final imageExtensions = ['png', 'jpg', 'jpeg'];

/// 刷新注册
Map<String, VoidCallback> onAppBarRefresher = {};
