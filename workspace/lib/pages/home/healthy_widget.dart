import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../constants/base.dart';

enum HealthType {
  cpu,
  network,
  mem,
}

/// 系统服务信息统计
class HealthyStateWidget extends StatefulWidget {
  final double width;

  final String title;
  final HealthType type;

  final List<String> dates;
  final List<double> cpuHealth;
  final List<List<double>> networkHealth;
  final List<int> memHealth;

  const HealthyStateWidget.cpu({
    super.key,
    required this.cpuHealth,
    required this.dates,
    required this.width,
  })  : type = HealthType.cpu,
        title = 'CPU',
        networkHealth = const <List<double>>[],
        memHealth = const <int>[];

  const HealthyStateWidget.network({
    super.key,
    required this.networkHealth,
    required this.dates,
    required this.width,
  })  : type = HealthType.network,
        title = '网络',
        cpuHealth = const <double>[],
        memHealth = const <int>[];

  const HealthyStateWidget.mem({
    super.key,
    required this.memHealth,
    required this.dates,
    required this.width,
  })  : type = HealthType.mem,
        title = '内存',
        networkHealth = const <List<double>>[],
        cpuHealth = const <double>[];

  @override
  State<HealthyStateWidget> createState() => _HealthyStateWidgetState();
}

class _HealthyStateWidgetState extends State<HealthyStateWidget> {
  @override
  Widget build(BuildContext context) {
    final List<LineChartBarData> lineBarsData;
    switch (widget.type) {
      case HealthType.cpu:
        final spots = widget.cpuHealth.asMap().map((index, item) {
          return MapEntry(index, FlSpot(index.toDouble(), item));
        });
        lineBarsData = [
          LineChartBarData(
            spots: spots.values.toList(),
            isCurved: true,
            color: Colors.blue,
            barWidth: 2,
            belowBarData: BarAreaData(show: false),
            dotData: const FlDotData(show: false),
          ),
        ];
        break;

      case HealthType.network:
        final upRateSpots = widget.networkHealth.asMap().map((index, item) {
          return MapEntry(index, FlSpot(index.toDouble(), item[0]));
        });
        final downRateSpots = widget.networkHealth.asMap().map((index, item) {
          return MapEntry(index, FlSpot(index.toDouble(), item[1]));
        });
        lineBarsData = [
          LineChartBarData(
            spots: upRateSpots.values.toList(),
            isCurved: true,
            color: Colors.green,
            barWidth: 2,
            belowBarData: BarAreaData(show: false),
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: downRateSpots.values.toList(),
            isCurved: true,
            color: Colors.orange,
            barWidth: 2,
            belowBarData: BarAreaData(show: false),
            dotData: const FlDotData(show: false),
          ),
        ];
        break;

      case HealthType.mem:
        final spots = widget.memHealth.asMap().map((index, item) {
          return MapEntry(index, FlSpot(index.toDouble(), item.toDouble()));
        });
        lineBarsData = [
          LineChartBarData(
            spots: spots.values.toList(),
            isCurved: true,
            color: Colors.purple,
            barWidth: 2,
            belowBarData: BarAreaData(show: false),
            dotData: const FlDotData(show: false),
          ),
        ];
        break;
    }

    if (widget.dates.isEmpty) return emptyWidget;

    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: LineChart(
            LineChartData(
              lineBarsData: lineBarsData,
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.grey.shade300, width: 1),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                drawHorizontalLine: true,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.shade200,
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                // 底部X轴标题
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    interval: _calculateInterval(widget.dates.length),
                    getTitlesWidget: _getXTitleWidget,
                  ),
                ),
                // 左侧Y轴标题
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    interval: _getMaxY(widget.type) / 10,
                    getTitlesWidget: (value, meta) => _getYTitleWidget(value, meta, widget.type),
                  ),
                ),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              // 设置X轴范围
              minX: 0,
              maxX: widget.dates.length > 1 ? (widget.dates.length - 1).toDouble() : 1,
              // 设置Y轴范围
              minY: 0,
              maxY: _getMaxY(widget.type),
              // 添加网格线对齐
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  // tooltipBgColor: Colors.black.withOpacity(0.8),
                  // tooltipRoundedRadius: 8,
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((touchedSpot) {
                      String valueText;
                      switch (widget.type) {
                        case HealthType.cpu:
                          valueText = '${touchedSpot.y.toStringAsFixed(1)}%';
                          break;
                        case HealthType.network:
                          valueText = _formatNetworkValue(touchedSpot.y);
                          break;
                        case HealthType.mem:
                          valueText = _formatMemoryValue(touchedSpot.y.toInt());
                          break;
                      }
                      return LineTooltipItem(
                        '${widget.dates[touchedSpot.x.toInt()]}\n$valueText',
                        const TextStyle(color: Colors.white, fontSize: 12),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (widget.type == HealthType.network)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend('上行', Colors.green),
                const SizedBox(width: 16),
                _buildLegend('下行', Colors.orange),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildLegend(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  // 计算显示间隔的方法
  double _calculateInterval(int dataLength, {int maxLabels = 10}) {
    if (dataLength <= maxLabels) {
      return 1.0;
    }
    return (dataLength / maxLabels).ceil().toDouble();
  }

  // 获取X轴标题的方法
  Widget _getXTitleWidget(double value, TitleMeta meta) {
    final index = value.toInt();
    if (index < 0 || index >= widget.dates.length) {
      return const SizedBox.shrink();
    }

    // 获取显示间隔
    final interval = _calculateInterval(widget.dates.length, maxLabels: widget.width <= 600 ? 5 : 10);
    // 只有当索引是间隔的整数倍时才显示
    if (index % interval.toInt() != 0 && index != widget.dates.length - 1) {
      return const SizedBox.shrink();
    }

    String dateText = widget.dates[index];

    // 如果文本太长 截断或使用缩写
    if (dateText.length > 10) {
      dateText = '${dateText.substring(0, 8)}...';
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(dateText, style: const TextStyle(fontSize: 10, color: Colors.grey)),
    );
  }

  // 获取Y轴标题的方法
  Widget _getYTitleWidget(double value, TitleMeta meta, HealthType type) {
    // 动态计算Y轴间隔
    final maxY = _getMaxY(type);
    // 最多显示10个标签
    final interval = maxY / 10;
    // 只有当值接近间隔的整数倍时才显示
    if ((value % interval).abs() > interval * 0.1 && value != 0 && value != maxY) {
      return const SizedBox.shrink();
    }

    switch (type) {
      case HealthType.cpu:
        return Text(
          value.toStringAsFixed(value >= 10 ? 0 : 1),
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        );

      case HealthType.network:
        return Text(
          _formatNetworkValue(value),
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        );

      case HealthType.mem:
        return Text(
          _formatMemoryValue(value.toInt()),
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        );
    }
  }

  // 格式化网络值
  String _formatNetworkValue(double value) {
    if (value < 1024) {
      return '${value.toInt()}B';
    } else if (value < 1024 * 1024) {
      return '${(value / 1024).toStringAsFixed(1)}K';
    } else {
      return '${(value / (1024 * 1024)).toStringAsFixed(1)}M';
    }
  }

  // 格式化内存值
  String _formatMemoryValue(int value) {
    if (value < 1024) {
      return '${value}MB';
    }

    return '${(value / 1024).toStringAsFixed(1)}GB';
  }

  // 获取Y轴最大值
  double _getMaxY(HealthType type) {
    switch (type) {
      case HealthType.cpu:
        return 100;

      case HealthType.network:
        if (widget.networkHealth.isEmpty) return 1024;
        double maxValue = 0;
        for (var item in widget.networkHealth) {
          if (item[0] > maxValue) maxValue = item[0];
          if (item[1] > maxValue) maxValue = item[1];
        }
        return maxValue * 1.1;

      case HealthType.mem:
        return widget.memHealth.isEmpty ? 4096 : widget.memHealth.reduce((a, b) => a > b ? a : b).toDouble() * 1.1;
    }
  }
}
