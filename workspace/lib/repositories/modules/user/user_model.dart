import '../../../utils/functions.dart';
import '../../foundations/model/base_model.dart';
import '../../foundations/rest/rest_model.dart';
import '../../foundations/types/base.dart';
import '../../foundations/types/primary_key_type.dart';
import 'user_rest.dart';

class UserLoginModel extends BaseModel {
  final int id;
  final List<int> depIds;
  final String? email;
  final int? expire;
  final String? avatar;
  final String? nickname;
  final String? token;
  final String? username;

  UserLoginModel({
    required this.depIds,
    required this.email,
    required this.expire,
    required this.avatar,
    required this.id,
    required this.nickname,
    required this.token,
    required this.username,
  });

  factory UserLoginModel.readFromMap(Map<String, dynamic> data) {
    return UserLoginModel(
      id: data['id'] ?? 0,
      depIds: (data['depIds'] as List?)?.map((e) => e as int).toList() ?? [],
      email: data['email'] ?? '',
      expire: data['expire'] ?? 0,
      avatar: data['avatar'] ?? '',
      nickname: data['nickname'] ?? '',
      token: data['token'] ?? '',
      username: data['username'] ?? '',
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'depIds': depIds,
      'email': email,
      'expire': expire,
      'avatar': avatar,
      'nickname': nickname,
      'token': token,
      'username': username,
    };
  }

  @override
  UserLoginModel fromMap(Map<String, dynamic> data) => UserLoginModel.readFromMap(data);
}

class UserModel extends XModel {
  final int id;
  final String username;
  String password;
  String nickname;
  String email;
  String mobile;
  int state;
  String remark;
  int gender;
  String avatar;
  final int superVal;
  final int isDel;
  final int createdAt;
  final int updatedAt;
  final List<int> depIds;

  bool get isSuperAdmin => superVal == 1;

  bool get isDeleted => isDel == 1;

  bool get isActive => state == 0;

  UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.nickname,
    required this.email,
    required this.mobile,
    required this.state,
    required this.remark,
    required this.gender,
    required this.avatar,
    required this.superVal,
    required this.isDel,
    required this.createdAt,
    required this.updatedAt,
    required this.depIds,
  });

  UserModel.empty()
      : id = 0,
        username = '',
        password = '',
        nickname = '',
        email = '',
        mobile = '',
        state = 0,
        remark = '',
        gender = 0,
        avatar = '',
        superVal = 0,
        isDel = 0,
        createdAt = 0,
        updatedAt = 0,
        depIds = [];

  factory UserModel.readFromMap(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] ?? 0,
      username: data['username'] ?? '',
      password: data['password'] ?? '',
      nickname: data['nickname'] ?? '',
      email: data['email'] ?? '',
      mobile: data['mobile'] ?? '',
      state: data['state'] ?? 0,
      remark: data['remark'] ?? '',
      gender: data['sex'] ?? 0,
      avatar: data['avatar'] ?? '',
      superVal: data['super'] ?? 0,
      isDel: data['isDel'] ?? 0,
      createdAt: data['createdAt'] ?? 0,
      updatedAt: data['updatedAt'] ?? 0,
      depIds: (data['depIds'] as List?)?.map((e) => e as int).toList() ?? [],
    );
  }

  @override
  PrimaryKeyType getPKValue() => PrimaryKeyType.num(id);

  @override
  String getPrimaryKey() {
    return 'id';
  }

  @override
  String rowFixedLabel() {
    return username;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'nickname': nickname,
      'email': email,
      'mobile': mobile,
      'state': state,
      'remark': remark,
      'sex': gender,
      'avatar': avatar,
      'super': superVal,
      'isDel': isDel,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'depIds': depIds,
    };
  }

  @override
  List<String> updatableColumns() {
    return [
      'username',
      'password',
      'nickname',
      'email',
      'mobile',
      'state',
      'remark',
      'sex',
      'avatar',
    ];
  }

  @override
  UserModel fromMap(Map<String, dynamic> data) => UserModel.readFromMap(data);

  @override
  bool deletable() => id > 3;

  @override
  bool editable() => id > 3;

  @override
  Future<DataValidateResponse> dataValidate(ActionType type) async {
    String username0 = username.trim();
    if (type.isInsert) {
      if (username.trim() == '') {
        return DataValidateResponse.S(false, '用户名不能为空');
      }

      // 检测用户名是否已存在
      if (await UserRest.exists([ConditionItemModel.S('username', username0)]) == true) {
        return DataValidateResponse.S(false, '用户名已存在, 请更换');
      }
    }

    return DataValidateResponse.S(true, '');
  }

  @override
  UserModel copyWith([Map<String, dynamic>? data]) {
    return UserModel(
      id: data?['id'] ?? 0,
      username: data?['username'] ?? '',
      password: data?['password'] ?? '',
      nickname: data?['nickname'] ?? '',
      email: data?['email'] ?? '',
      mobile: data?['mobile'] ?? '',
      state: data?['state'] ?? 0,
      remark: data?['remark'] ?? '',
      gender: data?['gender'] ?? 0,
      avatar: data?['avatar'] ?? '',
      superVal: data?['superVal'] ?? 0,
      isDel: data?['isDel'] ?? 0,
      createdAt: data?['createdAt'] ?? 0,
      updatedAt: data?['updatedAt'] ?? 0,
      depIds: data?['depIds'] ?? <int>[],
    );
  }

  @override
  void updateWithMap(Map<String, dynamic> data) {
    if (data.containsKey('password')) password = '${data['password']}';
    if (data.containsKey('nickname')) nickname = '${data['nickname']}';
    if (data.containsKey('email')) email = '${data['email']}';
    if (data.containsKey('mobile')) mobile = '${data['mobile']}';
    if (data.containsKey('state')) state = parseInt(data['state']);
    if (data.containsKey('remark')) remark = '${data['remark']}';
    if (data.containsKey('gender')) gender = parseInt(data['gender']);
    if (data.containsKey('avatar')) avatar = '${data['avatar']}';
  }

  @override
  UserModel empty() => UserModel.empty();

  RestUpdateModel toUpdateRecords({RestUpdateDataItemModel? updateItem, List<String>? columns}) {
    return RestUpdateModel(
      conditions: [ConditionItemModel(column: 'id', value: id)],
      data: [
        if (updateItem != null)
          updateItem
        else
          ...[
            RestUpdateDataItemModel(column: 'nickname', value: nickname),
            RestUpdateDataItemModel(column: 'email', value: email),
            RestUpdateDataItemModel(column: 'mobile', value: mobile),
            RestUpdateDataItemModel(column: 'remark', value: remark),
            RestUpdateDataItemModel(column: 'sex', value: gender),
          ].where((item) => columns != null ? columns.contains(item.column) : true),
      ],
    );
  }
}
