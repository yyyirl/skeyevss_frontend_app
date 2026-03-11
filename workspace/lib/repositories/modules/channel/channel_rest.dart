import '../../foundations/rest/rest.dart';
import '../../foundations/rest/rest_model.dart';
import 'channel_model.dart';

class ChannelRest {
  /// 更新设备信息
  /// [data] 设备模型，包含要更新的字段
  /// [updateItem] 更新指定字段
  /// 返回操作是否成功
  static Future<bool?> update(ChannelModel data, {RestUpdateDataItemModel? updateItem, List<String>? columns}) {
    if (data.updatableColumns().isEmpty) {
      throw FormException('未设置可更新字段');
    }

    return Rest.putWithBoolResponse('/device/channel', data: data.toUpdateRecords(updateItem: updateItem, columns: columns).toMap());
  }

  /// 获取列表
  /// [params] 请求参数
  /// 返回[RestResponseListModel]
  static Future<RestResponseListModel<ChannelModel>?> list(RestRequestListParams params) {
    return Rest.post<RestResponseListModel<ChannelModel>, RestResponseListModel<ChannelModel>, Map<String, dynamic>>(
      '/device/channel/list',
      data: params.toMap(),
      dataParser: (data) => RestResponseListModel.readFromMap(data, ChannelModel.readFromMap),
    );
  }

  /// 获取详情
  /// 返回[ChannelModel]
  static Future<ChannelModel?> row(int id) {
    return Rest.get<ChannelModel, ChannelModel, Map<String, dynamic>>(
      '/device/channel/$id',
      dataParser: ChannelModel.readFromMap,
    );
  }
}
