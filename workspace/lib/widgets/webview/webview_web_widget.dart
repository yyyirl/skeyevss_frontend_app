import 'dart:html' as html;
import 'dart:ui_web';

import 'package:flutter/material.dart';

import 'webview_base.dart';

class WebviewWebWidget extends WebviewBaseWidget {
  const WebviewWebWidget({
    super.key,
    required super.url,
    super.title = '',
    super.onJavascriptListen,
  });

  @override
  State<WebviewWebWidget> createState() => WebViewWebWidgetState();
}

class WebViewWebWidgetState extends State<WebviewWebWidget> {
  @override
  void initState() {
    super.initState();
    html.window.onMessage.listen((event) {
      final data = event.data;
      if (data is Map && data['type'] == 'jsBridge') {
        widget.onJavascriptListen?.call(data['data']);
      }
    });

    // 发送数据
    // final iframe = html.querySelector('#your-iframe-id') as html.IFrameElement;
    // iframe.contentWindow?.postMessage(
    //   { 'type': 'from_flutter', 'data': 'Hello from Flutter!' },
    //   '*',
    // );
  }

  @override
  Widget build(BuildContext context) {
    final viewType = 'webview_iframe_${Uri.encodeComponent(widget.url)}';

    platformViewRegistry.registerViewFactory(
      viewType,
          (int viewId) => html.IFrameElement()
        ..src = widget.url
        ..style.border = 'none'
        ..width = '100%'
        ..height = '100%',
    );

    final iframe = SizedBox.expand(
      child: HtmlElementView(viewType: viewType),
    );

    if (widget.title != '') {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: iframe,
      );
    } else {
      return iframe;
    }
  }

  Future<dynamic> runJavascript(JSMessage data) async {
    // Web 平台通过 postMessage 与 iframe 通信
    // 注意：这需要 iframe 内的页面支持接收 postMessage
    final iframe = html.document.querySelector('iframe[src*="${widget.url}"]') as html.IFrameElement?;
    if (iframe?.contentWindow != null) {
      iframe!.contentWindow!.postMessage(data.toMap(), '*');
    }
    return null;
  }
}
