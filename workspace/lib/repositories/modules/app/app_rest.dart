import 'dart:io';

import 'package:dio/dio.dart';

import '../../foundations/rest/rest.dart';
import 'app_model.dart';

class AppRest {
  /// 文件上传
  /// [file] 文件 form data binary
  /// [onProgress] 上传进度回调
  /// [cancelToken] 取消请求的token
  /// 返回文件路径
  static Future<String?> fileUpload(
    File file, {
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    final path = await Rest.postFile(
      '/tool/file/upload',
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      }),
      onSendProgress: onProgress,
      cancelToken: cancelToken,
    );

    if (path == null || path == '') {
      return null;
    }

    return path;
  }

  /// 系统监控信息
  static Future<SystemSnapshot?> systemSnapshot() {
    return Rest.get<SystemSnapshot, SystemSnapshot, Map<String, dynamic>>(
      '/server-health',
      dataParser: SystemSnapshot.fromMap,
    );
  }

  /// 获取token
  static Future<String?> wsToken() => Rest.getWithStringResponse('/internal/vss/ws-token');

  /// 系统信息
  static Future<SystemInfoResp?> systemInfo() {
    return Rest.get<SystemInfoResp, SystemInfoResp, Map<String, dynamic>>(
      '/system-info',
      dataParser: SystemInfoResp.fromMap,
    );
  }

  /// 设置激活码
  static Future<bool?> setActivateCode(String code) => Rest.putWithBoolResponse('/activate-code', data: {'code': code});
}
