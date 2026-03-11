import '../../foundations/model/base_model.dart';
import '../../foundations/types/base.dart';
import '../../foundations/types/primary_key_type.dart';

/// 媒体服务器配置项
class MediaServerModel extends XModel {
  /// 主键 ID
  final int id;

  /// 服务器名称
  final String name;

  /// 内网 IP 地址
  final String ip;

  /// 外网 IP 地址
  final String extIP;

  /// 控制端口（如 HTTP API 端口）
  final int port;

  /// 媒体流最小端口（用于 RTP/RTCP 等）
  final int mediaServerStreamPortMin;

  /// 媒体流最大端口
  final int mediaServerStreamPortMax;

  /// 是否为默认服务器：0 否，1 是
  final int isDef;

  /// 启用状态：0 禁用，1 启用
  final int state;

  /// 创建时间（时间戳，秒或毫秒）
  final int createdAt;

  /// 更新时间（时间戳）
  final int updatedAt;

  //////////// 非持久化

  /// 加载状态
  bool loading;

  /// HTTP 监听端口
  final int httpListenPort;

  /// HTTPS 监听端口
  final int httpsListenPort;

  /// 是否启用 RTMP
  final bool rtmpEnable;

  /// RTMP 端口
  final int rtmpPort;

  /// 是否启用 RTSP
  final bool rtspEnable;

  /// RTSP 端口
  final int rtspPort;

  /// 是否启用 WebSocket-RTSP
  final bool wsRtspEnable;

  /// WebSocket-RTSP 端口
  final int wsRtspPort;

  /// 是否启用 WebRTC
  final bool rtcEnable;

  /// WebRTC 是否启用 HTTPS
  final bool rtcEnableHttps;

  /// WebRTC ICE Host NAT 映射 IP 列表
  final List<String> rtcIceHostNatToIps;

  /// 更新回调 URL
  final String onUpdate;

  /// 推流开始回调 URL
  final String onPubStart;

  /// 推流结束回调 URL
  final String onPubStop;

  /// 拉流开始回调 URL
  final String onSubStart;

  /// 拉流结束回调 URL
  final String onSubStop;

  /// 回源拉流开始回调 URL
  final String onRelayPullStart;

  /// 回源拉流结束回调 URL
  final String onRelayPullStop;

  /// RTMP 连接回调 URL
  final String onRtmpConnect;

  /// 服务启动回调 URL
  final String onServerStart;

  /// HLS 生成 TS 片段回调 URL
  final String onHlsMakeTs;

  /// 统计上报回调 URL
  final String onReportStat;

  /// 帧信息上报回调 URL
  final String onReportFrameInfo;

  MediaServerModel({
    required this.id,
    required this.name,
    required this.ip,
    required this.extIP,
    required this.port,
    required this.mediaServerStreamPortMin,
    required this.mediaServerStreamPortMax,
    required this.isDef,
    required this.state,
    required this.createdAt,
    required this.updatedAt,
    this.loading = true,
    required this.httpListenPort,
    required this.httpsListenPort,
    required this.rtmpEnable,
    required this.rtmpPort,
    required this.rtspEnable,
    required this.rtspPort,
    required this.wsRtspEnable,
    required this.wsRtspPort,
    required this.rtcEnable,
    required this.rtcEnableHttps,
    required this.rtcIceHostNatToIps,
    required this.onUpdate,
    required this.onPubStart,
    required this.onPubStop,
    required this.onSubStart,
    required this.onSubStop,
    required this.onRelayPullStart,
    required this.onRelayPullStop,
    required this.onRtmpConnect,
    required this.onServerStart,
    required this.onHlsMakeTs,
    required this.onReportStat,
    required this.onReportFrameInfo,
  });

  MediaServerModel.empty()
      : id = 0,
        name = '',
        ip = '',
        extIP = '',
        port = 0,
        mediaServerStreamPortMin = 15000,
        mediaServerStreamPortMax = 19000,
        isDef = 0,
        state = 0,
        createdAt = 0,
        updatedAt = 0,
        loading = true,
        httpListenPort = 0,
        httpsListenPort = 0,
        rtmpEnable = false,
        rtmpPort = 0,
        rtspEnable = false,
        rtspPort = 0,
        wsRtspEnable = false,
        wsRtspPort = 0,
        rtcEnable = false,
        rtcEnableHttps = false,
        rtcIceHostNatToIps = [],
        onUpdate = '',
        onPubStart = '',
        onPubStop = '',
        onSubStart = '',
        onSubStop = '',
        onRelayPullStart = '',
        onRelayPullStop = '',
        onRtmpConnect = '',
        onServerStart = '',
        onHlsMakeTs = '',
        onReportStat = '',
        onReportFrameInfo = '';

