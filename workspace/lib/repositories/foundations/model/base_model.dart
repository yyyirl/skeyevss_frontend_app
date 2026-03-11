import '../types/base.dart';
import '../types/primary_key_type.dart';

/// 基础模型接口
/// 所有数据模型都应实现此接口，提供 JSON 序列化功能
abstract class BaseModel {
  /// 转换为 map
  /// 返回包含模型数据的 Map
  Map<String, dynamic> toMap();

  /// map转model
  BaseModel fromMap(Map<String, dynamic> data);
}

/// 模型创建器类型定义
/// 用于从 JSON 数据创建模型实例
typedef ModelCreator<T extends BaseModel> = T Function(Map<String, dynamic> json);

/// 数据校验
class DataValidateResponse {
  /// 原始数据
  Map<String, dynamic> data;

  /// true 验证成功 false 失败
  final bool state;

  /// 信息
  final String message;

  DataValidateResponse(this.data, this.state, this.message);

  DataValidateResponse.S(bool state, String message)
      : data = <String, dynamic>{},
        state = state,
        message = message;
}

/// 扩展模型接口
///
/// table form 使用
abstract class XModel extends BaseModel {
  /// 获取模型的主键值
  ///
  /// 返回当前模型实例的主键字段对应的值
  /// 返回值类型为 [PrimaryKeyType]
  ///   - PT 为实体类型
  ///   - 真实值获取 model.getPKValue().when<PT>(string: (value) => value as PT, num: (value) => value as PT)
  PrimaryKeyType getPKValue();

  /// 获取主键字段名称
  String getPrimaryKey();

  /// 获取行固定显示标签
  String rowFixedLabel();

  /// 获取可更新的字段列表
  ///
  /// 返回当前模型允许通过更新操作修改的字段名称列表
  List<String> updatableColumns();

  /// 数据校验
  Future<DataValidateResponse> dataValidate(ActionType type);

  /// map转model
  XModel fromMap(Map<String, dynamic> data);

  /// empty
  XModel empty();

  /// 复制模型实例
  ///
  /// 创建当前模型的一个副本 可选合并传入的模型数据
  /// 若 [data] 不为空 则将其字段值合并到新副本中
  /// 常用于不可变对象的更新或数据拷贝
  XModel copyWith([Map<String, dynamic>? data]);

  /// 通过map设置指定属性
  void updateWithMap(Map<String, dynamic> data);

  /// 是否可删除
  bool deletable();

  /// 是否可编辑
  bool editable();
}
