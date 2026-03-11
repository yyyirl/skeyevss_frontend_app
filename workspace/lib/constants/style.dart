import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

final inputBorderRadius = BorderRadius.circular(4);

final buttonBorderRadius = BorderRadius.circular(6);

const buttonMinimumSizePrimary = Size(60, 36);
const buttonMinimumSizeSecondary = Size(50, 34);

final blueButtonStyle = ElevatedButton.styleFrom(
  // padding: const EdgeInsets.all(100.0),
  backgroundColor: Colors.blueAccent,
  shape: RoundedRectangleBorder(
    borderRadius: buttonBorderRadius,
  ),
);

final redButtonStyle = ElevatedButton.styleFrom(
  // padding: const EdgeInsets.all(100.0),
  backgroundColor: Colors.red,
  shape: RoundedRectangleBorder(
    borderRadius: buttonBorderRadius,
  ),
);

final greenButtonStyle = ElevatedButton.styleFrom(
  // padding: const EdgeInsets.all(100.0),
  backgroundColor: Colors.green,
  shape: RoundedRectangleBorder(
    borderRadius: buttonBorderRadius,
  ),
);

const formLabelStyle = TextStyle(fontSize: 15, color: Colors.black45);

const Color selectBackground = Colors.white;

const double tableTextFontSize = 14;

final optionTitleStyle = TextStyle(fontSize: tableTextFontSize, color: Colors.grey[600], fontWeight: FontWeight.bold);

const tableTextStyle = TextStyle(fontSize: tableTextFontSize);

const formItemPadding = EdgeInsets.symmetric(vertical: 12.0);

const Color loadingBackgroundColor = CupertinoColors.systemGrey6;
