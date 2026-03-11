import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../constants/base.dart';
import '../../repositories/foundations/model/form_model.dart';
import '../../repositories/foundations/types/base.dart';
import '../../repositories/foundations/websocket/websocket.dart';
import '../../repositories/modules/app/app_provider.dart';
import '../../repositories/modules/app/app_rest.dart';
import '../../repositories/modules/setting/setting_cache.dart';
import '../../repositories/modules/setting/setting_model.dart';
import '../../repositories/modules/theme/theme_provider.dart';
import '../../repositories/modules/video_stream/video_stream_model.dart';
import '../../repositories/modules/video_stream/video_stream_rest.dart';
import '../../utils/audio.dart';
import '../../widgets/video/player_widget.dart';
import '../checkbox_group_widget.dart';
import '../common_widget.dart';
import '../hint_widget.dart';
import '../svg_icon_button_widget.dart';
import '../webview/webview_base.dart';

class StreamPlayWidget extends StatefulWidget {
  /// 设备id
  final String deviceUniqueId;

  /// 通道id
  final String channelUniqueId;

  const StreamPlayWidget({
    super.key,
    required this.deviceUniqueId,
    required this.channelUniqueId,
  });

  @override
  State<StreamPlayWidget> createState() => StreamPlayWidgetState();
}

class StreamPlayWidgetState extends State<StreamPlayWidget> with SingleTickerProviderStateMixin {
  /// style
  final titleStyle = const TextStyle(fontSize: 14, color: Colors.grey);
  final titleSpacer = const SizedBox(width: 10);
  final contentStyle = const TextStyle(fontSize: 15);

  /// 获取分组
  Timer? _fetchStreamInfoTimer;

  /// tab
  late TabController _tabController;

  /// 获取播放地址加载状态
  bool loading = true;

  /// 播放地址
  StreamPlayAddressItemModel? playAddress;

  /// 播放类型
  StreamPlayType _streamType = StreamPlayType.HTTPFLV;

  StreamPlayType get streamType => _streamType;

  set streamType(v) {
    _streamType = v;
  }

  /// 流信息
  MediaStreamSessionModel? streamSession;

  /// 播放信息
  VideoPlayStreamModel? videoStreamInfo;

  /// 系统配置
  SystemConfigModel? get config => SystemConfigCache.instance.get();

  /// speed
  int speed = 5;

  /// websocket
  WS? ws;

  /// 拾音
  RealtimeAudioCapture? realTimeAudio;

  /// sip注册状态
  int talkSipPubState = 0;

  @override
  void initState() {
    super.initState();

    streamType = StreamPlayType.toStreamType(config?.setting.mediaServerVideoPlayAddressType) ?? StreamPlayType.HTTPFLV;
    _tabController = TabController(length: 2, vsync: this);
    fetchPlayAddress();

    final res = WS.shared(
      url: config?.wsUrl ?? '',
      getToken: () async => (await AppRest.wsToken()) ?? '',
      onClose: () {},
    );
    realTimeAudio = RealtimeAudioCapture(
      callback: audioSender,
      hint: hint,
    );

    res.then((res) {
      ws = res;
      // 注册消息处理器
      ws?.receiver({
        // 响应 ------------------------------
        WSMsgType.gbsTalkAudioSend.value: (WSResponse res) {
          if (res.errors != null && res.errors != '') {
            hint(res.msg ?? res.errors!, MessageType.warning);
          }
        },
        WSMsgType.gbsTalkSipPub.value: (WSResponse res) {
          if (res.errors != null && res.errors != '') {
            hint(res.msg ?? res.errors!, MessageType.warning);
          }
        },
        WSMsgType.gbsTalkChannelRegister.value: (WSResponse res) {
          if (res.errors != null && res.errors != '') {
            hint(res.msg ?? res.errors!, MessageType.warning);
          }
        },
        WSMsgType.gbsTalkSipPubState.value: (WSResponse res) {
          if (res.errors != null && res.errors != '') {
            hint(res.msg ?? res.errors!, MessageType.warning);
          }
        },

        // 广播 ------------------------------
        WSMsgType.gbsTalkPubBroadcast.value: (WSResponse res) {
          if (res.errors != null && res.errors != '') {
            hint(res.msg ?? res.errors!, MessageType.warning);
            return;
          }
          talkSipPubState = res.data['state'] as int;
          _setState();
        },
        WSMsgType.gbsTalkUsageStatusBroadcast.value: (WSResponse res) {
          if (res.errors != null && res.errors != '') {
            hint(res.msg ?? res.errors!, MessageType.warning);
            return;
          }
        }
      });
    }).catchError((err) {
      debugPrint('ws 创建失败err: $err');
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fetchStreamInfoTimer?.cancel();
    ws?.cleanup();
    realTimeAudio?.stop();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 播放器
    final videoPlayer = loading || playAddress == null ? loadingWidget : VideoPlayerWidget(url: playAddress!.url);
    if (!context.watch<AppBarProvider>().visible) {
      return Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Center(child: videoPlayer),
          ),
        ],
      );
    }

