import 'dart:io';

import 'package:flutter/material.dart';

class FileDisplayWidget extends StatelessWidget {
  /// 文件对象
  final File? file;

  /// 文件URL
  final String? url;

  /// 宽度
  final double width;

  /// 高度
  final double height;

  /// 文件类型图标大小
  final double iconSize;

  /// 文件类型图标颜色
  final Color iconColor;

  /// 图片适应方式
  final BoxFit fit;

  /// 错误时显示的组件
  final Widget? errorWidget;

  final double? borderRadius;

  FileDisplayWidget({
    Key? key,
    this.file,
    this.url,
    required this.width,
    required this.height,
    this.iconSize = 32,
    this.borderRadius = 10,
    this.iconColor = Colors.grey,
    this.fit = BoxFit.cover,
    this.errorWidget,
  }) : super(key: key) {
    assert(file != null || url != null, '必须传入 file 或 url');
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius!),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    final fileName = _getFileName();
    if (_isImage(fileName)) {
      return _buildImage();
    }

    return _buildFileIcon(fileName);
  }

  /// 获取文件名
  String? _getFileName() {
    if (file != null) {
      return file!.path.split('/').last;
    } else if (url != null) {
      final uri = Uri.tryParse(url!);
      if (uri != null) {
        return uri.pathSegments.last;
      }
    }
    return null;
  }

  /// 判断是否为图片
  bool _isImage(String? fileName) {
    if (fileName == null) return false;

    final extension = fileName.toLowerCase();
    return extension.endsWith('.jpg') ||
        extension.endsWith('.jpeg') ||
        extension.endsWith('.png') ||
        extension.endsWith('.gif') ||
        extension.endsWith('.bmp') ||
        extension.endsWith('.webp') ||
        extension.endsWith('.svg');
  }

  /// 构建图片显示
  Widget _buildImage() {
    if (file != null) {
      return Image.file(
        file!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => errorWidget ?? _buildErrorWidget(),
      );
    } else if (url != null) {
      return Image.network(
        url!,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => errorWidget ?? _buildErrorWidget(),
      );
    }

    return _buildErrorWidget();
  }

  /// 构建文件图标
  Widget _buildFileIcon(String? fileName) {
    IconData iconData;
    if (fileName == null) {
      iconData = Icons.insert_drive_file;
    } else {
      iconData = _getFileIcon(fileName);
    }

    return Container(
      color: Colors.grey[100],
      child: Center(
        child: Icon(
          iconData,
          size: iconSize,
          color: iconColor,
        ),
      ),
    );
  }

  /// 根据文件类型获取图标
  IconData _getFileIcon(String fileName) {
    final extension = fileName.toLowerCase();
    // PDF 文件
    if (extension.endsWith('.pdf')) {
      return Icons.picture_as_pdf;
    }

    // Word 文档
    if (extension.endsWith('.doc') || extension.endsWith('.docx')) {
      return Icons.description;
    }

    // Excel 文件
    if (extension.endsWith('.xls') || extension.endsWith('.xlsx')) {
      return Icons.table_chart;
    }

    // PPT 文件
    if (extension.endsWith('.ppt') || extension.endsWith('.pptx')) {
      return Icons.slideshow;
    }

    // 文本文件
    if (extension.endsWith('.txt') || extension.endsWith('.md')) {
      return Icons.text_fields;
    }

    // 压缩文件
    if (extension.endsWith('.zip') || extension.endsWith('.rar') || extension.endsWith('.7z')) {
      return Icons.archive;
    }

    // 音频文件
    if (extension.endsWith('.mp3') || extension.endsWith('.wav') || extension.endsWith('.flac')) {
      return Icons.audiotrack;
    }

    // 视频文件
    if (extension.endsWith('.mp4') || extension.endsWith('.avi') || extension.endsWith('.mov')) {
      return Icons.videocam;
    }

    // 其他文件类型使用默认图标
    return Icons.insert_drive_file;
  }

  /// 构建错误显示组件
  Widget _buildErrorWidget() {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Icon(
          Icons.broken_image,
          size: iconSize,
          color: iconColor,
        ),
      ),
    );
  }
}
