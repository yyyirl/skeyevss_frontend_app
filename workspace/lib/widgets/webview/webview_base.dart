import 'package:flutter/material.dart';

typedef WebviewJavascriptCallback = void Function(dynamic message);

typedef PlayerType = String;

const PlayerTypeJessibuca = 'jessibuca';
const PlayerTypeLive = 'live';

class JSMessage {
  final String type;
  final Map<String, dynamic> data;


  const JSMessage({
    required this.type,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': this.type,
      'data': this.data,
    };
  }

  factory JSMessage.fromMap(Map<String, dynamic> map) {
    return JSMessage(
      type: map['type'] as String,
      data: map['data'] as Map<String, dynamic>,
    );
  }
}

abstract class WebviewBaseWidget extends StatefulWidget {
  final String url;
  final String title;
  final WebviewJavascriptCallback? onJavascriptListen;

  const WebviewBaseWidget({
    super.key,
    required this.url,
    this.title = '',
    this.onJavascriptListen,
  });
}
