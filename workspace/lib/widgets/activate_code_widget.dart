import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../repositories/foundations/types/base.dart';
import '../../widgets/hint_widget.dart';
import 'file_display_widget.dart';

class ActivateCodeWidget<T> extends StatefulWidget {
  final void Function(String val) setValue;

  const ActivateCodeWidget({super.key, required this.setValue});

  @override
  State<ActivateCodeWidget<T>> createState() => ActivateCodeWidgetState<T>();
}

class ActivateCodeWidgetState<T> extends State<ActivateCodeWidget<T>> with SingleTickerProviderStateMixin {
  /// 元素宽高
  final double itemWidthHeight = 60;

  /// 圆角
  final double radius = 10;

  /// 选择的文件
  File? file;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 0,
      runSpacing: 8.0,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // 上传中的文件
            if (file != null)
              FileDisplayWidget(
                file: file!,
                width: itemWidthHeight,
                height: itemWidthHeight,
                iconSize: 40,
                iconColor: Colors.red,
                borderRadius: radius,
              )
          ],
        ),
        if (file != null) SizedBox(width: 20, height: itemWidthHeight),
        // 选择文件
        GestureDetector(
          onTap: selectFile,
          child: DottedBorder(
            padding: const EdgeInsets.all(0),
            borderType: BorderType.RRect,
            radius: Radius.circular(radius),
            dashPattern: const [10, 4],
            strokeCap: StrokeCap.round,
            color: Colors.blue.shade400,
            child: Container(
              width: itemWidthHeight,
              height: itemWidthHeight,
              decoration: BoxDecoration(color: Colors.blue.withValues(alpha: .1), borderRadius: BorderRadius.circular(radius)),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Icon(Icons.cloud_upload, color: Colors.blue, size: 38)],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 选择文件
  Future<void> selectFile() async {
    try {
      FilePickerResult? file = await FilePicker.platform.pickFiles(type: FileType.any);
      if (file == null) {
        return;
      }

      if (file.files.single.path == null) return;

      this.file = File(file.files.single.path!);
      widget.setValue('');

      final content = await this.file?.readAsString();
      if (content != null && content != '') widget.setValue(content);
      refreshState();
    } catch (e) {
      hint('上传失败: $e', type: MessageType.warning);
    }
  }

  void refreshState() {
    if (mounted) setState(() {});
  }

  /// 消息提示
  void hint(String message, {MessageType type = MessageType.warning}) {
    xMessage(context, message: message, type: type);
  }
}
