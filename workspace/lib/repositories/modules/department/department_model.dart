import '../../foundations/model/base_model.dart';
import '../../foundations/types/base.dart';
import '../../foundations/types/primary_key_type.dart';

class DepartmentModel extends XModel {
  final int id;
  final String name;
  final String remark;
  final int parentId;
  final String cascadeDepUniqueId;
  final int state;
  final List<int> roleIds;
  final int createdAt;
  final int updatedAt;

  DepartmentModel({
    required this.id,
    required this.name,
    required this.remark,
    required this.parentId,
    required this.cascadeDepUniqueId,
    required this.state,
    required this.roleIds,
    required this.createdAt,
    required this.updatedAt,
  });

  DepartmentModel.empty()
      : id = 0,
        name = '',
        remark = '',
        parentId = 0,
        cascadeDepUniqueId = '',
        state = 0,
        createdAt = 0,
        updatedAt = 0,
        roleIds = [];

  factory DepartmentModel.readFromMap(Map<String, dynamic> data) {
    return DepartmentModel(
      id: data['id'] as int? ?? 0,
      name: data['name'] as String? ?? '',
      remark: data['remark'] as String? ?? '',
      parentId: data['parentId'] as int? ?? 0,
      cascadeDepUniqueId: data['cascadeDepUniqueId'] as String? ?? '',
      state: data['state'] as int? ?? 1,
      createdAt: data['createdAt'] as int? ?? 0,
      updatedAt: data['updatedAt'] as int? ?? 0,
      roleIds: (data['roleIds'] as List<dynamic>?)?.cast<int>() ?? [],
    );
  }

  @override
  PrimaryKeyType getPKValue() {
    return PrimaryKeyType.num(id);
  }

  @override
  String getPrimaryKey() {
    return 'id';
  }

  @override
  String rowFixedLabel() {
    return name;
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'remark': remark,
      'parentId': parentId,
      'cascadeDepUniqueId': cascadeDepUniqueId,
      'state': state,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'roleIds': roleIds,
    };
  }

  @override
  List<String> updatableColumns() {
    return [
      'name',
      'remark',
      'parentId',
      'cascadeDepUniqueId',
    ];
  }

  @override
  DepartmentModel fromMap(Map<String, dynamic> data) => DepartmentModel.readFromMap(data);

  @override
  bool deletable() => true;

  @override
  bool editable() => true;

  @override
  Future<DataValidateResponse> dataValidate(ActionType type) async {
    return DataValidateResponse.S(true, '');
  }

  @override
  DepartmentModel copyWith([Map<String, dynamic>? data]) {
    return DepartmentModel(
      id: data?['id'] ?? 0,
      name: data?['name'] ?? '',
      remark: data?['remark'] ?? '',
      parentId: data?['parentId'] ?? 0,
      cascadeDepUniqueId: data?['cascadeDepUniqueId'] ?? '',
      state: data?['state'] ?? 0,
      createdAt: data?['createdAt'] ?? 0,
      updatedAt: data?['updatedAt'] ?? 0,
      roleIds: data?['roleIds'] ?? <int>[],
    );
  }

  @override
  DepartmentModel empty() {
    return DepartmentModel.empty();
  }

  @override
  void updateWithMap(Map<String, dynamic> data) {}
}
