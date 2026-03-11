import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle, AssetManifest;
import 'package:gal/gal.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../constants/base.dart';
import 'local_server.dart';

// 运行中任务缓存 按 cacheKey 隔离
final Map<String, Future<String>> _loadLocalHtmlPathTasks = {};

Future<String> loadLocalHtmlPath(
  String cacheKey,
  String assetPrefix,
  String tmpSubDir, {
  bool useCache = true,
}) async {
  // 检查是否有正在运行的任务
  var existingTask = _loadLocalHtmlPathTasks[cacheKey];
  if (existingTask != null) {
    // 等待上一次完成并返回结果
    return await existingTask;
  }

  // 创建新任务
  final completer = Completer<String>();
  _loadLocalHtmlPathTasks[cacheKey] = completer.future;

  try {
    final result = await _doLoadLocalHtmlPathWork(cacheKey, assetPrefix, tmpSubDir, useCache);
    completer.complete(result);
    return result;
  } catch (e, st) {
    completer.completeError(e, st);
    rethrow;
  } finally {
    // defer
    _loadLocalHtmlPathTasks.remove(cacheKey);
  }
}

Future<String> _doLoadLocalHtmlPathWork(
  String cacheKey,
  String assetPrefix,
  String tmpSubDir,
  bool useCache,
) async {
  final normalizedPrefix = assetPrefix.endsWith('/') ? assetPrefix : '$assetPrefix/';
  final tempDir = await getTemporaryDirectory();
  final destBaseDir = path.join(tempDir.path, tmpSubDir);
  final destBaseDirObj = Directory(destBaseDir);

  // 缓存完成标记文件
  final cacheCompleteFile = File(path.join(destBaseDir, cacheKey));
  if (useCache && await destBaseDirObj.exists() && await cacheCompleteFile.exists()) {
    return destBaseDir;
  }

  // 清理旧内容 无论是否部分存在
  if (await destBaseDirObj.exists()) {
    await destBaseDirObj.delete(recursive: true);
  }
  await destBaseDirObj.create(recursive: true);

  final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final assetPaths = assetManifest.listAssets();

  // 过滤出以 normalizedPrefix 开头的 assets
  final filteredAssets = assetPaths.where((assetPath) {
    return assetPath.startsWith(normalizedPrefix);
  }).toList();

  // 如果没有匹配的 assets 直接返回
  if (filteredAssets.isEmpty) {
    await cacheCompleteFile.writeAsString('empty');
    return destBaseDir;
  }

  for (final assetPath in filteredAssets) {
    final fileName = path.basename(assetPath);
    if (fileName.startsWith('.') || fileName.toLowerCase() == 'thumbs.db') {
      continue;
    }

    final relativePath = assetPath.startsWith('assets/') ? assetPath.substring('assets/'.length) : assetPath;
    final destPath = path.join(destBaseDir, relativePath);
    final destFile = File(destPath);

    await destFile.parent.create(recursive: true);

    try {
      // 尝试作为文本加载
      final content = await rootBundle.loadString(assetPath);
      await destFile.writeAsString(content, flush: true);
    } catch (e) {
      // 如果是二进制 如图片、字体 按字节加载
      if (e is FormatException) {
        final data = await rootBundle.load(assetPath);
        await destFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
      } else {
        rethrow;
      }
    }
  }

  // 写入缓存完成标记
  await cacheCompleteFile.writeAsString(DateTime.now().toIso8601String());
  return destBaseDir;
}

// 加载视频播放器静态文件
Future<String> loadVideoPlayer({bool useCache = true}) async {
  return loadLocalHtmlPath('.cache_video_player_html', 'assets/web/video', 'video_player_web', useCache: false).then((dir) {
    return LocalHttpServer.start(
      id: videoPlayerSevId,
      directoryPath: '$dir/web/video',
      defaultDocument: 'index.html',
    );
  });
}

// 枚举：目录类型
enum DirectoryType {
  temporary,
  documents,
}

/// 将 Base64 字符串保存为文件
///
/// [base64String]：完整的 Base64 字符串（可包含 data URL 前缀，如 "data:video/mp4;base64,..."）
/// [fileName]：保存的文件名（建议带扩展名，如 "video.mp4"）
/// [directory]：保存目录类型，默认为临时目录（TemporaryDirectory）
/// [prefix]：类型
///
/// 返回保存后的文件路径（String），失败返回 null
Future<String?> saveBase64({
  required String base64String,
  required String fileName,
  DirectoryType directory = DirectoryType.temporary,
  String prefix = 'data:application/octet-stream',
}) async {
  try {
    // 去除 data URL 前缀
    String cleanBase64 = base64String;
    if (base64String.startsWith(prefix)) {
      final parts = base64String.split(',');
      if (parts.length > 1) {
        cleanBase64 = parts[1];
      }
    }

    // 解码 Base64 为 Uint8List
    final bytes = base64Decode(cleanBase64);

    // 获取目标目录
    late Directory dir;
    switch (directory) {
      case DirectoryType.temporary:
        dir = await getTemporaryDirectory();
        break;

      case DirectoryType.documents:
        dir = await getApplicationDocumentsDirectory();
        break;
    }

    // 构建完整文件路径
    final filePath = path.join(dir.path, fileName);
    final file = File(filePath);

    // 写入文件
    await file.writeAsBytes(bytes);

    return filePath;
  } catch (e) {
    debugPrint('保存 Base64 文件失败: $e');
    return null;
  }
}

// // 保存图片
// saveBase64Image(
//   base64String: base64,
//   fileName: '${DateTime.now().toStandardString()}.$ext',
// ).then((filepath) {
//   debugPrint('filepath: $filepath');
//   if (filepath != null) {
//     // 保存相册
//     Gal.putVideo('$filepath');
//   }
// }).catchError((e) {
//   debugPrint('❌❌ 截图失败 $e');
// });

/// 解码 Base64 为 Uint8List
Future<Uint8List?> base64ToUint8(String base64String) async {
  try {
    // 去除 data URL 前缀
    String cleanBase64 = base64String;
    if (base64String.startsWith('data:image')) {
      final parts = base64String.split(',');
      if (parts.length > 1) {
        cleanBase64 = parts[1];
      }
    }

    // 解码 Base64 为 Uint8List
    return base64Decode(cleanBase64);
  } catch (e) {
    debugPrint('Base64转换失败: $e');
    return null;
  }
}

/// gal权限
Future<void> saveGalleryPermission() async {
  // 检查权限
  bool hasPermission = await Gal.hasAccess();
  if (!hasPermission) {
    hasPermission = await Gal.requestAccess();
    if (!hasPermission) {
      throw UnimplementedError('用户拒绝了权限');
    }
  }
}