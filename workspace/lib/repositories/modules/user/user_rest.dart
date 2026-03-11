import '../../foundations/rest/rest.dart';
import '../../foundations/rest/rest_model.dart';
import 'user_model.dart';

/// 用户 REST API 服务
/// 提供用户相关的 API 接口
class UserRest {
  /// 用户登录
  /// [username] 用户名
  /// [password] 密码
  /// [remember] 是否记住登录状态
  /// 返回用户登录模型，包含令牌和用户信息
  static Future<UserLoginModel?> login({
    required String username,
    required String password,
    bool remember = false,
  }) {
    return Rest.post<UserLoginModel, UserLoginModel, Map<String, dynamic>>(
      '/login',
      data: {'username': username, 'password': password, 'remember': remember},
      dataParser: UserLoginModel.readFromMap,
    );
  }

  /// 更新用户信息
  /// [data] 用户模型，包含要更新的字段
  /// [updateItem] 更新指定字段
  /// 返回操作是否成功
  static Future<bool?> update(UserModel data, {RestUpdateDataItemModel? updateItem, List<String>? columns}) {
    if (data.updatableColumns().isEmpty) {
      throw FormException('未设置可更新字段');
    }

    return Rest.putWithBoolResponse('/admin', data: data.toUpdateRecords(updateItem: updateItem, columns: columns).toMap());
  }

  /// 删除用户
  /// [conditions] 删除条件
  /// 返回操作是否成功
  static Future<bool?> delete(List<ConditionItemModel> conditions) {
    return Rest.deleteWithBoolResponse('/admins', data: RestConditionQueryMode(conditions).toMap());
  }

  /// 创建用户
  /// [record] 数据记录
  /// 返回id
  static Future<int?> insert(Map<String, dynamic> record) {
    return Rest.postWithIntResponse('/admins', data: RestCreateModel(record: record).toMap());
  }

  /// 获取列表
  /// [params] 请求参数
  /// 返回[RestResponseListModel]
  static Future<RestResponseListModel<UserModel>?> list(RestRequestListParams params) {
    return Rest.post<RestResponseListModel<UserModel>, RestResponseListModel<UserModel>, Map<String, dynamic>>(
      '/admin/list',
      data: params.toMap(),
      dataParser: (data) => RestResponseListModel.readFromMap(data, UserModel.readFromMap),
    );
  }

  /// 获取详情
  /// 返回[UserModel]
  static Future<UserModel?> row(int id) {
    return Rest.get<UserModel, UserModel, Map<String, dynamic>>(
      '/admin/$id',
      dataParser: UserModel.readFromMap,
    );
  }

  /// 检查用户是否存在
  /// 返回[bool]
  static Future<bool?> exists(List<ConditionItemModel> conditions) {
    return Rest.postWithBoolResponse('/admin/exists', data: RestConditionQueryMode(conditions).toMap());
  }

  /// 获取用户信息
  /// 返回当前登录用户的详细信息
  static Future<UserModel?> info() {
    return Rest.get<UserModel, UserModel, Map<String, dynamic>>(
      '/user/info',
      dataParser: UserModel.readFromMap,
    );
  }
}
