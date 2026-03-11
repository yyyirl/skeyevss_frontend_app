import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import 'app_cache.dart';

/// Web 视频播放器消息模型
/// 用于 Web 视频播放器与 Flutter 之间的消息传递
class WebVideoPlayerMessageModel<T> {
  /// 消息类型
  final String type;

  /// 消息数据
  final T data;

  const WebVideoPlayerMessageModel({
    required this.type,
    required this.data,
  });

  /// 从 JSON 字符串创建消息模型
  /// [jsonString] JSON 格式的字符串
  /// 返回解析后的消息模型
  static WebVideoPlayerMessageModel<dynamic> fromJsonString(String jsonString) {
    final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
    return WebVideoPlayerMessageModel<dynamic>(
      type: jsonMap['type'] as String,
      data: jsonMap['data'],
    );
  }

  /// 转换数据类型
  /// 将消息数据转换为指定类型
  /// 返回新的消息模型实例
  WebVideoPlayerMessageModel<R> castData<R>() {
    return WebVideoPlayerMessageModel<R>(type: type, data: data as R);
  }
}

/// 系统配置
class Config {
  static String _env = '';

  /// 配置数据
  static late YamlMap config;

  /// 初始化配置
  static Future<void> init(String env) async {
    final yamlContent = await rootBundle.loadString('lib/flavors/$env.yaml');
    config = loadYaml(yamlContent) as YamlMap;
    _env = env;
  }

  /// API 基础 URL
  // static String get baseUrl => config['base_url'] as String;
  static String get baseUrl {
    return 'http://${ServerHostCache.instance.get()}:${ServerRestPortCache.instance.get()}';
  }

  /// 文件 URL
  // static String get fileUrl => config['file_url'] as String;
  static String get fileUrl {
    return 'http://${ServerHostCache.instance.get()}:${ServerWebPortCache.instance.get()}/x-assets/';
  }

  /// 事件订阅
  // static String get sseUrl => config['sse_url'] as String;
  static String get sseUrl {
    return 'http://${ServerHostCache.instance.get()}:${ServerWebPortCache.instance.get()}';
  }

  /// 请求超时时间（秒）
  static int get timeout => config['timeout'] as int? ?? 10;

  // 是否打印请求参数
  static bool get printRequest => config['print_rest_request'] as bool? ?? false;

  // 默认接口端口
  static int get defaultRestPort => config['default_rest_port'] as int? ?? 11011;

  // 默认代理端口
  static int get defaultWebPort => config['default_web_port'] as int? ?? 11004;

  /// 是否生产环境
  static bool get isProd => _env == 'prod';

  /// 获取其他配置项
  static dynamic get(String key, {dynamic defaultValue}) {
    return config[key] ?? defaultValue;
  }
}

class UploadItem {
  final String path;
  final String url;

  const UploadItem({required this.path, required this.url});
}

/// 系统监控数据快照
class SystemSnapshot {
  /// 设备统计信息
  final DeviceStatistics deviceStatistics;

  /// 磁盘使用情况列表
  final List<DiskUsageItem> diskUsage;

  /// 硬件资源时序采样数据（按时间顺序）
  final List<HardwareItem> hardware;

  /// 服务进程状态采样（每个采样点包含多个服务）
  final List<List<ServiceStatusItem>> services;

  /// 总内存大小（MB）
  final int memTotal;

  SystemSnapshot({
    required this.deviceStatistics,
    required this.diskUsage,
    required this.hardware,
    required this.services,
    required this.memTotal,
  });

  factory SystemSnapshot.fromMap(Map<String, dynamic> data) {
    final deviceStats = data['deviceStatistics'] as Map<String, dynamic>? ?? {};
    final diskUsageList = (data['diskUsage'] as List?) ?? [];
    final hardwareList = (data['hardware'] as List?) ?? [];
    final servicesList = (data['services'] as List?) ?? [];
    final memTotal = data['memTotal'] as int? ?? 0;

    return SystemSnapshot(
      deviceStatistics: DeviceStatistics.fromMap(deviceStats),
      diskUsage: diskUsageList.map((e) => DiskUsageItem.fromMap(e as Map<String, dynamic>)).toList(),
      hardware: hardwareList.map((e) => HardwareItem.fromMap(e as Map<String, dynamic>)).toList(),
      services: servicesList.map((sample) {
        final serviceList = (sample as List?) ?? [];
        return serviceList.map((s) => ServiceStatusItem.fromMap(s as Map<String, dynamic>)).toList();
      }).toList(),
      memTotal: memTotal,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'deviceStatistics': deviceStatistics.toMap(),
      'diskUsage': diskUsage.map((e) => e.toMap()).toList(),
      'hardware': hardware.map((e) => e.toMap()).toList(),
      'services': services.map((sample) => sample.map((s) => s.toMap()).toList()).toList(),
      'memTotal': memTotal,
    };
  }
}

