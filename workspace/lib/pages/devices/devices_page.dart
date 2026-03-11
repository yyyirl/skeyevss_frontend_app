import 'package:flutter/material.dart';

import '../../repositories/foundations/model/table_model.dart';
import '../../repositories/modules/device/device_model.dart';
import '../../repositories/modules/device/device_rest.dart';
import '../../router/app_routes.dart';
import '../../services/router_manager.dart';
import '../../widgets/common_widget.dart';
import '../../widgets/table/table_main_widget.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({super.key});

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  @override
  Widget build(BuildContext context) {
    return TableMainWidget<DeviceModel, int>(
      initialModel: DeviceModel.empty(),
      useForm: true,
      defaultPageSize: 20,
      dataService: const TableDataService(
        list: DeviceRest.list,
        row: DeviceRest.row,
      ),
      columns: [
        ColumnItemModel(
          width: 140,
          column: 'name',
          label: '设备名称',
          fixed: true,
          useSearch: true,
          cellRender: (item) => tableText1('${item.id}: ${item.label != '' ? item.label : item.name}'),
        ),
        ColumnItemModel(
          width: 140,
          column: 'deviceUniqueId',
          useSearch: true,
          label: '设备id',
          useCopy: true,
          cellRender: (item) => tableText1(item.deviceUniqueId),
        ),
        ColumnItemModel(
          width: 80,
          column: 'chanelCount',
          label: '通道数量',
          onTap: (model, columnItemModel) {
            RouterManager().go(
              context,
              '${routes[RouteKey.channels]!.path}/${model.deviceUniqueId}',
            );
          },
        ),
        ColumnItemModel(
          width: 140,
          column: 'accessProtocol',
          label: '接入协议',
          cellRender: (item) => tableText1(DeviceModel.accessProtocolExample(item.accessProtocol)),
        ),
        const ColumnItemModel(type: ColumnType.timestamp, width: 200, column: 'registerAt', label: '注册有效期'),
        const ColumnItemModel(type: ColumnType.timestamp, width: 200, column: 'keepaliveAt', label: '心跳时间'),
        ColumnItemModel(
          width: 140,
          column: 'address',
          label: '接入地址',
          useCopy: true,
          cellRender: (item) => tableText1(item.address),
        ),
        const ColumnItemModel(type: ColumnType.timestamp, width: 200, column: 'createdAt', label: '创建时间'),
        const ColumnItemModel(type: ColumnType.timestamp, width: 200, column: 'updatedAt', label: '更新时间'),
      ],
    );
  }
}
