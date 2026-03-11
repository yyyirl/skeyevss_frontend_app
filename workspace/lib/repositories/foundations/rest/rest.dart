import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../modules/app/app_event_bus.dart';
import '../../modules/app/app_model.dart';
import '../../modules/user/user_cache.dart';
import 'rest_model.dart';

/// API 请求异常类
/// 用于处理 HTTP 请求过程中的错误
class ApiException implements Exception {
  /// 错误消息
  final String message;

  /// 错误代码（可选）
  final int? code;

  ApiException(this.message, {this.code});

  @override
  String toString() => message;
}

/// 表单验证异常类
/// 用于处理表单数据验证失败的情况
class FormException implements Exception {
  /// 错误消息
  final String message;

  /// 错误代码（可选）
  final int? code;

  FormException(this.message, {this.code});

  @override
  String toString() => message;
}

/// REST API 客户端类
/// 单例模式，提供统一的 HTTP 请求接口
/// 支持 GET、POST、PUT 等请求方法，自动处理认证、错误处理等
class Rest {
  /// Dio 实例
  static late Dio _dio;

  /// 单例实例
  static final Rest _instance = Rest._();

  /// 获取单例实例
  factory Rest() => _instance;

  /// 私有构造函数
  Rest._();

  /// 初始化 REST 客户端
  static Future<void> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: Config.baseUrl,
        connectTimeout: Duration(seconds: Config.timeout),
        receiveTimeout: Duration(seconds: Config.timeout),
        responseType: ResponseType.json,
        validateStatus: (status) => [200, 400, 401, 403].contains(status),
      ),
    );

    _addInterceptors();
  }

  /// 添加请求拦截器
  /// 自动添加认证 token，记录请求日志
  static void _addInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final tokenCacheData = UserCache.instance.getToken();
        options.headers['Authorization'] = tokenCacheData?.token ?? '';
        _log(
          url: options.uri.toString(),
          method: options.method,
          query: options.queryParameters,
          data: options.data,
        );

        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        debugPrint('❌ 错误: ${e.message}');
        return handler.next(e);
      },
    ));
  }

  static void _log({
    required String method,
    required String url,
    Object? data,
    Map<String, dynamic>? query,
  }) {
    if (!Config.printRequest) return;

    final buffer = StringBuffer();
    buffer.writeln('🌐 $method $url');
    if (query != null && query.isNotEmpty) {
      final queryString = Uri(queryParameters: query).query;
      buffer.writeln('Query: ?$queryString');
    }

    if (data != null) {
      String dataStr;
      try {
        if (data is Map || data is List) {
          dataStr = const JsonEncoder.withIndent('  ').convert(data);
        } else {
          dataStr = data.toString();
        }
      } catch (e) {
        dataStr = data.toString();
      }

      if (dataStr != '') buffer.writeln('data: $dataStr');
    }

    final message = buffer.toString().trim();
    const maxLineLength = 1000;

    if (message.length <= maxLineLength) {
      debugPrint(message);
    } else {
      for (int i = 0; i < message.length; i += maxLineLength) {
        debugPrint(message.substring(i, min(i + maxLineLength, message.length)));
      }
    }
  }

  /// GET 请求
  /// [url] 请求路径（相对路径）
  /// [query] 查询参数
  /// [dataParser] 数据解析函数，将服务器返回的数据转换为目标类型
  /// 返回解析后的数据，失败时返回 null
  static Future<R?> get<T, R, V>(
    String url, {
    Map<String, dynamic>? query,
    required T Function(V) dataParser,
  }) async {
    return _parseResponse<T, R, V>(await _dio.get(url, queryParameters: query), dataParser);
  }

  /// GET 请求
  /// [url] 请求路径（相对路径）
  /// [query] 查询参数
  static Future<String?> getWithStringResponse(
    String url, {
    Map<String, dynamic>? query,
  }) async {
    return _parseResponse<String, String, String>(await _dio.get(url, queryParameters: query), (item) => item);
  }

  /// POST 请求
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// [dataParser] 数据解析函数，将服务器返回的数据转换为目标类型
  /// 返回解析后的数据，失败时返回 null
  static Future<R?> post<T, R, V>(
    String url, {
    required Object? data,
    required T Function(V) dataParser,
  }) async {
    return _parseResponse<T, R, V>(await _dio.post(url, data: data), dataParser);
  }

  /// POST 请求（返回布尔值）
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// 返回操作是否成功
  static Future<bool?> postWithBoolResponse(
    String url, {
    required Object? data,
  }) async {
    return _parseResponse<bool, bool, bool>(await _dio.post(url, data: data), (item) => item);
  }

  /// POST 请求（返回int）
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// 返回操作是否成功
  static Future<int?> postWithIntResponse(
    String url, {
    required Object? data,
  }) async {
    return _parseResponse<int, int, int>(await _dio.post(url, data: data), (item) => item);
  }

  /// POST 请求（返回String）
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// 返回操作是否成功
  static Future<String?> postWithStringResponse(
    String url, {
    required Object? data,
  }) async {
    return _parseResponse<String, String, String>(await _dio.post(url, data: data), (item) => item);
  }

  /// PUT 请求
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// [dataParser] 数据解析函数，将服务器返回的数据转换为目标类型
  /// 返回解析后的数据，失败时返回 null
  static Future<R?> put<T, R, V>(
    String url, {
    required Object? data,
    required T Function(V) dataParser,
  }) async {
    return _parseResponse<T, R, V>(await _dio.put(url, data: data), dataParser);
  }

  /// PUT 请求（返回布尔值）
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// 返回操作是否成功
  static Future<bool?> putWithBoolResponse(
    String url, {
    required Object? data,
  }) async {
    return _parseResponse<bool, bool, bool>(await _dio.put(url, data: data), (item) => item);
  }

  /// DELETE 请求（返回布尔值）
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// 返回操作是否成功
  static Future<R?> delete<T, R, V>(
    String url, {
    required Object? data,
    required T Function(V) dataParser,
  }) async {
    return _parseResponse<T, R, V>(await _dio.delete(url, data: data), dataParser);
  }

  /// DELETE 请求（返回布尔值）
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// 返回操作是否成功
  static Future<bool?> deleteWithBoolResponse(
    String url, {
    required Object? data,
  }) async {
    return _parseResponse<bool, bool, bool>(await _dio.delete(url, data: data), (item) => item);
  }

  /// POST 文件上传（返回String）
  /// [url] 请求路径（相对路径）
  /// [data] 请求体数据
  /// [onSendProgress] 上传进度回调函数
  /// [cancelToken] 取消请求的token
  /// 返回操作是否成功
  static Future<String?> postFile(
    String url, {
    required Object? data,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    return _parseResponse<String, String, String>(
      await _dio.post(
        url,
        data: data,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
        // options: Options(
        //   headers: {
        //     'Content-Type': 'multipart/form-data',
        //   },
        // ),
      ),
      (item) => item,
    );
  }

  /// 解析响应数据
  /// [resp] Dio 响应对象
  /// [dataParser] 数据解析函数
  ///
  /// 泛型说明：
  /// - T: 解析数据的类型
  /// - R: 返回 data 类型
  /// - V: 服务器响应 data 类型，数组对应 []V
  ///
  /// 返回解析后的数据，失败时抛出 ApiException
  static R? _parseResponse<T, R, V>(
    Response<dynamic> resp,
    T Function(V) dataParser,
  ) {
    // 处理 401 未授权错误
    if (resp.statusCode == 401) {
      appEventBus.notifyLoginTimeout();
    }

    // 验证响应数据格式
    if (resp.data is! Map<String, dynamic>) {
      throw ApiException('解析错误');
    }

    final responseData = resp.data as Map<String, dynamic>;
    RestResponseModel<T, R, V>? res;
    try {
      res = RestResponseModel.fromJson(responseData, dataParser);
    } catch (e) {
      throw ApiException('解析错误: ${e.toString()}');
    }

    // 检查响应状态码和业务代码
    if (resp.statusCode != 200 || (res.code != null && res.code != 200)) {
      var errorMessage = '';
      if (Config.isProd) {
        // 生产环境只显示简洁的错误信息
        errorMessage = res.message ?? '请求失败';
      } else {
        // 开发环境显示详细的错误信息
        errorMessage = '[ MESSAGE ]: ${res.message},\n[ HTTP CODE ]: ${resp.statusCode}';
        if (res.code != null) {
          errorMessage += ',\n[ CODE ]: ${res.code}';
        }

        errorMessage += ',\n[ ERROR ]: ${res.error}';
      }

      // 再次检查 401 错误
      if (res.code == 401) {
        appEventBus.notifyLoginTimeout();
      }

      throw ApiException(errorMessage);
    }

    // 返回解析后的数据
    try {
      return res.data;
    } catch (e) {
      throw ApiException('请求失败: ${e.toString()}');
    }
  }
}
