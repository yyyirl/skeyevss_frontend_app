import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../repositories/modules/app/app_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../../utils/extensions.dart';
import '../../widgets/hint_widget.dart';
import '../repositories/foundations/model/form_model.dart';
import '../repositories/modules/app/app_rest.dart';
import 'circle_progress_bar_widget.dart';
import 'file_display_widget.dart';

/// 文件上传组件
class FileUploadWidget<T> extends StatefulWidget {
  /// 表单配置项
  final FormItem<T> config;

  /// 整个组件的内边距
  final EdgeInsets padding;

  /// 文件类型
  final List<String>? allowedExtensions;

  /// 文件信息
  final String? fileUrl;
  final File? file;

  const FileUploadWidget({
    super.key,
    required this.config,
    this.fileUrl,
    this.file,
    this.allowedExtensions,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<FileUploadWidget<T>> createState() => FileUploadWidgetState<T>();
}

class FileUploadWidgetState<T> extends State<FileUploadWidget<T>> with SingleTickerProviderStateMixin {
  /// 元素宽高
  final double itemWidthHeight = 60;

  /// 圆角
  final double radius = 10;

  /// 取消上传
  CancelToken? cancelToken;

  /// 文件地址
  String? _fileUrl;

  String? get fileUrl => _fileUrl;

  set fileUrl(String? v) {
    if (v == null || v == '') {
      _fileUrl = v;
      return;
    }

    _fileUrl = '${Config.fileUrl.replaceSuffix('/', '')}/${v.replacePrefix(Config.fileUrl, '').replacePrefix('/', '')}';
  }

  /// 选择的文件
  File? file;

  /// 是否正在上传
  bool isUploading = false;

  /// 上传进度
  double uploadProgress = 0.0;

  @override
  void initState() {
    super.initState();

    fileUrl = widget.fileUrl;
    file = widget.file;
  }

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
            else if (fileUrl != null && fileUrl != '')
              FileDisplayWidget(
                url: fileUrl,
                width: itemWidthHeight,
                height: itemWidthHeight,
                iconSize: 40,
                iconColor: Colors.red,
                borderRadius: radius,
              ),
            // 上传进度条
            if (isUploading && file != null)
              SizedBox(
                width: itemWidthHeight,
                height: itemWidthHeight,
                child: CircleProgressBarWidget(
                  progress: uploadProgress,
                  radius: radius,
                  cancel: cancelUpload,
                ),
              ),
          ],
        ),
        if (file != null || (fileUrl != null && fileUrl != '')) SizedBox(width: 20, height: itemWidthHeight),
        // 选择文件
        if (!isUploading)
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

  /// 选择文件并上传
  Future<void> selectFile() async {
    FilePickerResult? file;
    if (widget.allowedExtensions != null && widget.allowedExtensions!.isNotEmpty) {
      file = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: widget.allowedExtensions!);
    } else {
      file = await FilePicker.platform.pickFiles(type: FileType.any);
    }

    if (file == null) {
      return;
    }

    if (file.files.single.path == null) return;

    this.file = File(file.files.single.path!);
    isUploading = true;
    uploadProgress = 0.0;
    cancelToken = CancelToken();
    refreshState();

    // 开始上传
    try {
      final res = await AppRest.fileUpload(this.file!, cancelToken: cancelToken, onProgress: (int count, int total) {
        if (!mounted) return;
        uploadProgress = count / total;
        refreshState();
      });
      if (res == null) {
        // 上传失败
        hint('上传失败', type: MessageType.warning);
        return;
      }

      // 上传完成
      uploadProgress = 1;
      fileUrl = res;
      refreshState();
      // 设置地址
      widget.config.setValue?.call(res as T);
    } catch (e) {
      hint('上传失败: $e', type: MessageType.warning);
    } finally {
      cancelToken = null;
      Future.delayed(const Duration(seconds: 1)).then((value) {
        isUploading = false;
        uploadProgress = 0.0;
        refreshState();
      });
    }
  }

  /// 取消上传
  void cancelUpload() {
    isUploading = false;
    uploadProgress = 0.0;
    file = null;
    refreshState();

    if (cancelToken != null && !cancelToken!.isCancelled) {
      cancelToken!.cancel('用户取消上传');
      hint('上传已取消');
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
