import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../repositories/modules/app/app_model.dart';
import '../../repositories/modules/app/app_rest.dart';
import '../../repositories/modules/theme/theme_provider.dart';
import '../../utils/extensions.dart';
import 'device_info_widget.dart';
import 'disk_use_widget.dart';
import 'healthy_widget.dart';
import 'media_server_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// 获取分组
  Timer? _fetchTimer;

  /// 系统监控信息
  SystemSnapshot? systemSnapshot;

  /// 卡片间距
  final double cardPadding = 20.0;

  /// 卡片宽度
  double get cardWidth {
    final screenWidth = MediaQuery.of(context).size.width;
    final double maxWidth = 500;
    // 两列
    if (screenWidth >= maxWidth * 2 + cardPadding * 4) {
      return maxWidth;
    }

    // 单列
    return screenWidth * 0.7 <= maxWidth ? maxWidth : screenWidth * 0.7;
  }

  @override
  void initState() {
    super.initState();

    fetchSystemSnapshotData();
  }

  @override
  void dispose() {
    _fetchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> dates = [];
    final List<double> cpuHealth = [];
    final List<List<double>> networkHealth = [];
    final List<int> memHealth = [];
    for (var i = 0; i < (systemSnapshot?.hardware.length ?? 0); i++) {
      final item = systemSnapshot!.hardware[i];
      dates.add(item.timestamp.toTimeString());
      cpuHealth.add(item.cpu);
      networkHealth.add([8 * item.network.upRate, 8 * item.network.downRate]);
      memHealth.add(item.mem.used);
    }

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040), // 最大宽度限制
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          runAlignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.start,
          runSpacing: cardPadding,
          // 垂直间距
          children: [
            // 设备信息
            _cardItem(DeviceInfoWidget(data: systemSnapshot?.deviceStatistics)),
            // cpu
            _cardItem(HealthyStateWidget.cpu(cpuHealth: cpuHealth, dates: dates, width: cardWidth)),
            // 流媒体服务
            _cardItem(MediaServerWidget(width: cardWidth)),
            // 网络
            _cardItem(HealthyStateWidget.network(networkHealth: networkHealth, dates: dates, width: cardWidth)),
            // 内存
            _cardItem(HealthyStateWidget.mem(memHealth: memHealth, dates: dates, width: cardWidth)),
            // 磁盘使用
            _cardItem(HealthyStateWidget.mem(memHealth: memHealth, dates: dates, width: cardWidth)),
            // 磁盘使用情况
            _cardItem(DiskUsageWidget(width: cardWidth, data: systemSnapshot?.diskUsage)),
          ],
        ),
      ),
    );
  }

  /// 卡片容器
  Widget _cardItem(Widget content) {
    final themeState = Provider.of<ThemeProvider>(context);
    return Padding(
      padding: EdgeInsets.all(cardPadding),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Container(
          width: cardWidth,
          height: 500,
          decoration: BoxDecoration(
            color: themeState.isDarkMode ? Colors.white.withValues(alpha: .1) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
          ),
          child: Padding(padding: const EdgeInsets.all(16.0), child: content),
        ),
      ),
    );
  }

  /// 获取系统监控信息
  void fetchSystemSnapshotData() {
    _fetchTimer?.cancel();
    AppRest.systemSnapshot().then((data) {
      systemSnapshot = data;
      _setState();
    }).catchError((err) {
      debugPrint('数据获取失败 ${err.message}');
    }).whenComplete(() {
      _fetchTimer = Timer(const Duration(seconds: 3), fetchSystemSnapshotData);
    });
  }

  void _setState() {
    if (!mounted) return;
    setState(() {});
  }
}
