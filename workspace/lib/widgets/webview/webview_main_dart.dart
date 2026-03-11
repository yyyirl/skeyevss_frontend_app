import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constants/base.dart';
import 'base_universal_webview.dart';
import 'webview_base.dart';
import 'webview_mobile_mac_widget.dart';
import 'webview_windows_widget.dart';

class WebviewWidget extends WebviewBaseWidget {
  const WebviewWidget({
    super.key,
    required super.url,
    super.title = '',
    super.onJavascriptListen,
  });

  @override
  State<WebviewWidget> createState() => WebviewWidgetState();
}

class WebviewWidgetState extends State<WebviewWidget> {
  final GlobalKey<WebViewWebWidgetState> webviewWebWidgetKey = GlobalKey();
  final GlobalKey<WebViewMobileWidgetState> webViewMobileWidgetKey = GlobalKey();
  final GlobalKey<WebviewWindowsWidgetState> webviewWindowsWidgetKey = GlobalKey();

  bool _isLoading = true;

  late final _loadWidget = Container(
    color: Colors.black38,
    child: const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (isWeb) {
      return Stack(
        children: [
          WebviewWebWidget(
            key: webviewWebWidgetKey,
            url: widget.url,
            title: widget.title,
            onJavascriptListen: widget.onJavascriptListen,
          ),
          if (_isLoading) _loadWidget,
        ],
      );
    } else if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      return Stack(
        children: [
          WebViewMobileWidget(
            key: webViewMobileWidgetKey,
            url: widget.url,
            title: widget.title,
            onJavascriptListen: widget.onJavascriptListen,
          ),
          if (_isLoading) _loadWidget,
        ],
      );
    } else if (Platform.isWindows) {
      return Stack(
        children: [
          WebviewWindowsWidget(
            key: webviewWindowsWidgetKey,
            url: widget.url,
            title: widget.title,
            onJavascriptListen: widget.onJavascriptListen,
          ),
          if (_isLoading) _loadWidget,
        ],
      );
    } else if (Platform.isLinux) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _launchInBrowser(widget.url);
      });
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Opening in system browser...'),
            ],
          ),
        ),
      );
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _launchInBrowser(widget.url);
      });
      return const SizedBox();
    }
  }

  void setLoading([bool loading = false]) {
    setState(() => _isLoading = loading);
  }

  Future<void> _launchInBrowser(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $url')),
        );
      }
    }
  }

  Future<dynamic> runJavascript(JSMessage data) async {
    if (kIsWeb) {
      return webviewWebWidgetKey.currentState?.runJavascript(data);
    } else if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      return webViewMobileWidgetKey.currentState?.runJavascript(data);
    } else if (Platform.isWindows) {
      return webviewWindowsWidgetKey.currentState?.runJavascript(data);
    }
  }
}
