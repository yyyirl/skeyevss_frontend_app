import '../../../utils/extensions.dart';

enum APType { pull, pub }

enum ControlType {
  directionLeftTop,
  directionTop,
  directionRightTop,
  directionLeft,
  directionRight,
  directionLeftBottom,
  directionBottom,
  directionRightBottom,
  minifier,
  zoom,
  diaphragm,
  speed,
  stop
}

enum WSMsgType {
  gbsTalkAudioSend('gbs-talk-audio-send'),
  gbsTalkSipPub('gbs-talk-sip-pub'),
  gbsTalkChannelRegister('gbs-talk-channel-register'),
  gbsTalkSipPubState('gbs-talk-sip-pub-state'),
  gbsTalkPubBroadcast('gbs-talk-pub-broadcast'),
  gbsTalkUsageStatusBroadcast('gbs-talk-usage-status-broadcast');

  final String value;

  const WSMsgType(this.value);
}

enum StreamPlayType {
  RTSP('RTSP'),
  RTMP('RTMP'),
  HTTPFLV('HTTP-FLV'),
  WSFLV('WS-FLV'),
  HLS('HLS'),
  HTTPFMP4('HTTP-FMP4'),
  WEBRTC('WEBRTC'),
  webrtcDC('webrtcDC');

  final String value;

  const StreamPlayType(this.value);

  static StreamPlayType? toStreamType(String? from) {
    for (var type in StreamPlayType.values) {
      if (type.value == from) {
        return type;
      }
    }
    return null;
  }

  StreamPlayAddressItemModel? address(StreamPlayAddressesModel? address) {
    switch (this) {
      case RTSP:
        return address?.rtsp;
      case RTMP:
        return address?.rtmp;
      case HTTPFLV:
        return address?.httpFlv;
      case WSFLV:
        return address?.wsFlv;
      case HLS:
        return address?.hls;
      case HTTPFMP4:
        return address?.httpFmp4;
      case WEBRTC:
        return address?.webrtc;
      case webrtcDC:
        return address?.webrtcDC;
    }
  }
}

/// 通道流地址信息（用于播放）
class VideoPlayStreamModel {
  /// 接入协议编号
  final int accessProtocol;

  /// 接入协议名称
  final String accessProtocolName;

  /// 各协议播放地址集合
  final StreamPlayAddressesModel addresses;

  /// 通道 ID
  final String channelID;

  /// 通道名称
  final String channelName;

  /// 通道在线状态
  final bool channelOnlineState;

  /// 设备 ID
  final String deviceID;

  /// 设备名称
  final String deviceName;

  /// 媒体服务器 ID
  final int mediaServerID;

  /// 媒体服务器名称
  final String mediaServerName;

  /// 媒体服务器节点地址
  final String mediaServerNode;

  /// 流名称
  final String streamName;

  /// 主流播放地址
  final String streamUrl;

  VideoPlayStreamModel({
    required this.accessProtocol,
    required this.accessProtocolName,
    required this.addresses,
    required this.channelID,
    required this.channelName,
    required this.channelOnlineState,
    required this.deviceID,
    required this.deviceName,
    required this.mediaServerID,
    required this.mediaServerName,
    required this.mediaServerNode,
    required this.streamName,
    required this.streamUrl,
  });

  /// 从 Map 构造实例
  factory VideoPlayStreamModel.readFromMap(Map<String, dynamic> map) {
    final addressesMap = map['addresses'] as Map<String, dynamic>? ?? {};
    return VideoPlayStreamModel(
      accessProtocol: map['accessProtocol'] ?? 0,
      accessProtocolName: map['accessProtocolName'] ?? '',
      addresses: StreamPlayAddressesModel.readFromMap(addressesMap),
      channelID: map['channelID'] ?? '',
      channelName: map['channelName'] ?? '',
      channelOnlineState: map['channelOnlineState'] ?? false,
      deviceID: map['deviceID'] ?? '',
      deviceName: map['deviceName'] ?? '',
      mediaServerID: map['mediaServerID'] ?? 0,
      mediaServerName: map['mediaServerName'] ?? '',
      mediaServerNode: map['mediaServerNode'] ?? '',
      streamName: map['streamName'] ?? '',
      streamUrl: map['streamUrl'] ?? '',
    );
  }

  /// 转为 Map
  Map<String, dynamic> toMap() {
    return {
      'accessProtocol': accessProtocol,
      'accessProtocolName': accessProtocolName,
      'addresses': addresses.toMap(),
      'channelID': channelID,
      'channelName': channelName,
      'channelOnlineState': channelOnlineState,
      'deviceID': deviceID,
      'deviceName': deviceName,
      'mediaServerID': mediaServerID,
      'mediaServerName': mediaServerName,
      'mediaServerNode': mediaServerNode,
      'streamName': streamName,
      'streamUrl': streamUrl,
    };
  }

