import '../../foundations/rest/rest.dart';
import 'setting_model.dart';

/// 设置 REST API 服务
/// 提供系统设置相关的 API 接口
class SettingRest {
  /// 获取系统配置
  /// 返回系统配置模型，包含各种系统设置信息
  static Future<SystemConfigModel?> fetchConfig() async {
    return await Rest.get<SystemConfigModel, SystemConfigModel,
        Map<String, dynamic>>(
      '/setting',
      dataParser: SystemConfigModel.readFromMap,
    );
  }
}
