import '../../foundations/rest/rest.dart';
import '../../foundations/rest/rest_model.dart';
import 'media_server_model.dart';

class MediaServerRest {
  /// 获取列表
  /// [params] 请求参数
  /// 返回[RestResponseListModel]
  static Future<RestResponseListModel<MediaServerModel>?> list(RestRequestListParams params) {
    return Rest.post<RestResponseListModel<MediaServerModel>, RestResponseListModel<MediaServerModel>, Map<String, dynamic>>(
      '/ms/list',
      data: params.toMap(),
      dataParser: (data) => RestResponseListModel.readFromMap(data, MediaServerModel.readFromMap),
    );
  }

  /// 流group信息
  /// 返回[List<MSGroupRecordModel>]
  static Future<List<MSGroupRecordModel>?> groups(int msID) {
    final data = {};
    if (msID > 0) {
      data['msID'] = msID;
    }
    return Rest.post<MSGroupRecordModel, List<MSGroupRecordModel>, Map<String, dynamic>>(
      '/internal/ms/all-groups',
      data: data,
      dataParser: MSGroupRecordModel.fromMap,
    );
  }
}
