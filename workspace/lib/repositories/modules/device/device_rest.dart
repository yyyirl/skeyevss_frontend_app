import '../../foundations/rest/rest.dart';
import '../../foundations/rest/rest_model.dart';
import 'device_model.dart';

class DeviceRest {
  /// 更新设备信息
  /// [data] 设备模型，包含要更新的字段
  /// [updateItem] 更新指定字段
  /// 返回操作是否成功
  static Future<bool?> update(DeviceModel data, {RestUpdateDataItemModel? updateItem, List<String>? columns}) {
    if (data.updatableColumns().isEmpty) {
      throw FormException('未设置可更新字段');
    }

    return Rest.putWithBoolResponse('/device/item', data: data.toUpdateRecords(updateItem: updateItem, columns: columns).toMap());
  }

  /// 删除设备
  /// [conditions] 删除条件
  /// 返回操作是否成功
  static Future<bool?> delete(List<ConditionItemModel> conditions) {
    return Rest.deleteWithBoolResponse('/device/items', data: RestConditionQueryMode(conditions).toMap());
  }

  /// 创建设备
  /// [record] 数据记录
  /// 返回id
  static Future<int?> insert(Map<String, dynamic> record) {
    return Rest.postWithIntResponse('/device/items', data: RestCreateModel(record: record).toMap());
  }

  /// 获取列表
  /// [params] 请求参数
  /// 返回[RestResponseListModel]
  static Future<RestResponseListModel<DeviceModel>?> list(RestRequestListParams params) {
    return Rest.post<RestResponseListModel<DeviceModel>, RestResponseListModel<DeviceModel>, Map<String, dynamic>>(
      '/device/item/list',
      data: params.toMap(),
      dataParser: (data) => RestResponseListModel.readFromMap(data, DeviceModel.readFromMap),
    );
  }

  /// 获取详情
  /// 返回[DeviceModel]
  static Future<DeviceModel?> row(int id) {
    return Rest.get<DeviceModel, DeviceModel, Map<String, dynamic>>(
      '/device/item/$id',
      dataParser: DeviceModel.readFromMap,
    );
  }
}