  factory MediaServerModel.readFromMap(Map<String, dynamic> data) {
    final rtcIpsJson = data['rtc_iceHostNatToIps'] as List?;
    return MediaServerModel(
      id: data['id'] ?? 0,
      name: data['name'] ?? '',
      ip: data['ip'] ?? '',
      extIP: data['extIP'] ?? '',
      port: data['port'] ?? 0,
      mediaServerStreamPortMin: data['mediaServerStreamPortMin'] ?? 15000,
      mediaServerStreamPortMax: data['mediaServerStreamPortMax'] ?? 19000,
      isDef: data['isDef'] ?? 0,
      state: data['state'] ?? 0,
      createdAt: data['createdAt'] ?? 0,
      updatedAt: data['updatedAt'] ?? 0,
      loading: data['loading'] ?? true,
      httpListenPort: data['http_listen_port'] ?? 0,
      httpsListenPort: data['https_listen_port'] ?? 0,
      rtmpEnable: data['rtmp_enable'] ?? false,
      rtmpPort: data['rtmp_port'] ?? 0,
      rtspEnable: data['rtsp_enable'] ?? false,
      rtspPort: data['rtsp_port'] ?? 0,
      wsRtspEnable: data['ws_rtsp_enable'] ?? false,
      wsRtspPort: data['ws_rtsp_port'] ?? 0,
      rtcEnable: data['rtc_enable'] ?? false,
      rtcEnableHttps: data['rtc_enable_https'] ?? false,
      rtcIceHostNatToIps: (rtcIpsJson?.map((e) => e as String).toList()) ?? [],
      onUpdate: data['on_update'] ?? '',
      onPubStart: data['on_pub_start'] ?? '',
      onPubStop: data['on_pub_stop'] ?? '',
      onSubStart: data['on_sub_start'] ?? '',
      onSubStop: data['on_sub_stop'] ?? '',
      onRelayPullStart: data['on_relay_pull_start'] ?? '',
      onRelayPullStop: data['on_relay_pull_stop'] ?? '',
      onRtmpConnect: data['on_rtmp_connect'] ?? '',
      onServerStart: data['on_server_start'] ?? '',
      onHlsMakeTs: data['on_hls_make_ts'] ?? '',
      onReportStat: data['on_report_stat'] ?? '',
      onReportFrameInfo: data['on_report_frame_info'] ?? '',
    );
  }

  @override
  PrimaryKeyType getPKValue() {
    return PrimaryKeyType.num(id);
  }

  @override
  String getPrimaryKey() => 'id';