/// 设备统计信息
class DeviceStatistics {
  /// 在线通道数
  final int channelOnlineCount;

  /// 离线通道数
  final int channelOfflineCount;

  /// 在线设备数
  final int deviceOnlineCount;

  /// 离线设备数
  final int deviceOfflineCount;

  /// 接入协议分组统计（key: 协议ID, value: 设备数）
  /// 例如: {1: 1, 4: 2} 表示协议1有1台，协议4有2台
  final Map<int, int> accessProtocolGroup;

  DeviceStatistics({
    required this.channelOnlineCount,
    required this.channelOfflineCount,
    required this.deviceOnlineCount,
    required this.deviceOfflineCount,
    required this.accessProtocolGroup,
  });

  factory DeviceStatistics.fromMap(Map<String, dynamic> data) {
    final protocolGroupData = data['accessProtocolGroup'] as Map<String, dynamic>? ?? {};
    final protocolGroup = <int, int>{};
    protocolGroupData.forEach((key, value) {
      protocolGroup[int.parse(key)] = value as int;
    });

    return DeviceStatistics(
      channelOnlineCount: data['channelOnlineCount'] ?? 0,
      channelOfflineCount: data['channelOfflineCount'] ?? 0,
      deviceOnlineCount: data['deviceOnlineCount'] ?? 0,
      deviceOfflineCount: data['deviceOfflineCount'] ?? 0,
      accessProtocolGroup: protocolGroup,
    );
  }

  Map<String, dynamic> toMap() {
    final protocolGroupData = <String, int>{};
    accessProtocolGroup.forEach((key, value) {
      protocolGroupData[key.toString()] = value;
    });
    return {
      'channelOnlineCount': channelOnlineCount,
      'channelOfflineCount': channelOfflineCount,
      'deviceOnlineCount': deviceOnlineCount,
      'deviceOfflineCount': deviceOfflineCount,
      'accessProtocolGroup': protocolGroupData,
    };
  }
}

/// 磁盘使用情况
class DiskUsageItem {
  /// 设备路径
  final String device;

  /// 挂载点
  final String mountpoint;

  /// 文件系统类型
  final String fstype;

  /// 总字节数
  final int totalBytes;

  /// 已用字节数
  final int usedBytes;

  /// 剩余字节数
  final int freeBytes;

  /// 使用百分比（0～100）
  final double usedPercent;

  DiskUsageItem({
    required this.device,
    required this.mountpoint,
    required this.fstype,
    required this.totalBytes,
    required this.usedBytes,
    required this.freeBytes,
    required this.usedPercent,
  });