  APType apType() {
    switch (accessProtocol) {
      case 2: // RTMP推流
        return APType.pub;
      case 4: // GB28181协议
        return APType.pub;

      case 5: // EHOME协议
        return APType.pub;

      // case 1: // 流媒体源
      // case 3: // ONVIF协议
      default:
        return APType.pull;
    }
  }
}

/// 流播放地址集合
class StreamPlayAddressesModel {
  /// HLS 地址
  final StreamPlayAddressItemModel? hls;

  /// HTTP-FLV 地址
  final StreamPlayAddressItemModel? httpFlv;

  /// HTTP-FMP4 地址
  final StreamPlayAddressItemModel? httpFmp4;

  /// RTMP 地址
  final StreamPlayAddressItemModel? rtmp;

  /// RTSP 地址
  final StreamPlayAddressItemModel? rtsp;

  /// WebRTC (WHEP) 地址
  final StreamPlayAddressItemModel? webrtc;

  /// WebRTC DataChannel 地址
  final StreamPlayAddressItemModel? webrtcDC;

  /// WebSocket-FLV 地址
  final StreamPlayAddressItemModel? wsFlv;

  StreamPlayAddressesModel({
    this.hls,
    this.httpFlv,
    this.httpFmp4,
    this.rtmp,
    this.rtsp,
    this.webrtc,
    this.webrtcDC,
    this.wsFlv,
  });

  /// 从 Map 构造实例
  factory StreamPlayAddressesModel.readFromMap(Map<String, dynamic> map) {
    return StreamPlayAddressesModel(
      hls: _parseAddress(map['hls']),
      httpFlv: _parseAddress(map['httpFlv']),
      httpFmp4: _parseAddress(map['httpFmp4']),
      rtmp: _parseAddress(map['rtmp']),
      rtsp: _parseAddress(map['rtsp']),
      webrtc: _parseAddress(map['webrtc']),
      webrtcDC: _parseAddress(map['webrtcDC']),
      wsFlv: _parseAddress(map['wsFlv']),
    );
  }

  static StreamPlayAddressItemModel? _parseAddress(dynamic value) {
    if (value == null) return null;
    if (value is! Map<String, dynamic>) return null;
    return StreamPlayAddressItemModel.readFromMap(value);
  }

  /// 转为 Map
  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};
    if (hls != null) result['hls'] = hls!.toMap();
    if (httpFlv != null) result['httpFlv'] = httpFlv!.toMap();
    if (httpFmp4 != null) result['httpFmp4'] = httpFmp4!.toMap();
    if (rtmp != null) result['rtmp'] = rtmp!.toMap();
    if (rtsp != null) result['rtsp'] = rtsp!.toMap();
    if (webrtc != null) result['webrtc'] = webrtc!.toMap();
    if (webrtcDC != null) result['webrtcDC'] = webrtcDC!.toMap();
    if (wsFlv != null) result['wsFlv'] = wsFlv!.toMap();
    return result;
  }
}

/// 单个流地址信息
class StreamPlayAddressItemModel {
  /// 协议名称
  final String name;

  /// 完整播放 URL
  final String url;

  StreamPlayAddressItemModel({
    required this.name,
    required this.url,
  });

  /// 从 Map 构造实例
  factory StreamPlayAddressItemModel.readFromMap(Map<String, dynamic> map) {
    return StreamPlayAddressItemModel(
      name: map['name'] ?? '',
      url: map['url'] ?? '',
    );
  }

  /// 转为 Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'url': url,
    };
  }
}

/// 媒体流会话详情
class MediaStreamSessionModel {
  /// 应用名称
  final String appName;

  /// 音频编码格式
  final String audioCodec;

  /// 发布者会话（推流端）
  final MSGroupItemModel? pub;

  /// 回源拉流会话（从上游拉流）
  final MSGroupItemModel? pull;

  /// 向上游推流会话列表（级联推流）
  final List<MSGroupItemModel>? pushs;

  /// 流名称（唯一标识）
  final String streamName;

  /// 订阅者会话列表（拉流客户端）
  final List<MSGroupItemModel> subs;

  /// 视频编码格式
  final String videoCodec;

  /// 视频高度（像素）
  final int videoHeight;

  /// 视频宽度（像素）
  final int videoWidth;

  MediaStreamSessionModel({
    required this.appName,
    required this.audioCodec,
    this.pub,
    this.pull,
    this.pushs,
    required this.streamName,
    required this.subs,
    required this.videoCodec,
    required this.videoHeight,
    required this.videoWidth,
  });

