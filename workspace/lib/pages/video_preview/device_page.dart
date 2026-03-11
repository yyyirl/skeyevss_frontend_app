import 'package:flutter/material.dart';

import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/modules/device/device_model.dart';
import '../../repositories/modules/device/device_rest.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';
import 'video_preview.dart';

class DevicePage extends VideoPreviewPage<DeviceModel> {
  const DevicePage({super.key}) : super(sseEventType: 'device_online_state', deviceType: 1);

  @override
  State<VideoPreviewPage<DeviceModel>> createState() => _DevicePageState();
}

class _DevicePageState extends VideoPreviewPageState<DeviceModel, DevicePage> {
  @override
  Future<RestResponseListModel<DeviceModel>?> fetchList(RestRequestListParams params) {
    return DeviceRest.list(params);
  }

  @override
  Widget buildListItem(DeviceModel item, int index) {
    return Center(
      child: SizedBox(
        width: cardWidth,
        child: VideoPreviewCard(
          deviceUniqueId: item.deviceUniqueId,
          onlineState: onlineState,
          background: Image.asset(
            'assets/images/device.png',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
          name: item.name,
          onPreviewPressed: () {
            RouterManager().go(
              context,
              '${routes[RouteKey.videoPreviewChannel]!.path}/${item.deviceUniqueId}',
            );
          },
        ),
      ),
    );
  }
}