  @override
  String rowFixedLabel() => name;

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'ip': ip,
      'extIP': extIP,
      'port': port,
      'mediaServerStreamPortMin': mediaServerStreamPortMin,
      'mediaServerStreamPortMax': mediaServerStreamPortMax,
      'isDef': isDef,
      'state': state,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'loading': loading,
      'http_listen_port': httpListenPort,
      'https_listen_port': httpsListenPort,
      'rtmp_enable': rtmpEnable,
      'rtmp_port': rtmpPort,
      'rtsp_enable': rtspEnable,
      'rtsp_port': rtspPort,
      'ws_rtsp_enable': wsRtspEnable,
      'ws_rtsp_port': wsRtspPort,
      'rtc_enable': rtcEnable,
      'rtc_enable_https': rtcEnableHttps,
      'rtc_iceHostNatToIps': rtcIceHostNatToIps,
      'on_update': onUpdate,
      'on_pub_start': onPubStart,
      'on_pub_stop': onPubStop,
      'on_sub_start': onSubStart,
      'on_sub_stop': onSubStop,
      'on_relay_pull_start': onRelayPullStart,
      'on_relay_pull_stop': onRelayPullStop,
      'on_rtmp_connect': onRtmpConnect,
      'on_server_start': onServerStart,
      'on_hls_make_ts': onHlsMakeTs,
      'on_report_stat': onReportStat,
      'on_report_frame_info': onReportFrameInfo,
    };
  }

  @override
  List<String> updatableColumns() {
    return [
      'name',
      'ip',
      'extIP',
      'port',
      'mediaServerStreamPortMin',
      'mediaServerStreamPortMax',
    ];
  }

  @override
  MediaServerModel fromMap(Map<String, dynamic> data) => MediaServerModel.readFromMap(data);

  @override
  bool deletable() => true;

  @override
  bool editable() => true;

  @override
  Future<DataValidateResponse> dataValidate(ActionType type) async {
    if (name.trim().isEmpty) {
      return DataValidateResponse.S(false, '服务器名称不能为空');
    }
    if (ip.trim().isEmpty) {
      return DataValidateResponse.S(false, '内网IP不能为空');
    }
    if (port <= 0 || port > 65535) {
      return DataValidateResponse.S(false, '控制端口必须在 1～65535 范围内');
    }
    if (mediaServerStreamPortMin <= 0 || mediaServerStreamPortMax <= 0 || mediaServerStreamPortMin > mediaServerStreamPortMax) {
      return DataValidateResponse.S(false, '媒体流端口范围无效');
    }
    return DataValidateResponse.S(true, '');
  }

  @override
  MediaServerModel copyWith([Map<String, dynamic>? data]) {
    final rtcIpsData = data?['rtc_iceHostNatToIps'] as List?;
    return MediaServerModel(
      id: data?['id'] ?? 0,
      name: data?['name'] ?? '',
      ip: data?['ip'] ?? '',
      extIP: data?['extIP'] ?? '',
      port: data?['port'] ?? 0,
      mediaServerStreamPortMin: data?['mediaServerStreamPortMin'] ?? 15000,
      mediaServerStreamPortMax: data?['mediaServerStreamPortMax'] ?? 19000,
      isDef: data?['isDef'] ?? 0,
      state: data?['state'] ?? 0,
      createdAt: data?['createdAt'] ?? 0,
      updatedAt: data?['updatedAt'] ?? 0,
      loading: data?['loading'] ?? true,
      httpListenPort: data?['http_listen_port'] ?? 0,
      httpsListenPort: data?['https_listen_port'] ?? 0,
      rtmpEnable: data?['rtmp_enable'] ?? false,
      rtmpPort: data?['rtmp_port'] ?? 0,
      rtspEnable: data?['rtsp_enable'] ?? false,
      rtspPort: data?['rtsp_port'] ?? 0,
      wsRtspEnable: data?['ws_rtsp_enable'] ?? false,
      wsRtspPort: data?['ws_rtsp_port'] ?? 0,
      rtcEnable: data?['rtc_enable'] ?? false,
      rtcEnableHttps: data?['rtc_enable_https'] ?? false,
      rtcIceHostNatToIps: (rtcIpsData?.map((e) => e as String).toList()) ?? [],
      onUpdate: data?['on_update'] ?? '',
      onPubStart: data?['on_pub_start'] ?? '',
      onPubStop: data?['on_pub_stop'] ?? '',
      onSubStart: data?['on_sub_start'] ?? '',
      onSubStop: data?['on_sub_stop'] ?? '',
      onRelayPullStart: data?['on_relay_pull_start'] ?? '',
      onRelayPullStop: data?['on_relay_pull_stop'] ?? '',
      onRtmpConnect: data?['on_rtmp_connect'] ?? '',
      onServerStart: data?['on_server_start'] ?? '',
      onHlsMakeTs: data?['on_hls_make_ts'] ?? '',
      onReportStat: data?['on_report_stat'] ?? '',
      onReportFrameInfo: data?['on_report_frame_info'] ?? '',
    );
  }

  @override
  MediaServerModel empty() => MediaServerModel.empty();

  @override
  void updateWithMap(Map<String, dynamic> data) {}
}

/// 媒体服务器会话信息
class MSGroupItemModel {
  /// 会话唯一ID
  final String sessionId;

  /// 协议类型（如 RTMP、RTSP、HLS、WebRTC 等）
  final String protocol;

  /// 基础类型（如 player、publisher、puller、pusher）
  final String baseType;

