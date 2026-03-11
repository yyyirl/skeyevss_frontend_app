import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart'; // 👈 官方插件

import 'webview_base.dart';

class WebviewWindowsWidget extends WebviewBaseWidget {
  const WebviewWindowsWidget({
    super.key,
    required super.url,
    super.title = '',
    super.onJavascriptListen,
  });

  @override
  State<WebviewWindowsWidget> createState() => WebviewWindowsWidgetState();
}

class WebviewWindowsWidgetState extends State<WebviewWindowsWidget> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // 初始化 WebViewController
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..loadRequest(Uri.parse(widget.url));

    // 监听来自 WebView 的 JS 消息（通过 window.flutterInAppWebViewController.postMessage）
    _controller.addJavaScriptChannel(
      'flutterReceiveMessage',
      onMessageReceived: (JavaScriptMessage message) {
        // 注意：这里 message.message 是字符串
        widget.onJavascriptListen?.call(message.message);
      },
    );
  }

  @override
  void didUpdateWidget(WebviewWindowsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      _controller.loadRequest(Uri.parse(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final webView = WebViewWidget(
      controller: _controller,
      key: ValueKey('webview_${widget.url}'),
    );

    if (widget.title != '') {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        ),
        body: webView,
      );
    } else {
      return webView;
    }
  }

  @override
  void dispose() {
    // WebViewController 不需要手动 dispose（由 Flutter 自动管理）
    super.dispose();
  }

  /// 从 Dart 向 WebView 中的 JS 发送消息
  Future<void> runJavascript(JSMessage data) async {
    final script = '''
      if (typeof flutterReceiveMessage === 'function') {
        flutterReceiveMessage(${jsonEncode(data.toMap())});
      } else {
        console.log('flutterReceiveMessage not defined');
      }
    ''';
    await _controller.runJavaScript(script);
  }
}
