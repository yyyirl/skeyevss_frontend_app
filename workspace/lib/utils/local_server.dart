import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_static/shelf_static.dart';

class LocalHttpServer {
  static final Map<String, _ServerInfo> _servers = {};

  static Future<String> start({
    required String id,
    required String directoryPath,
    String defaultDocument = 'index.html',
  }) async {
    final _url = getUrl(id);
    if (_url != null) {
      return _url;
    }

    final dir = Directory(directoryPath);
    if (!await dir.exists()) {
      throw FileSystemException('Directory not found: $directoryPath');
    }

    final handler = createStaticHandler(
      directoryPath,
      defaultDocument: defaultDocument,
      serveFilesOutsidePath: false,
    );

    // final server = await shelf_io.serve(handler, InternetAddress.loopbackIPv4, 0);
    final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, 0);
    final url = 'http://localhost:${server.port}';
    _servers[id] = _ServerInfo(server: server, url: url);

    return url;
  }

  /// 获取某个服务器的 URL
  static String? getUrl(String id) {
    return _servers[id]?.url;
  }

  /// 停止指定服务器
  static Future<void> stop(String id) async {
    final info = _servers.remove(id);
    if (info != null) {
      await info.server.close();
    }
  }

  /// 停止所有服务器
  static Future<void> stopAll() async {
    final futures = _servers.keys.map(stop).toList();
    await Future.wait(futures);
    _servers.clear();
  }

  /// 当前是否在运行
  static bool isRunning(String id) {
    return _servers.containsKey(id);
  }
}

class _ServerInfo {
  final HttpServer server;
  final String url;
  _ServerInfo({required this.server, required this.url});
}