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
  Widget build(BuildContext context) {
    // 理论上这个 widget 不应在非 Web 平台被使用
    // 如果误用，显示错误提示
    return Container(
      color: Colors.red[200],
      child: const Center(
        child: Text(
          'WebViewWebWidget is only available on Web!',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Future<dynamic> runJavascript(JSMessage data) async {

  }
}
