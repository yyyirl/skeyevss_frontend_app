import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'webview_base.dart';

class WebViewMobileWidget extends WebviewBaseWidget {
  const WebViewMobileWidget({
    super.key,
    required super.url,
    super.title = '',
    super.onJavascriptListen,
  });

  @override
  State<WebViewMobileWidget> createState() => WebViewMobileWidgetState();
}

class WebViewMobileWidgetState extends State<WebViewMobileWidget> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url))
      ..addJavaScriptChannel(
        'FlutterHandler',
        onMessageReceived: (JavaScriptMessage message) {
          widget.onJavascriptListen?.call(message.message);
        },
      );
  }

  @override
  void didUpdateWidget(WebViewMobileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      _controller.loadRequest(Uri.parse(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final webView = WebViewWidget(
      key: ValueKey('webview_${widget.url}'),
      controller: _controller,
    );

    if (widget.title != '') {
      return Scaffold(appBar: AppBar(title: Text(widget.title)), body: webView);
    }

    return webView;
  }

  Future<dynamic> runJavascript(JSMessage data) async {
    return _controller.runJavaScript(
      'flutterReceiveMessage(${jsonEncode(data.toMap())})',
    );
  }
}
