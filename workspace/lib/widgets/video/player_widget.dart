import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:provider/provider.dart';

import '../../repositories/foundations/types/base.dart';
import '../../repositories/modules/app/app_model.dart';
import '../../repositories/modules/app/app_provider.dart';
import '../../utils/file.dart';
import '../../utils/functions.dart';
import '../../utils/local_server.dart';
import '../../widgets/hint_widget.dart';
import '../../widgets/webview/webview_base.dart';
import '../../widgets/webview/webview_main_dart.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String url;

  const VideoPlayerWidget({super.key, required this.url});

  @override
  State<VideoPlayerWidget> createState() => VideoPlayerWidgetState();
}

class VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  /// 播放器地址
  String videPlayerWebSevUrl = '';

  /// 错误消息
  String errorMessage = '';

  /// 是否全屏
  bool fullscreen = false;

  final videoPlayerSevId = 'videoPlayer';
  final GlobalKey<WebviewWidgetState> videoPlayerSevKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    loadVideoPlayer().then((url) {
      setState(() => videPlayerWebSevUrl = url);
    }).catchError((e) {
      setState(() => errorMessage = e.message);
    });
  }

  @override
  void dispose() {
    LocalHttpServer.stop(videoPlayerSevId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appBarProvider = context.watch<AppBarProvider>();
    if (!appBarProvider.visible) {
      return Stack(
        children: [
          playerWidget(),
          Row(
            children: [
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: setFullscreen,
              )
            ],
          ),
        ],
      );
    }

    final initWidget = Container(
      color: errorMessage == '' ? Colors.black12 : Colors.red[200],
      child: Center(
        child: errorMessage == ''
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(errorMessage, textAlign: TextAlign.center),
      ),
    );
    return Scaffold(body: Center(child: videPlayerWebSevUrl == '' ? initWidget : playerWidget()));
  }

  Widget playerWidget({int random = 0}) {
    return WebviewWidget(
      key: videoPlayerSevKey,
      url: '$videPlayerWebSevUrl#$random',
      // url: 'http://192.168.50.87:63341/video/index.html', // TODO 测试
      onJavascriptListen: (message) => onJavascriptListen(message),
    );
  }

  void play() {
    // 设置播放地址
    final res = videoPlayerSevKey.currentState?.runJavascript(
      JSMessage(
        type: 'play',
        data: {
          'url': widget.url,
          'playerType': widget.url.toLowerCase().indexOf('webrtc') == 0 ? PlayerTypeLive : PlayerTypeJessibuca,
        },
      ),
    );

    res?.then((_) {
      videoPlayerSevKey.currentState?.setLoading(false);
    }).catchError((e) {
      hintWidget(mounted: mounted, context: context, message: e.message);
    });
  }

  void onJavascriptListen(String message) {
    final jsMsg = WebVideoPlayerMessageModel.fromJsonString(message);
    switch (jsMsg.type) {
      // 播放器加载完成
      case 'videoPlayerLoadedState':
        final loaded = jsMsg.data as bool?;
        if (loaded == true) {
          play();
        }

        break;

      // 播放器全屏
      case 'videoPlayerFullscreen':
        setFullscreen();
        break;

      // 播放器开始截图
      case 'videoPlayerStartScreenshot':
        videoPlayerSevKey.currentState?.runJavascript(
          const JSMessage(
            type: 'exec',
            data: {'scripts': 'onScreenshot()'},
          ),
        );
        break;

      // 播放器截图数据base64
      case 'screenshotData':
        final dataMap = jsMsg.data as Map<String, dynamic>;
        final base64 = dataMap['base64'] as String;
        // 保存图片
        base64ToUint8(base64).then((data) async {
          if (data == null) {
            debugPrint('❌❌ base64 转换失败 data为空');
            return;
          }

          try {
            await saveGalleryPermission();
            await Gal.putImageBytes(data);
            hint('已保存至相册', MessageType.success);
          } catch (e) {
            rethrow;
          }
        }).catchError((e) {
          debugPrint('❌❌ 截图失败 $e');
          hint('截图失败');
        });

        break;

      // 播放器录制
      case 'videoPlayerRecord':
        //  true 开始录制 false 停止录制
        final state = jsMsg.data as bool;
        if (state) return;

        videoPlayerSevKey.currentState?.runJavascript(
          const JSMessage(
            type: 'exec',
            data: {'scripts': 'onVideoRecordStop()'},
          ),
        );

        break;

      // 停止录制
      case 'videoPlayerRecordReceiver':
        final dataMap = jsMsg.data as Map<String, dynamic>;
        final base64 = dataMap['base64'] as String;
        final startAt = dataMap['startAt'] as String;
        final endAt = dataMap['endAt'] as String;

        // 保存视频
        saveBase64(base64String: base64, fileName: '$startAt - $endAt.mp4').then((path) async {
          if (path == null || path == '') {
            debugPrint('❌❌ 视频临时文件保存失败 path为空');
            return;
          }

          try {
            await saveGalleryPermission();
            Gal.putVideo(path);
            hint('已保存至相册', MessageType.success);
          } catch (e) {
            rethrow;
          }
        }).catchError((e) {
          debugPrint('❌❌ 录屏失败 $e');
          hint('录屏失败');
        });

        break;

      default:
        debugPrint('⚠️ ⚠️ ⚠️ Javascript Receive Message: $message');
    }
  }

  void hint(String message, [MessageType type = MessageType.error]) {
    xMessage(context, message: message, type: type);
  }

  void setFullscreen() {
    fullscreen = !fullscreen;
    Provider.of<AppBarProvider>(context, listen: false).setVisible(!fullscreen);
    setImmersiveMode(!fullscreen);
    switchScreenDirection(fullscreen);
  }
}
