import '../../foundations/rest/rest.dart';
import 'video_stream_model.dart';

class VideoStreamRest {
  /// 获取播放地址
  static Future<VideoPlayStreamModel?> playAddress(String deviceUniqueId, String channelUniqueId, [int speed = 8, bool https = false]) {
    return Rest.post<VideoPlayStreamModel, VideoPlayStreamModel, Map<String, dynamic>>(
      '/internal/vss/video/stream',
      data: {
        'deviceUniqueId': deviceUniqueId,
        'channelUniqueId': channelUniqueId,
        'speed': speed,
        'https': https,
      },
      dataParser: VideoPlayStreamModel.readFromMap,
    );
  }

  /// 获取播放地址
  static Future<MediaStreamSessionModel?> streamInfo(String stream_name, int mediaServerId) {
    return Rest.get<MediaStreamSessionModel, MediaStreamSessionModel, Map<String, dynamic>>(
      '/internal/vss/video/stream/$mediaServerId/$stream_name',
      dataParser: MediaStreamSessionModel.readFromMap,
    );
  }

  /// 设备控制
  static Future<bool?> controls(DeviceControlRequestParams data) {
    return Rest.postWithBoolResponse(
      '/internal/vss/device-control?t=${data.stop ? 'stop' : 'start'}',
      data: data.toMap(),
    );
  }
}
