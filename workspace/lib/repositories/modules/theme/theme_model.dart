import 'package:flutter/material.dart';

import '../../foundations/model/base_model.dart';

class ThemeModel extends BaseModel {
  final ThemeMode mode;

  ThemeModel({
    required this.mode,
  });

  factory ThemeModel.readFromMap(Map<String, dynamic> json) {
    return ThemeModel(mode: parseString(json['mode']));
  }

  static ThemeMode parseString(String? themeString) {
    if (themeString == null) return ThemeMode.system;

    switch (themeString) {
      case 'ThemeMode.light':
      case 'light':
      case '0':
        return ThemeMode.light;

      case 'ThemeMode.dark':
      case 'dark':
      case '1':
        return ThemeMode.dark;

      case 'ThemeMode.system':
      case 'system':
      case '2':
      default:
        return ThemeMode.system;
    }
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'mode': mode.toString(),
    };
  }

  @override
  ThemeModel fromMap(Map<String, dynamic> data) => ThemeModel.readFromMap(data);
}