  /// 从 Map 构造实例
  factory MediaStreamSessionModel.readFromMap(Map<String, dynamic> map) {
    final pubMap = map['pub'] as Map<String, dynamic>?;
    final pullMap = map['pull'] as Map<String, dynamic>?;
    final pushsList = map['pushs'] as List?;
    final subsList = map['subs'] as List?;

    return MediaStreamSessionModel(
      appName: map['app_name'] ?? '',
      audioCodec: map['audio_codec'] ?? '',
      pub: pubMap != null ? MSGroupItemModel.readFromMap(pubMap) : null,
      pull: pullMap != null ? MSGroupItemModel.readFromMap(pullMap) : null,
      pushs: pushsList?.map((e) => MSGroupItemModel.readFromMap(e as Map<String, dynamic>)).toList(),
      streamName: map['stream_name'] ?? '',
      subs: (subsList?.map((e) => MSGroupItemModel.readFromMap(e as Map<String, dynamic>)).toList()) ?? [],
      videoCodec: map['video_codec'] ?? '',
      videoHeight: map['video_height'] ?? 0,
      videoWidth: map['video_width'] ?? 0,
    );
  }

  /// 转为 Map（用于调试或转发）
  Map<String, dynamic> toMap() {
    return {
      'app_name': appName,
      'audio_codec': audioCodec,
      'pub': pub?.toMap(),
      'pull': pull?.toMap(),
      'pushs': pushs?.map((e) => e.toMap()).toList(),
      'stream_name': streamName,
      'subs': subs.map((e) => e.toMap()).toList(),
      'video_codec': videoCodec,
      'video_height': videoHeight,
      'video_width': videoWidth,
    };
  }

  String autoConvertBits(VideoPlayStreamModel? videoPlayStreamModel) {
    if (videoPlayStreamModel?.apType() == APType.pub && pub != null && pub!.bitrateKbits > 0) {
      return (pub!.bitrateKbits * 1024).formatBytes();
    }
    if (videoPlayStreamModel?.apType() == APType.pull && pull != null && pull!.bitrateKbits > 0) {
      return (pull!.bitrateKbits * 1024).formatBytes();
    }

    return '-';
  }
}

class MSGroupItemModel {
  final String sessionId;
  final String protocol;
  final String baseType;
  final String remoteAddr;
  final String startTime;
  final int readBytesSum;
  final int wroteBytesSum;
  final double bitrateKbits;
  final double readBitrateKbits;
  final double writeBitrateKbits;

  MSGroupItemModel({
    required this.sessionId,
    required this.protocol,
    required this.baseType,
    required this.remoteAddr,
    required this.startTime,
    required this.readBytesSum,
    required this.wroteBytesSum,
    required this.bitrateKbits,
    required this.readBitrateKbits,
    required this.writeBitrateKbits,
  });

  factory MSGroupItemModel.readFromMap(Map<String, dynamic> map) {
    return MSGroupItemModel(
      sessionId: map['session_id'] ?? '',
      protocol: map['protocol'] ?? '',
      baseType: map['base_type'] ?? '',
      remoteAddr: map['remote_addr'] ?? '',
      startTime: map['start_time'] ?? '',
      readBytesSum: map['read_bytes_sum'] ?? 0,
      wroteBytesSum: map['wrote_bytes_sum'] ?? 0,
      bitrateKbits: (map['bitrate_kbits'] as num?)?.toDouble() ?? 0.0,
      readBitrateKbits: (map['read_bitrate_kbits'] as num?)?.toDouble() ?? 0.0,
      writeBitrateKbits: (map['write_bitrate_kbits'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'session_id': sessionId,
      'protocol': protocol,
      'base_type': baseType,
      'remote_addr': remoteAddr,
      'start_time': startTime,
      'read_bytes_sum': readBytesSum,
      'wrote_bytes_sum': wroteBytesSum,
      'bitrate_kbits': bitrateKbits,
      'read_bitrate_kbits': readBitrateKbits,
      'write_bitrate_kbits': writeBitrateKbits,
    };
  }
}

class DeviceControlRequestParams {
  // 水平移动 正数向左+1 负数向右-1
  int horizontal;

  // 垂直移动 正数+1向上 负数-1向下
  int vertical;

  // 变倍 拉近拉远
  int minifier;

  // 变焦
  int zoom;

  // 光圈
  int diaphragm;

  // 速度
  int speed;

  // 停止
  bool stop;

  // 设备id
  String deviceUniqueId;

  // 通道id
  String channelUniqueId;

  // 主构造函数
  DeviceControlRequestParams({
    this.horizontal = 0,
    this.vertical = 0,
    this.minifier = 0,
    this.zoom = 0,
    this.diaphragm = 0,
    this.speed = 0,
    this.stop = false,
    required this.deviceUniqueId,
    required this.channelUniqueId,
  });

  Map<String, dynamic> toMap() {
    return {
      'horizontal': horizontal,
      'vertical': vertical,
      'minifier': minifier,
      'zoom': zoom,
      'diaphragm': diaphragm,
      'speed': speed,
      'stop': stop,
      'deviceUniqueId': deviceUniqueId,
      'channelUniqueId': channelUniqueId,
    };
  }
}
