import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../utils/extensions.dart';
import '../../modules/app/app_model.dart';

/// EventSource连接状态
enum EventSourceState {
  connecting,
  open,
  closed,
  error,
}

/// SSE事件类
class ServerSentEvent {
  final String? event;
  final String? data;
  final String? id;
  final int? retry;
  final DateTime timestamp;

  ServerSentEvent({
    this.event,
    this.data,
    this.id,
    this.retry,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  String toString() {
    return 'ServerSentEvent{event: $event, data: $data, id: $id, retry: $retry}';
  }
}

/// EventSource配置
class EventSourceConfig {
  /// 连接超时时间（毫秒）
  final int connectionTimeout;

  /// 重连间隔（毫秒）
  final int reconnectInterval;

  /// 最大重连次数
  final int maxReconnectAttempts;

  /// 请求头
  final Map<String, String> headers;

  /// 心跳检测间隔（毫秒），null表示不进行心跳检测
  final int? heartbeatInterval;

  /// 是否自动连接
  final bool autoConnect;

  const EventSourceConfig({
    this.connectionTimeout = 30000,
    this.reconnectInterval = 3000,
    this.maxReconnectAttempts = 5,
    this.headers = const {},
    this.heartbeatInterval = 30000,
    this.autoConnect = true,
  });
}

/// EventSource异常
class EventSourceException implements Exception {
  final String message;
  final int? statusCode;
  final String? url;

  EventSourceException(this.message, {this.statusCode, this.url});

  @override
  String toString() => 'EventSourceException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}${url != null ? ' (URL: $url)' : ''}';
}

/// EventSource类 - 用于处理Server-Sent Events
class EventSource {
  final String url;
  final EventSourceConfig config;

  EventSourceState _state = EventSourceState.closed;
  int _reconnectAttempts = 0;
  DateTime? _lastEventTime;

  /// 控制器和流
  final StreamController<ServerSentEvent> _eventController = StreamController.broadcast();
  final StreamController<EventSourceState> _stateController = StreamController.broadcast();
  final StreamController<EventSourceException> _errorController = StreamController.broadcast();

  HttpClient? _httpClient;
  HttpClientRequest? _request;
  HttpClientResponse? _response;
  StreamSubscription<List<int>>? _subscription;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  Timer? _connectionTimer;

  /// SSE事件流
  Stream<ServerSentEvent> get events => _eventController.stream;

  /// 状态变化流
  Stream<EventSourceState> get stateChanges => _stateController.stream;

  /// 错误流
  Stream<EventSourceException> get errors => _errorController.stream;

  /// 当前状态
  EventSourceState get state => _state;

  /// 是否已连接
  bool get isConnected => _state == EventSourceState.open;

  /// 最后事件时间
  DateTime? get lastEventTime => _lastEventTime;

  EventSource(this.url, {EventSourceConfig? config}) : config = config ?? const EventSourceConfig() {
    if (config?.autoConnect ?? true) {
      Future.microtask(() => connect());
    }
  }

  /// 连接到SSE服务器
  Future<void> connect() async {
    if (_state != EventSourceState.closed) {
      await close();
    }

    _updateState(EventSourceState.connecting);
    _reconnectAttempts = 0;

    await _establishConnection();
  }

  /// 建立连接
  Future<void> _establishConnection() async {
    try {
      // 创建HTTP客户端
      _httpClient = HttpClient();

      // 设置连接超时
      _connectionTimer = Timer(Duration(milliseconds: config.connectionTimeout), () {
        if (_state == EventSourceState.connecting) {
          _handleError(EventSourceException('Connection timeout', url: url));
          _scheduleReconnect();
        }
      });

      // 创建请求
      final uri = Uri.parse(url);
      _request = await _httpClient!.getUrl(uri);

      // 设置请求头
      config.headers.forEach((key, value) {
        _request!.headers.set(key, value);
      });

      // 设置SSE相关头部
      _request!.headers.set('Accept', 'text/event-stream');
      _request!.headers.set('Cache-Control', 'no-cache');
      _request!.headers.set('Connection', 'keep-alive');

      // 发送请求
      _response = await _request!.close();

      // 检查响应状态
      if (_response!.statusCode != 200) {
        throw EventSourceException(
          'Server returned status code ${_response!.statusCode}',
          statusCode: _response!.statusCode,
          url: url,
        );
      }

      // 连接成功
      _connectionTimer?.cancel();
      _updateState(EventSourceState.open);
      _reconnectAttempts = 0;

      // 开始处理数据流
      _processStream();

      // 启动心跳检测
      _startHeartbeat();
    } catch (e) {
      _connectionTimer?.cancel();
      _handleError(e is EventSourceException ? e : EventSourceException(e.toString(), url: url));
      _scheduleReconnect();
    }
  }

  /// 处理数据流
  void _processStream() {
    _subscription = _response!.listen(
      (data) {
        _lastEventTime = DateTime.now();
        _parseData(utf8.decode(data));
      },
      onError: (error) {
        _handleError(EventSourceException('Stream error: $error', url: url));
        _scheduleReconnect();
      },
      onDone: () {
        if (_state == EventSourceState.open) {
          // 正常关闭，尝试重连
          _scheduleReconnect();
        }
      },
      cancelOnError: true,
    );
  }

  /// 解析SSE数据
  void _parseData(String rawData) {
    final lines = rawData.split('\n');
    String? currentEvent;
    StringBuffer? currentData;
    String? currentId;
    int? currentRetry;

    for (final line in lines) {
      if (line.isEmpty) {
        // 空行表示一个事件结束
        if (currentData != null || currentEvent != null || currentId != null) {
          _dispatchEvent(ServerSentEvent(
            event: currentEvent,
            data: currentData?.toString(),
            id: currentId,
            retry: currentRetry,
          ));

          // 重置当前事件
          currentEvent = null;
          currentData = null;
          currentId = null;
          currentRetry = null;
        }
        continue;
      }

      if (line.startsWith(':')) {
        continue;
      }

      final colonIndex = line.indexOf(':');
      String field;
      String value;

      if (colonIndex == -1) {
        field = line;
        value = '';
      } else {
        field = line.substring(0, colonIndex);
        value = line.substring(colonIndex + 1);
        if (value.isNotEmpty && value[0] == ' ') {
          value = value.substring(1);
        }
      }

      _processField(
        field,
        value,
        onEvent: (event) => currentEvent = event,
        onData: (data) {
          if (currentData == null) {
            currentData = StringBuffer(data);
          } else {
            currentData!.write('\n$data');
          }
        },
        onId: (id) => currentId = id,
        onRetry: (retry) => currentRetry = retry,
      );
    }
  }

  /// 处理字段
  void _processField(
    String field,
    String value, {
    required void Function(String event) onEvent,
    required void Function(String data) onData,
    required void Function(String id) onId,
    required void Function(int retry) onRetry,
  }) {
    switch (field) {
      case 'event':
        onEvent(value);
        break;
      case 'data':
        onData(value);
        break;
      case 'id':
        onId(value);
        break;
      case 'retry':
        final retryValue = int.tryParse(value);
        if (retryValue != null) {
          onRetry(retryValue);
        }
        break;
    }
  }

  /// 分发事件
  void _dispatchEvent(ServerSentEvent sseEvent) {
    _eventController.add(sseEvent);
  }

  /// 启动心跳检测
  void _startHeartbeat() {
    if (config.heartbeatInterval != null) {
      _heartbeatTimer = Timer.periodic(
        Duration(milliseconds: config.heartbeatInterval!),
        (timer) {
          final now = DateTime.now();
          if (_lastEventTime != null && now.difference(_lastEventTime!).inMilliseconds > config.heartbeatInterval! * 2) {
            // 超过两倍心跳间隔没有收到消息，认为连接已断开
            _handleError(EventSourceException('Heartbeat timeout', url: url));
            _scheduleReconnect();
            timer.cancel();
          }
        },
      );
    }
  }

  /// 处理错误
  void _handleError(dynamic error) {
    final exception = error is EventSourceException ? error : EventSourceException(error.toString(), url: url);

    _errorController.add(exception);

    if (_state != EventSourceState.error) {
      _updateState(EventSourceState.error);
    }
  }

  /// 安排重连
  void _scheduleReconnect() {
    if (_state == EventSourceState.closed) {
      return;
    }

    if (_reconnectAttempts >= config.maxReconnectAttempts) {
      _closeWithError('Max reconnect attempts reached');
      return;
    }

    _reconnectAttempts++;
    _updateState(EventSourceState.connecting);

    _reconnectTimer = Timer(
      Duration(milliseconds: config.reconnectInterval),
      () {
        _cleanup();
        _establishConnection();
      },
    );
  }

  /// 更新状态
  void _updateState(EventSourceState newState) {
    if (_state != newState) {
      _state = newState;
      _stateController.add(newState);
    }
  }

  /// 清理资源
  void _cleanup() {
    _subscription?.cancel();
    _subscription = null;

    _request?.abort();
    _request = null;

    _response?.detachSocket();
    _response = null;

    _httpClient?.close(force: true);
    _httpClient = null;

    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;

    _connectionTimer?.cancel();
    _connectionTimer = null;
  }

  /// 关闭连接
  Future<void> close() async {
    if (_state == EventSourceState.closed) {
      return;
    }

    _updateState(EventSourceState.closed);
    _cleanup();

    if (!_eventController.isClosed) {
      await _eventController.close();
    }
    if (!_stateController.isClosed) {
      await _stateController.close();
    }
    if (!_errorController.isClosed) {
      await _errorController.close();
    }
  }

  /// 带错误关闭
  void _closeWithError(String message) {
    _handleError(EventSourceException(message, url: url));
    close();
  }

  /// 析构函数
  void dispose() {
    close();
  }
}

class SSE {
  /// 是否为生产环境
  // static final bool _isProd = false;

  EventSource client(String url, [Map<String, String> headers = const {}]) {
    return EventSource(
      '$Config.sseUrl/${url.replacePrefix('/', '')}',
      config: EventSourceConfig(
        headers: headers,
        reconnectInterval: 5000,
        maxReconnectAttempts: 10,
      ),
    );
  }
}