    return Column(
      children: [
        SizedBox(height: 400, child: Center(child: videoPlayer)),
        SizedBox(
          height: 50,
          child: Row(
            children: [
              const Spacer(),
              SizedBox(
                width: 200,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: false,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelColor: Colors.blue,
                  dividerColor: Colors.transparent,
                  tabs: [const Tab(text: '流信息'), const Tab(text: '设备控制')],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsetsGeometry.symmetric(
              vertical: 10,
              horizontal: 20,
            ),
            child: TabBarView(
              controller: _tabController,
              children: [
                streamInfo(),
                videoControl(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool getSmScreen() => MediaQuery.sizeOf(context).width <= 470;

  Widget streamInfo() {
    Widget streamTypeOptions = emptyWidget;
    if (videoStreamInfo?.addresses != null) {
      streamTypeOptions = CheckboxGroupWidget(
        config: MFormItem(
          value: [streamType],
          setValue: (v) {
            if (v.isEmpty) {
              _setState();
              return;
            }

            streamType = v[v.length - 1];
            loading = true;
            _setState();

            Future.delayed(const Duration(milliseconds: 300)).then((value) {
              playAddress = streamType.address(videoStreamInfo?.addresses);
              loading = false;
              _setState();
            });
          },
          optionParams: OptionParams(options: [
            if (videoStreamInfo?.addresses.rtsp != null) OptionItemModel(label: videoStreamInfo!.addresses.rtsp!.name, value: StreamPlayType.RTSP),
            if (videoStreamInfo?.addresses.rtmp != null) OptionItemModel(label: videoStreamInfo!.addresses.rtmp!.name, value: StreamPlayType.RTMP),
            if (videoStreamInfo?.addresses.httpFlv != null) OptionItemModel(label: videoStreamInfo!.addresses.httpFlv!.name, value: StreamPlayType.HTTPFLV),
            if (videoStreamInfo?.addresses.wsFlv != null) OptionItemModel(label: videoStreamInfo!.addresses.wsFlv!.name, value: StreamPlayType.WSFLV),
            if (videoStreamInfo?.addresses.hls != null) OptionItemModel(label: videoStreamInfo!.addresses.hls!.name, value: StreamPlayType.HLS),
            if (videoStreamInfo?.addresses.httpFmp4 != null) OptionItemModel(label: videoStreamInfo!.addresses.httpFmp4!.name, value: StreamPlayType.HTTPFMP4),
            if (videoStreamInfo?.addresses.webrtc != null) OptionItemModel(label: videoStreamInfo!.addresses.webrtc!.name, value: StreamPlayType.WEBRTC),
            if (videoStreamInfo?.addresses.webrtcDC != null) OptionItemModel(label: videoStreamInfo!.addresses.webrtcDC!.name, value: StreamPlayType.webrtcDC),
          ]),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        spacing: 12,
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsetsGeometry.symmetric(vertical: 18),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Text('Stream Type:', style: titleStyle),
                  ),
                ),
                titleSpacer,
                Expanded(child: streamTypeOptions),
              ],
            ),
          ),
          simpleRow('Player Type:', playAddress?.name != null ? (playAddress?.name.toUpperCase() == 'WEBRTC' ? PlayerTypeLive : PlayerTypeJessibuca) : '-'),
          simpleRow('在线状态:', videoStreamInfo?.channelOnlineState == true ? '在线' : '离线'),
          simpleRow('设备编码:', videoStreamInfo?.deviceID),
          simpleRow('通道编码:', videoStreamInfo?.channelID),
          simpleRow('媒体服务节点:', videoStreamInfo?.mediaServerNode),
          simpleRow('媒体服务名称:', videoStreamInfo?.mediaServerName),
          simpleRow('协议:', videoStreamInfo?.accessProtocolName),
          simpleRow('媒体服务节点:', videoStreamInfo?.mediaServerNode),
          simpleRow('Stream Name:', videoStreamInfo?.streamName, useCopy: true),
          simpleRow('播放地址', playAddress?.url, useCopy: true),
          if (streamSession != null) ...[
            simpleRow('分辨率:', '${streamSession?.videoWidth} x ${streamSession?.videoHeight}'),
            simpleRow('视频编码格式:', '${streamSession?.videoCodec}'),
            simpleRow('音频编码格式:', '${streamSession?.audioCodec}'),
            simpleRow('码率:', streamSession?.autoConvertBits(videoStreamInfo)),
          ],
        ],
      ),
    );
  }

  Widget videoControl() {
    final themeState = Provider.of<ThemeProvider>(context);
    final smScreen = getSmScreen();
    final directionActions = Padding(
      padding: const EdgeInsetsGeometry.all(20),
      child: makeRoundBox(
        size: smScreen ? 160 : 220,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                directionButton(45, ControlType.directionLeftTop, const Offset(10, 10)),
                directionButton(90, ControlType.directionTop, const Offset(0, -10)),
                directionButton(135, ControlType.directionRightTop, const Offset(-10, 10)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                directionButton(0, ControlType.directionLeft, const Offset(-10, 0)),
                makeRoundBox(
                  size: 60,
                  child: SvgIconButtonWidget(
                    iconSize: 30,
                    svgPath: 'assets/svgs/prepare-audio.svg',
                    iconColor: talkSipPubState != 3 ? Colors.grey : null,
                    onPressedDown: () {
                      // 注册sip
                      if (talkSipPubState != 3) {
                        ws?.send(WSMsgType.gbsTalkSipPub.value, data: {
                          'channelUniqueId': widget.channelUniqueId,
                          'deviceUniqueId': widget.deviceUniqueId,
                        });
                        return;
                      }

                      realTimeAudio?.start();
                    },
                    onPressedUp: () {
                      realTimeAudio?.stop();
                    },
                  ),
                ),
                directionButton(180, ControlType.directionRight, const Offset(10, 0)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                directionButton(-45, ControlType.directionLeftBottom, const Offset(10, -10)),
                directionButton(270, ControlType.directionBottom, const Offset(0, 10)),
                directionButton(225, ControlType.directionRightBottom, const Offset(-10, -10)),
              ],
            ),
          ],
        ),
      ),
    );
    final cActions = Column(
      children: [
        Row(
          children: [
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/minifier-1.svg',
              onPressedDown: () => action(ControlType.minifier, 1),
              onPressedUp: () => action(ControlType.stop),
            ),
            const SizedBox(width: 50, child: Center(child: Text('变倍'))),
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/minifier-2.svg',
              onPressedDown: () => action(ControlType.minifier, 0),
              onPressedUp: () => action(ControlType.stop),
            ),
          ],
        ),
        Row(
          children: [
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/zoom-1.svg',
              onPressedDown: () => action(ControlType.zoom, 1),
              onPressedUp: () => action(ControlType.stop),
            ),
            const SizedBox(width: 50, child: Center(child: Text('变焦'))),
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/zoom-2.svg',
              onPressedDown: () => action(ControlType.zoom, -1),
              onPressedUp: () => action(ControlType.stop),
            ),
          ],
        ),
        Row(
          children: [
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/diaphragm-1.svg',
              onPressedDown: () => action(ControlType.diaphragm, 1),
              onPressedUp: () => action(ControlType.stop),
            ),
            const SizedBox(width: 50, child: Center(child: Text('光圈'))),
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/diaphragm-2.svg',
              onPressedDown: () => action(ControlType.diaphragm, -1),
              onPressedUp: () => action(ControlType.stop),
            ),
          ],
        ),
        Row(
          children: [
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/add-1.svg',
              onPressedDown: () => action(ControlType.speed, 1),
              onPressedUp: () => action(ControlType.stop),
            ),
            SizedBox(width: 50, child: Center(child: Text('速度[$speed]', style: const TextStyle()))),
            SvgIconButtonWidget(
              iconColor: themeState.isDarkMode ? Colors.white.withValues(alpha: .7) : null,
              iconSize: 30,
              svgPath: 'assets/svgs/surplus-1.svg',
              onPressedDown: () => action(ControlType.speed, -1),
              onPressedUp: () => action(ControlType.stop),
            ),
          ],
        ),
      ],
    );

    return SingleChildScrollView(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [const Spacer(), directionActions, if (!smScreen) const SizedBox(width: 30), cActions, const Spacer()],
      ),
    );
  }

  void action(ControlType type, [int value = 0]) {
    DeviceControlRequestParams data = DeviceControlRequestParams(
      channelUniqueId: widget.channelUniqueId,
      deviceUniqueId: widget.deviceUniqueId,
      speed: speed,
    );
    switch (type) {
      case ControlType.minifier: // 变倍
        data.minifier = value;
        break;

      case ControlType.zoom: // 变焦
        data.zoom = value;
        break;

      case ControlType.diaphragm: // 光圈
        data.diaphragm = value;
        break;

      case ControlType.speed: // 速度
        speed = speed + value;
        speed = speed >= 10 ? 10 : speed;
        speed = speed <= 1 ? 1 : speed;
        _setState();
        break;

      case ControlType.directionLeftTop:
        data.horizontal = 1;
        data.vertical = 1;
        break;

      case ControlType.directionTop:
        data.vertical = 1;
        break;

      case ControlType.directionRightTop:
        data.horizontal = -1;
        data.vertical = 1;
        break;

      case ControlType.directionLeft:
        data.horizontal = 1;
        break;

      case ControlType.directionRight:
        data.horizontal = -1;
        break;

      case ControlType.directionLeftBottom:
        data.horizontal = 1;
        data.vertical = -1;
        break;

      case ControlType.directionBottom:
        data.vertical = -1;
        break;

      case ControlType.directionRightBottom:
        data.horizontal = -1;
        data.vertical = -1;
        break;

      case ControlType.stop:
        data.stop = true;
        break;
    }

    try {
      VideoStreamRest.controls(data);
    } catch (err) {
      debugPrint('设备控制失败 $err');
    }
  }

  void audioSender(Uint8List data) {
    ws?.send(WSMsgType.gbsTalkSipPub.value, data: {
      'channelUniqueId': widget.channelUniqueId,
      'deviceUniqueId': widget.deviceUniqueId,
      'stream': base64.encode(data),
    });
  }

  Widget directionButton(double rotate, ControlType type, [Offset offset = const Offset(0, 0)]) {
    final smScreen = getSmScreen();
    return Transform.translate(
      offset: offset,
      child: SizedBox(
        child: SvgIconButtonWidget(
          iconSize: smScreen ? 18 : 30,
          svgPath: 'assets/svgs/arrow.svg',
          onPressedDown: () => action(type),
          onPressedUp: () => action(ControlType.stop),
          rotate: rotate,
        ),
      ),
    );
  }

  Widget simpleRow(String title, String? content, {bool useCopy = false}) {
    Widget contentWidget;
    if (useCopy == true && content != null && content != '') {
      contentWidget = makeCopy(
        context,
        content,
        Text(
          content,
          style: const TextStyle(fontSize: 15, color: Colors.blue),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    } else {
      contentWidget = Text(
        content ?? '-',
        style: contentStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return IntrinsicHeight(
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.symmetric(vertical: 0),
            child: Align(
              alignment: Alignment.topCenter,
              child: Text(title, style: titleStyle),
            ),
          ),
          titleSpacer,
          Expanded(child: contentWidget),
        ],
      ),
    );
  }

  void _setState() {
    if (!mounted) return;

    setState(() {});
  }

  /// 获取播放信息
  void fetchPlayAddress() {
    loading = true;
    _setState();

    VideoStreamRest.playAddress(widget.deviceUniqueId, widget.channelUniqueId).then((res) {
      videoStreamInfo = res;
      playAddress = streamType.address(videoStreamInfo?.addresses);
      loading = false;
      _setState();
      fetchStreamInfo();
    }).catchError((err) {
      hint('流媒体获取失败: ${err.message}', MessageType.warning);
    });
  }

  /// 获取流信息
  void fetchStreamInfo() {
    if (videoStreamInfo == null) return;
    _fetchStreamInfoTimer?.cancel();

    VideoStreamRest.streamInfo(videoStreamInfo!.streamName, videoStreamInfo!.mediaServerID).then((res) {
      streamSession = res;
      _setState();
    }).catchError((err) {
      debugPrint('流会话信息获取失败: ${err.message}');
    }).whenComplete(() {
      _fetchStreamInfoTimer = Timer(const Duration(seconds: 3), fetchStreamInfo);
    });
  }

  void hint(String message, MessageType type) {
    xMessage(context, message: message, type: type);
  }
}