  factory DiskUsageItem.fromMap(Map<String, dynamic> data) {
    return DiskUsageItem(
      device: data['device'] ?? '',
      mountpoint: data['mountpoint'] ?? '',
      fstype: data['fstype'] ?? '',
      totalBytes: data['total_bytes'] ?? 0,
      usedBytes: data['used_bytes'] ?? 0,
      freeBytes: data['free_bytes'] ?? 0,
      usedPercent: (data['used_percent'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'device': device,
      'mountpoint': mountpoint,
      'fstype': fstype,
      'total_bytes': totalBytes,
      'used_bytes': usedBytes,
      'free_bytes': freeBytes,
      'used_percent': usedPercent,
    };
  }
}

/// 硬件资源采样（单个时间点）
class HardwareItem {
  /// CPU 使用率（百分比）
  final double cpu;

  /// 内存信息
  final MemoryInfoItem mem;

  /// 网络速率（KB/s）
  final NetworkRateItem network;

  /// 错误消息（通常为空）
  final String msg;

  /// 时间戳（毫秒）
  final int timestamp;

  HardwareItem({
    required this.cpu,
    required this.mem,
    required this.network,
    required this.msg,
    required this.timestamp,
  });

  factory HardwareItem.fromMap(Map<String, dynamic> data) {
    return HardwareItem(
      cpu: (data['cpu'] as num?)?.toDouble() ?? 0.0,
      mem: MemoryInfoItem.fromMap(data['mem'] as Map<String, dynamic>? ?? {}),
      network: NetworkRateItem.fromMap(data['network'] as Map<String, dynamic>? ?? {}),
      msg: data['msg'] ?? '',
      timestamp: data['timestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cpu': cpu,
      'mem': mem.toMap(),
      'network': network.toMap(),
      'msg': msg,
      'timestamp': timestamp,
    };
  }
}

/// 内存信息
class MemoryInfoItem {
  /// 总内存（MB）
  final int total;

  /// 已用内存（MB）
  final int used;

  /// 空闲内存（MB）
  final int free;

  MemoryInfoItem({required this.total, required this.used, required this.free});

  factory MemoryInfoItem.fromMap(Map<String, dynamic> data) {
    return MemoryInfoItem(
      total: data['total'] ?? 0,
      used: data['used'] ?? 0,
      free: data['free'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {'total': total, 'used': used, 'free': free};
}

/// 网络速率
class NetworkRateItem {
  /// 下载速率
  final double downRate;

  /// 上传速率
  final double upRate;

  NetworkRateItem({required this.downRate, required this.upRate});

  factory NetworkRateItem.fromMap(Map<String, dynamic> data) {
    return NetworkRateItem(
      downRate: (data['downRate'] as num?)?.toDouble() ?? 0.0,
      upRate: (data['upRate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {'downRate': downRate, 'upRate': upRate};
  }
}

/// 服务进程状态
class ServiceStatusItem {
  /// CPU 使用率（百分比）
  final double cpu;

  /// 内存占用（MB）
  final int mem;

  /// 状态消息（正常时为空，异常时为乱码或错误信息）
  final String msg;

  /// 服务名称
  final String name;

  /// 时间戳（毫秒）
  final int timestamp;

  ServiceStatusItem({
    required this.cpu,
    required this.mem,
    required this.msg,
    required this.name,
    required this.timestamp,
  });

  factory ServiceStatusItem.fromMap(Map<String, dynamic> data) {
    return ServiceStatusItem(
      cpu: (data['cpu'] as num?)?.toDouble() ?? 0.0,
      mem: data['mem'] ?? 0,
      msg: data['msg'] ?? '',
      name: data['name'] ?? '',
      timestamp: data['timestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cpu': cpu,
      'mem': mem,
      'msg': msg,
      'name': name,
      'timestamp': timestamp,
    };
  }
}

/// 系统信息响应
class SystemInfoResp {
  /// 服务启动时间（时间戳，单位：毫秒或秒）
  final int sevStartTime;

  /// 服务器当前时间（时间戳）
  final int sevTime;

  /// 构建版本号（如 v1.2.3）
  final String buildVersion;

  /// 运行环境（操作系统信息）
  final String osEnvironment;

  /// 磁盘序列号（设备唯一码）
  final String diskSerialCode;

  /// 总通道数量
  final int channel;

  /// 在线通道数量
  final int channelOnline;

  /// 是否永久授权（true 表示不限时）
  final bool? unlimited;

  /// 剩余授权天数（若 unlimited 为 false 时有效）
  final int? days;

  SystemInfoResp({
    required this.sevStartTime,
    required this.sevTime,
    required this.buildVersion,
    required this.osEnvironment,
    required this.diskSerialCode,
    required this.channel,
    required this.channelOnline,
    this.unlimited,
    this.days,
  });

  factory SystemInfoResp.fromMap(Map<String, dynamic> map) {
    return SystemInfoResp(
      sevStartTime: map['sevStartTime'] ?? 0,
      sevTime: map['sevTime'] ?? 0,
      buildVersion: map['buildVersion'] ?? '',
      osEnvironment: map['osEnvironment'] ?? '',
      diskSerialCode: map['diskSerialCode'] ?? '',
      channel: map['channel'] ?? 0,
      channelOnline: map['channelOnline'] ?? 0,
      unlimited: map['unlimited'] as bool?,
      days: map['days'] as int?,
    );
  }

  /// 转为 Map
  Map<String, dynamic> toMap() {
    return {
      'sevStartTime': sevStartTime,
      'sevTime': sevTime,
      'buildVersion': buildVersion,
      'osEnvironment': osEnvironment,
      'diskSerialCode': diskSerialCode,
      'channel': channel,
      'channelOnline': channelOnline,
      if (unlimited != null) 'unlimited': unlimited,
      if (days != null) 'days': days,
    };
  }

  bool get isExpired {
    if (unlimited == true) return false;
    return days != null ? days! <= 0 : true;
  }

  /// 获取授权状态描述
  String get licenseStatus {
    if (unlimited == true) {
      return '永久授权';
    } else if (days != null) {
      return '剩余 $days 天';
    } else {
      return '未知';
    }
  }
}
