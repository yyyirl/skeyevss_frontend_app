import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';

/// WebSocket 响应数据模型
class WSResponse {
  final String type;
  final String? connType;
  final String? msg;
  final dynamic data;
  final String? errors;

  WSResponse({
    required this.type,
    this.connType,
    this.msg,
    this.data,
    this.errors,
  });

  factory WSResponse.fromJson(Map<String, dynamic> json) {
    return WSResponse(
      type: json['type'] ?? '',
      connType: json['connType'],
      msg: json['msg'],
      data: json['data'],
      errors: json['errors'],
    );
  }
}

/// 接收消息回调类型
typedef ReceiveCallback = void Function(WSResponse data);

/// WebSocket 封装类
class WS {
  static WS? _instance;
  WebSocket? _webSocket;
  Timer? _heartbeatTimer;
  final Map<String, ReceiveCallback> _receiveCallbacks = {};

  // 私有构造函数
  WS._internal();

  /// 获取单例实例
  static Future<WS> shared({
    required String url,
    required Future<String> Function() getToken,
    Function()? onClose,
  }) async {
    if (_instance == null) {
      _instance = WS._internal();
      await _instance!._initialize(url, getToken, onClose);
    }
    return _instance!;
  }

  /// 初始化 WebSocket 连接
  Future<void> _initialize(
    String url,
    Future<String> Function() getToken,
    Function()? onClose,
  ) async {
    try {
      _webSocket = await WebSocket.connect(
        url,
        protocols: ['backend-api', await getToken()],
      );
      _setupEventHandlers(onClose);
      _startHeartbeat();
    } catch (e) {
      debugPrint('WebSocket 连接失败: $e');
      _cleanup();
      rethrow;
    }
  }

  /// 设置事件处理器
  void _setupEventHandlers(Function()? onClose) {
    _webSocket?.done.then((_) {
      _cleanup();
      onClose?.call();
    });

    _webSocket?.listen(
      _handleMessage,
      onError: (error) {
        debugPrint('WebSocket 错误: $error');
        _cleanup();
        onClose?.call();
      },
    );
  }

  /// 处理接收到的消息
  void _handleMessage(dynamic message) {
    try {
      String jsonString;
      if (message is String) {
        jsonString = message;
      } else if (message is Uint8List) {
        jsonString = utf8.decode(message);
      } else {
        debugPrint('未知的消息类型: ${message.runtimeType}');
        return;
      }

      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final response = WSResponse.fromJson(jsonData);

      if (response.type.isNotEmpty) {
        _receiveCallbacks[response.type]?.call(response);
      }
    } catch (e) {
      debugPrint('解析消息失败: $e, 原始消息: $message');
    }
  }

  /// 开始心跳检测
  void _startHeartbeat() {
    // 连接成功后立即发送一次心跳
    _sendHeartbeat();

    // 每5秒发送一次心跳
    _heartbeatTimer = Timer.periodic(
      Duration(seconds: 5),
      (_) => _sendHeartbeat(),
    );
  }

  /// 发送心跳
  void _sendHeartbeat() {
    if (_webSocket?.readyState == WebSocket.open) {
      _webSocket?.add(json.encode({'type': 'heartbeat'}));
    }
  }

  /// 注册消息接收回调
  WS receiver(Map<String, ReceiveCallback> callbacks) {
    _receiveCallbacks.addAll(callbacks);
    return this;
  }

  /// 添加单个消息接收回调
  WS addReceiver(String type, ReceiveCallback callback) {
    _receiveCallbacks[type] = callback;
    return this;
  }

  /// 移除消息接收回调
  WS removeReceiver(String type) {
    _receiveCallbacks.remove(type);
    return this;
  }

  /// 发送消息
  void send(String type, {Map<String, dynamic>? data}) {
    if (_webSocket?.readyState == WebSocket.open) {
      final message = <String, dynamic>{'type': type};
      if (data != null) {
        message['data'] = data;
      }
      _webSocket?.add(json.encode(message));
    } else {
      debugPrint('WebSocket 未连接，无法发送消息');
    }
  }

  /// 清理资源
  void _cleanup() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _receiveCallbacks.clear();
    _instance = null;
  }

  /// 主动清理（手动断开连接）
  void cleanup({List<String>? callbackTypes}) {
    if (callbackTypes != null) {
      for (var type in callbackTypes) {
        _receiveCallbacks.remove(type);
      }
    } else {
      _receiveCallbacks.clear();
    }

    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;

    if (_webSocket != null) {
      _webSocket?.close();
      _webSocket = null;
    }

    _instance = null;
  }

  /// 获取连接状态
  bool get isConnected => _webSocket?.readyState == WebSocket.open;

  /// 断开连接
  Future<void> disconnect() async {
    cleanup();
  }
}
