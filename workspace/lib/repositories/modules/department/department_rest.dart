import '../../foundations/model/tree_model.dart';
import '../../foundations/rest/rest.dart';
import 'department_model.dart';

/// 部门 REST API 服务
/// 提供部门相关的 API 接口
class DepartmentRest {
  /// 获取部门树
  /// 返回部门树形结构数据
  static Future<List<TreeNode<DepartmentModel>>?> trees() async {
    return await Rest.get<TreeNode<DepartmentModel>, List<TreeNode<DepartmentModel>>, Map<String, dynamic>>(
      '/department/trees',
      dataParser: (data) => TreeNode<DepartmentModel>.readFromMap(
        data: data,
        creator: DepartmentModel.readFromMap,
      ),
    );
  }
}
