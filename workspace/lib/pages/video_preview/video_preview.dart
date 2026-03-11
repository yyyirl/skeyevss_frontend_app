import 'dart:ui';

import 'package:dart_helper_utils/dart_helper_utils.dart';
import 'package:flutter/material.dart';

import '../../repositories/foundations/model/base_model.dart';
import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/foundations/sse/sse.dart';
import '../../repositories/modules/app/app_model.dart';
import '../../utils/extensions.dart';
import '../../widgets/list/card_list_widget.dart';

abstract class VideoPreviewPage<T extends XModel> extends StatefulWidget {
  final String? deviceUniqueId;
  final String sseEventType;
  final int deviceType;

  const VideoPreviewPage({
    super.key,
    this.deviceUniqueId,
    required this.sseEventType,
    required this.deviceType,
  });
}

/// 在线状态页面状态基类
abstract class VideoPreviewPageState<T extends XModel, P extends VideoPreviewPage<T>> extends State<P> {
  /// 卡片宽度
  double get cardWidth {
    final screenWidth = MediaQuery.of(context).size.width;
    const double maxWidth = 500;
    return screenWidth <= maxWidth - 50 ? screenWidth - 50 : maxWidth;
  }

  /// SSE 客户端
  late final EventSource sseClient;

  /// 在线状态映射
  Map<String, int>? onlineState;

  /// 圆角半径
  BorderRadius get borderRadius {
    return const BorderRadius.only(
      topLeft: Radius.circular(20),
      topRight: Radius.circular(20),
      bottomLeft: Radius.circular(20),
      bottomRight: Radius.circular(20),
    );
  }

  /// 获取 SSE 事件路径
  String get sseEventPath => '/events?type=${widget.sseEventType}&deviceType=${widget.deviceType}';

  /// 获取列表数据
  Future<RestResponseListModel<T>?> fetchList(RestRequestListParams params);

  /// 请求参数
  RestRequestListParams fetchParams = RestRequestListParams();

  /// initState
  bool fetchInitState = false;

  /// 构建列表项
  Widget buildListItem(T item, int index);

  /// card key
  final GlobalKey<CardListWidgetState<T>> cardGlobalKey = GlobalKey();

  /// 处理 SSE 事件数据
  void handleSSEData(ServerSentEvent event) {
    try {
      onlineState = {};
      final res = convertToMap<String, dynamic>(event.data);
      final data = res['data'];
      if (data is Map) {
        data.forEach((key, value) {
          if (value is int) {
            onlineState![key.toString()] = value;
          }
        });
      }
      if (mounted) setState(() {});
    } catch (err) {
      debugPrint('解析 SSE 数据错误: $err');
    }
  }

  @override
  void initState() {
    super.initState();
    // 初始化 SSE 客户端
    sseClient = SSE().client(sseEventPath);
    // 订阅设备在线状态
    sseClient.events.listen(handleSSEData);
  }

  @override
  void dispose() {
    // 关闭订阅
    sseClient.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: CardListWidget<T>(
        key: cardGlobalKey,
        itemHeight: 300,
        simple: true,
        fetchList: (params) {
          if (widget.deviceUniqueId != null && !params.fetchInitState) {
            params.conditions = [ConditionItemModel.S('deviceUniqueId', widget.deviceUniqueId!)];
          }

          fetchParams = params;
          return fetchList(params);
        },
        borderRadius: borderRadius,
        itemRender: buildListItem,
      ),
    );
  }

  /// 图片地址
  String imageUrl(String url) {
    return '${Config.fileUrl.replaceSuffix('/', '')}/${url.replacePrefix(Config.fileUrl, '').replacePrefix('/', '')}';
  }
}

/// 在线状态卡片组件
class VideoPreviewCard extends StatelessWidget {
  final String deviceUniqueId;
  final Map<String, int>? onlineState;
  final Widget background;
  final String name;
  final VoidCallback? onPreviewPressed;
  final Widget? trailing;
  final Widget icon;

  const VideoPreviewCard({
    super.key,
    required this.deviceUniqueId,
    required this.onlineState,
    required this.background,
    required this.name,
    this.icon = const Icon(
      Icons.video_camera_front_outlined,
      color: Colors.black,
      size: 30,
    ),
    this.onPreviewPressed,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = const BorderRadius.only(
      topLeft: Radius.circular(20),
      topRight: Radius.circular(20),
      bottomLeft: Radius.circular(20),
      bottomRight: Radius.circular(20),
    );
    return Container(
      decoration: BoxDecoration(borderRadius: borderRadius),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // 背景
          ClipRRect(
            borderRadius: borderRadius,
            child: background,
          ),
          // 模糊遮罩
          Positioned.fill(
            child: ClipRRect(
              borderRadius: borderRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
                child: Container(color: Colors.black38),
              ),
            ),
          ),
          // 内容
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 标题栏
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 设备名称和在线状态
                    Row(
                      children: [
                        Text(name, style: const TextStyle(color: Colors.white, fontSize: 20)),
                        const SizedBox(width: 10),
                        _buildOnlineStatus(),
                      ],
                    ),
                    // 尾部操作
                    trailing ?? const SizedBox(),
                  ],
                ),
              ),

              // 预览按钮
              Expanded(
                child: Center(
                  child: FloatingActionButton(
                    onPressed: onPreviewPressed,
                    backgroundColor: Colors.white,
                    child: icon,
                  ),
                ),
              ),

              const SizedBox(height: 62),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOnlineStatus() {
    final isOnline = onlineState?[deviceUniqueId] == 1;
    return Text(
      isOnline ? "在线" : "离线",
      style: TextStyle(color: isOnline ? Colors.lightGreen : Colors.red),
    );
  }
}
