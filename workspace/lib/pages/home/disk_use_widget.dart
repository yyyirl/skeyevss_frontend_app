import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../constants/base.dart';
import '../../repositories/modules/app/app_model.dart';
import '../../utils/extensions.dart';

/// 磁盘使用情况
class DiskUsageWidget extends StatefulWidget {
  /// 容器宽度
  final double width;

  /// data
  final List<DiskUsageItem>? data;

  const DiskUsageWidget({super.key, required this.width, required this.data});

  @override
  State<DiskUsageWidget> createState() => _DiskUsageWidgetState();
}

class _DiskUsageWidgetState extends State<DiskUsageWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('磁盘使用统计', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        Expanded(child: widget.data == null || widget.data!.isEmpty ? emptyWidget : _chart()),
      ],
    );
  }

  Widget _chart() {
    final data = widget.data ?? [];
    if (data.isEmpty) return emptyWidget;

    final xLabels = <double, String>{};
    for (var i = 0; i < data.length; i++) {
      final label = data[i].device.split('/').last;
      xLabels[i.toDouble()] = label;
    }

    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.brown,
      Colors.cyan,
      Colors.indigo,
    ];

    final barGroups = <BarChartGroupData>[];
    for (var i = 0; i < data.length; i++) {
      final item = data[i];
      final mainColor = colors[i % colors.length];

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              fromY: 0,
              toY: item.usedPercent,
              color: mainColor,
              width: 40,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            // BarChartRodData(
            //   fromY: item.usedPercent,
            //   toY: 100,
            //   color: Colors.grey.shade300,
            //   width: 40,
            //   borderRadius: const BorderRadius.only(
            //     bottomLeft: Radius.circular(4),
            //     bottomRight: Radius.circular(4),
            //   ),
            // ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        barGroups: barGroups,
        maxY: 100,
        minY: 0,
        groupsSpace: 20,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.grey.shade200,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              getTitlesWidget: (value, meta) {
                if (!xLabels.containsKey(value)) return Container();

                final text = xLabels[value]!;
                return RotatedBox(
                  quarterTurns: 1,
                  child: Text(
                    text,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
              interval: data.length > 5 ? 2 : 1,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: data.length > 8 ? 20 : 10,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        alignment: BarChartAlignment.center,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final item = data[group.x.toInt()];
              return BarTooltipItem(
                '${item.usedPercent.toStringAsFixed(1)}%\n'
                '已用: ${item.usedBytes.formatBytes()}\n'
                '总量: ${item.totalBytes.formatBytes()}',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
