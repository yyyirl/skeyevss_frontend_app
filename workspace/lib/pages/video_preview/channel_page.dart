import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../repositories/foundations/model/tree_model.dart';
import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../../repositories/foundations/types/operator_type.dart';
import '../../repositories/modules/app/app_provider.dart';
import '../../repositories/modules/channel/channel_model.dart';
import '../../repositories/modules/channel/channel_rest.dart';
import '../../repositories/modules/department/department_model.dart';
import '../../repositories/modules/department/department_provider.dart';
import '../../repositories/modules/device/device_model.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';
import '../../widgets/common_widget.dart';
import '../../widgets/hint_widget.dart';
import '../../widgets/tree_select_widget.dart';
import 'video_preview.dart';

class ChannelPage extends VideoPreviewPage<ChannelModel> {
  const ChannelPage({
    super.key,
    required super.deviceUniqueId,
  }) : super(sseEventType: 'device_online_state', deviceType: 2);

  @override
  State<VideoPreviewPage<ChannelModel>> createState() => _ChannelPageState();
}

class _ChannelPageState extends VideoPreviewPageState<ChannelModel, ChannelPage> {
  /// 设备信息
  Map<String, DeviceModel>? deviceMaps;

  /// 选择的部门
  TreeNode<DepartmentModel>? activateDepartment;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // app bar部门筛选
      setDepartmentFilters();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Future<RestResponseListModel<ChannelModel>?> fetchList(RestRequestListParams params) async {
    final res = await ChannelRest.list(params);
    deviceMaps = res?.maps?.map((index, item) {
      return MapEntry(index, DeviceModel.readFromMap(item as Map<String, dynamic>));
    });

    if (mounted) {
      final label = deviceMaps?[widget.deviceUniqueId]?.label ?? '';
      final name = deviceMaps?[widget.deviceUniqueId]?.name ?? '';
      Provider.of<AppBarProvider>(context, listen: false).setTitle(
        label == '' ? name : label,
      );
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    return super.build(context);
  }

  @override
  Widget buildListItem(ChannelModel item, int index) {
    return Center(
      child: SizedBox(
        width: cardWidth,
        child: VideoPreviewCard(
          deviceUniqueId: item.deviceUniqueId,
          onlineState: onlineState,
          icon: const Icon(
            Icons.play_circle,
            color: Colors.black45,
            size: 30,
          ),
          background: Image.network(
            imageUrl(item.snapshot),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image, color: Colors.grey, size: 50),
            ),
          ),
          name: item.name,
          onPreviewPressed: () {
            Provider.of<AppBarProvider>(context, listen: false).setRightWidgets([]);
            RouterManager().go(
              context,
              '${routes[RouteKey.streamPlay]!.path}/${item.deviceUniqueId}/${item.uniqueId}',
            );
          },
        ),
      ),
    );
  }

  void setDepartmentFilters() {
    // 部门筛选
    Provider.of<AppBarProvider>(context, listen: false).setRightWidgets([
      makeOutlinedButton(
        label: '分组',
        bgColor: Colors.transparent,
        icon: Icons.arrow_back_ios_outlined,
        iconRotate: 180,
        iconDirection: Direction.right,
        onPressed: () async {
          final List<TreeNode<DepartmentModel>> options = [...context.read<DepartmentProvider>().trees ?? []];
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;

            simpleModal(
              context: context,
              title: '分组筛选',
              completion: (close) {
                return makeOutlinedButton(
                  label: '确认',
                  bgColor: Colors.blue,
                  icon: Icons.check_circle_rounded,
                  onPressed: () async {
                    close();

                    fetchParams.fetchInitState = true;
                    fetchParams.conditions = fetchParams.conditions.where((item) {
                      return item.column != 'depIds';
                    }).toList();
                    if (activateDepartment != null) {
                      fetchParams.conditions.add(
                        ConditionItemModel(column: 'depIds', value: [activateDepartment!.id], operator: XOperator.jin),
                      );
                    }

                    cardGlobalKey.currentState?.fetchList(requestParams: fetchParams, clear: true);
                  },
                );
              },
              body: (BuildContext context) {
                return TreeSelectWidget<DepartmentModel>(
                  expansionState: true,
                  options: options,
                  defaultValue: activateDepartment,
                  setValue: (v) {
                    activateDepartment = v;
                    _setState();
                  },
                );
              },
            );
          });
        },
      ),
      SizedBox(width: 8),
    ]);
  }

  void _setState() {
    if (!mounted) return;
    setState(() {});
  }
}
