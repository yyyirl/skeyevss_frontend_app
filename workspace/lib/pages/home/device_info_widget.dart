import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../repositories/modules/app/app_model.dart';
import '../../repositories/modules/device/device_model.dart';

/// 设备信息
class DeviceInfoWidget extends StatefulWidget {
  /// 设备信息数据统计
  final DeviceStatistics? data;

  const DeviceInfoWidget({
    super.key,
    required this.data,
  });

  @override
  State<DeviceInfoWidget> createState() => _DeviceInfoWidgetState();
}

class _DeviceInfoWidgetState extends State<DeviceInfoWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('设备信息', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            // 设备信息
            _countWidget('设备', widget.data?.deviceOnlineCount ?? 0, widget.data?.deviceOfflineCount ?? 0),
            // 通道信息
            _countWidget('通道', widget.data?.channelOnlineCount ?? 0, widget.data?.channelOfflineCount ?? 0),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(child: _pieChart()),
      ],
    );
  }

  Widget _pieChart() {
    final count = widget.data?.accessProtocolGroup.values.reduce((value, element) => value + element) ?? 0;
    List<PieChartSectionData> sections = [];
    if (count > 0) {
      final tmpSections = widget.data?.accessProtocolGroup.map((key, item) {
        final v = (item / count) * 100;
        return MapEntry(
          key,
          PieChartSectionData(
            color: key % 2 == 0 ? Colors.blue : Colors.orange,
            value: v,
            title: DeviceModel.accessProtocolExample(key),
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      });
      sections = tmpSections?.values.toList() ?? [];
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 60,
        sections: sections,
      ),
    );
  }

  Widget _countWidget(String title, int online, int offline) {
    final total = online + offline;
    return Expanded(
      child: Center(
        child: Column(
          children: [
            Stack(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 20,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[300]!),
                  ),
                ),
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: total <= 0 ? 0 : online / total,
                    strokeWidth: 20,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Text('在线数: $offline'),
            const SizedBox(height: 4),
            Text('离线数: $online'),
            const SizedBox(height: 4),
            Text('总$title数: $total', style: const TextStyle(color: Colors.blue)),
          ],
        ),
      ),
    );
  }
}
