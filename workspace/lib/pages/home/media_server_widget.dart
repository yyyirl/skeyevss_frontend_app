import 'dart:async';
import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../constants/base.dart';
import '../../repositories/foundations/model/form_model.dart';
import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../../repositories/modules/media_server/media_server_model.dart';
import '../../repositories/modules/media_server/media_server_rest.dart';
import '../../widgets/hint_widget.dart';
import '../../widgets/select_widget.dart';

/// 设备信息
class MediaServerWidget extends StatefulWidget {
  /// 容器宽度
  final double width;

  const MediaServerWidget({super.key, required this.width});

  @override
  State<MediaServerWidget> createState() => _MediaServerWidgetState();
}

class _MediaServerWidgetState extends State<MediaServerWidget> {
  /// 获取分组
  Timer? _groupTimer;

  /// 媒体服务列表获取状态
  bool loading = true;

  /// 媒体服务列表
  List<MediaServerModel> records = [];

  /// 选中的媒体服务id
  int mediaServerId = 0;

  /// ms groups
  List<MSGroupRecordModel>? groups;

  @override
  void initState() {
    super.initState();

    MediaServerRest.list(RestRequestListParams(all: true)).then((data) {
      records = data?.list ?? [];
      if (records.isNotEmpty) mediaServerId = records[0].id;

      _setState();
      _fetchMSGroup();
    }).catchError((err) {
      _hint('媒体服务列表获取失败');
    }).whenComplete(() {
      loading = false;
      _setState();
    });
  }

  @override
  void dispose() {
    _groupTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('媒体服务', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        if (loading) const Expanded(child: loadingWidget),
        if (!loading) ...[
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: 220,
              child: SelectWidget<int>(
                config: FormItem.s(
                  optionParams: OptionParams(
                    options: records.map((item) {
                      return OptionItemModel(
                        label: item.name,
                        value: item.id,
                      );
                    }).toList(),
                  ),
                  value: mediaServerId,
                  setValue: (v) {
                    mediaServerId = v;
                    _setState();
                    _fetchMSGroup();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(child: _chart()),
        ],
      ],
    );
  }

  void _fetchMSGroup() async {
    if (!mounted) return;

    _groupTimer?.cancel();
    groups = [];
    try {
      groups = await MediaServerRest.groups(mediaServerId);
    } catch (err) {
      debugPrint('$err');
    } finally {
      _setState();
      _groupTimer = Timer(const Duration(seconds: 2), _fetchMSGroup);
    }
  }

  Widget _chart() {
    double input = 0;
    double output = 0;
    groups?.forEach((item) {
      if (item.pub != null && (item.pub?.sessionId != null && item.pub!.sessionId.isNotEmpty)) {
        input += 1;
      }

      if (item.pull != null && (item.pull?.sessionId != null && item.pull!.sessionId.isNotEmpty)) {
        input += 1;
      }

      if (item.subs.isNotEmpty) {
        output += item.subs.length;
      }

      if (item.pushs.isNotEmpty) {
        output += item.pushs.length;
      }
    });

    return BarChart(
      BarChartData(
        // X轴数据
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: input,
                color: Colors.blue,
                width: widget.width / 2 - 80,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: output,
                color: Colors.orange,
                width: widget.width / 2 - 80,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ],

        maxY: 5 + max(input, output),
        minY: 0,
        // 网格配置
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.shade100,
              strokeWidth: 1,
            );
          },
        ),
        // 边框配置
        borderData: FlBorderData(
          show: true,
          border: Border.all(
            color: Colors.grey.shade100,
            width: 1,
          ),
        ),

        // 标题配置
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                const data = ['输入', '输出'];
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    data[value.toInt()],
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 5,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),

        alignment: BarChartAlignment.center,
        groupsSpace: 20,
        // 背景条
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            // tooltipBgColor: Colors.blue.withOpacity(0.8),
            // tooltipRoundedRadius: 8,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()}',
                const TextStyle(color: Colors.white),
              );
            },
          ),
        ),
      ),
    );
  }

  void _setState() {
    if (!mounted) return;

    setState(() {});
  }

  /// 消息提示
  void _hint(String message, {MessageType type = MessageType.warning}) {
    xMessage(context, message: message, type: type);
  }
}