  /// 远程客户端地址（IP:PORT）
  final String remoteAddr;

  /// 会话开始时间（ISO8601 格式字符串，如 "2025-04-05T10:30:00Z"）
  final String startTime;

  /// 累计读取字节数（从客户端接收的数据量）
  final int readBytesSum;

  /// 累计写入字节数（向客户端发送的数据量）
  final int wroteBytesSum;

  /// 总比特率（kbps）
  final double bitrateKbits;

  /// 读取比特率（kbps，接收方向）
  final double readBitrateKbits;

  /// 写入比特率（kbps，发送方向）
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

  factory MSGroupItemModel.fromMap(Map<String, dynamic> data) {
    return MSGroupItemModel(
      sessionId: data['session_id'] ?? '',
      protocol: data['protocol'] ?? '',
      baseType: data['base_type'] ?? '',
      remoteAddr: data['remote_addr'] ?? '',
      startTime: data['start_time'] ?? '',
      readBytesSum: data['read_bytes_sum'] ?? 0,
      wroteBytesSum: data['wrote_bytes_sum'] ?? 0,
      bitrateKbits: (data['bitrate_kbits'] as num?)?.toDouble() ?? 0.0,
      readBitrateKbits: (data['read_bitrate_kbits'] as num?)?.toDouble() ?? 0.0,
      writeBitrateKbits: (data['write_bitrate_kbits'] as num?)?.toDouble() ?? 0.0,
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

/// 媒体服务器录制/流记录信息
class MSGroupRecordModel {
  /// 文件大小（字节）
  final int fileSize;

  /// 流名称（stream ID）
  final String streamName;

  /// 应用名称（如 live、vod）
  final String appName;

  /// 音频编码格式（如 AAC、G711、OPUS）
  final String audioCodec;

  /// 视频编码格式（如 H264、H265）
  final String videoCodec;

  /// 视频宽度（像素）
  final int videoWidth;

  /// 视频高度（像素）
  final int videoHeight;

  /// 发布者会话（推流端）
  final MSGroupItemModel? pub;

  /// 订阅者会话列表（拉流端）
  final List<MSGroupItemModel> subs;

  /// 回源拉流会话（从上游拉流）
  final MSGroupItemModel? pull;

  /// 向上游推流会话列表（级联推流）
  final List<MSGroupItemModel> pushs;

  MSGroupRecordModel({
    required this.fileSize,
    required this.streamName,
    required this.appName,
    required this.audioCodec,
    required this.videoCodec,
    required this.videoWidth,
    required this.videoHeight,
    this.pub,
    required this.subs,
    this.pull,
    required this.pushs,
  });

  factory MSGroupRecordModel.fromMap(Map<String, dynamic> data) {
    final pubJson = data['pub'] as Map<String, dynamic>?;
    final subsJson = data['subs'] as List?;
    final pullJson = data['pull'] as Map<String, dynamic>?;
    final pushsJson = data['pushs'] as List?;

    return MSGroupRecordModel(
      fileSize: data['file_size'] ?? 0,
      streamName: data['stream_name'] ?? '',
      appName: data['app_name'] ?? '',
      audioCodec: data['audio_codec'] ?? '',
      videoCodec: data['video_codec'] ?? '',
      videoWidth: data['video_width'] ?? 0,
      videoHeight: data['video_height'] ?? 0,
      pub: pubJson != null ? MSGroupItemModel.fromMap(pubJson) : null,
      subs: (subsJson?.map((e) => MSGroupItemModel.fromMap(e as Map<String, dynamic>)).toList()) ?? [],
      pull: pullJson != null ? MSGroupItemModel.fromMap(pullJson) : null,
      pushs: (pushsJson?.map((e) => MSGroupItemModel.fromMap(e as Map<String, dynamic>)).toList()) ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'file_size': fileSize,
      'stream_name': streamName,
      'app_name': appName,
      'audio_codec': audioCodec,
      'video_codec': videoCodec,
      'video_width': videoWidth,
      'video_height': videoHeight,
      'pub': pub?.toMap(),
      'subs': subs.map((e) => e.toMap()).toList(),
      'pull': pull?.toMap(),
      'pushs': pushs.map((e) => e.toMap()).toList(),
    };
  }
}
