import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../repositories/foundations/model/table_model.dart';
import '../../repositories/foundations/rest/rest_model.dart';
import '../../repositories/modules/app/app_provider.dart';
import '../../repositories/modules/channel/channel_model.dart';
import '../../repositories/modules/channel/channel_rest.dart';
import '../../repositories/modules/device/device_model.dart';
import '../../widgets/common_widget.dart';
import '../../widgets/table/table_main_widget.dart';

class ChannelsPage extends StatefulWidget {
  /// 设备id
  final String deviceUniqueId;

  const ChannelsPage({
    super.key,
    required this.deviceUniqueId,
  });

  @override
  State<ChannelsPage> createState() => _ChannelsPageState();
}

class _ChannelsPageState extends State<ChannelsPage> {
  /// 设备信息
  Map<String, DeviceModel>? deviceMaps;

  @override
  Widget build(BuildContext context) {
    return TableMainWidget<ChannelModel, int>(
      initialModel: ChannelModel.empty(),
      useForm: true,
      defaultPageSize: 20,
      dataService: TableDataService(
        list: (params) {
          params.conditions = [ConditionItemModel.S('deviceUniqueId', widget.deviceUniqueId)];
          return fetchList(params);
        },
      ),
      columns: [
        ColumnItemModel(
          width: 140,
          column: 'name',
          label: '通道名称',
          fixed: true,
          useSearch: true,
          cellRender: (item) => tableText1('${item.id}: ${item.label != '' ? item.label : item.name}'),
        ),
        ColumnItemModel(
          width: 140,
          column: 'uniqueId',
          useSearch: true,
          label: '通道id',
          useCopy: true,
          cellRender: (item) => tableText1(item.uniqueId),
        ),
        ColumnItemModel(
          width: 140,
          column: 'deviceUniqueId',
          label: '设备id',
          useCopy: true,
          cellRender: (item) => tableText1(item.deviceUniqueId),
        ),
        ColumnItemModel(
          width: 140,
          column: 'accessProtocol',
          label: '接入协议',
          cellRender: (item) => tableText1(DeviceModel.accessProtocolExample(deviceMaps?[item.deviceUniqueId]?.accessProtocol ?? 0)),
        ),
        const ColumnItemModel(type: ColumnType.timestamp, width: 200, column: 'createdAt', label: '创建时间'),
        const ColumnItemModel(type: ColumnType.timestamp, width: 200, column: 'updatedAt', label: '更新时间'),
      ],
    );
  }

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
}
