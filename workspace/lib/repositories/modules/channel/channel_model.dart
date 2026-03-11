import '../../../utils/functions.dart';
import '../../foundations/model/base_model.dart';
import '../../foundations/rest/rest_model.dart';
import '../../foundations/types/base.dart';
import '../../foundations/types/primary_key_type.dart';

class ChannelModel extends XModel {
  /// 主键
  final int id;

  /// 设备id
  final String deviceUniqueId;

  /// 通道id
  final String uniqueId;

  /// 原始id
  final String originalChannelUniqueId;

  /// 通道名称
  String name;

  /// 自定义标签
  String label;

  /// 级联通道id
  final String cascadeChannelUniqueId;

  /// 级联父级(分组/设备/平台)id
  final String cascadeDepUniqueId;

  /// 是否是级联设备(本机级联) 1 是
  final int isCascade;

  /// 摄像机云台类型：0-未知 1-球机，2-半球，3-固定枪机，4-遥控枪机 （是设备的情况下有效）
  final int ptzType;

  /// 接入码流地址,ONVIF和流媒体源接入设备有效
  String streamUrl;

  /// cdn开启状态 0 未开启 1 开启
  int cdnState;

  /// cdn地址
  String cdnUrl;

  /// 通道经度
  double longitude;

  /// 通道纬度
  double latitude;

  /// 按需直播 0 未开启 1 开启
  int onDemandLiveState;

  /// 开启音频: 0 未开启 1 开启
  int audioState;

  /// 是否转码 0 未开启 1 开启
  int transCodedState;

  /// 上线时间
  final int onlineAt;

  /// 在线状态: 0 不在线 1 在线
  final int online;

  /// 流状态: 0 没有流 1 正在拉流或者推流(区分推流和拉流)
  final int streamState;

  /// 视频录制中
  final int recordingState;

  /// 当前流正在使用的media server id
  final int streamMSId;

  /// 当前通道父级目录id
  final String parentID;

  /// 设备是否有子设备,有表示是组织架构或者目录，没有表示是设备通道（1：有(目录)，0：没有(通道)）
  final int parental;

  /// 已保存录像
  final List<ChannelVideoItemModel> videos;

  /// 截图
  final List<String> screenshots;

  /// 原始数据,对应catalog item
  final Map<String, dynamic> original;

  /// 部门id
  final List<int> depIds;

  /// 快照
  final String snapshot;

  /// 创建时间
  final int createdAt;

  /// 更新时间
  final int updatedAt;

  bool get isCdnEnabled => cdnState == 1;

  bool get isOnDemandLive => onDemandLiveState == 1;

  bool get hasAudio => audioState == 1;

  bool get isTranscoded => transCodedState == 1;

  bool get isRecording => recordingState == 1;

  bool get isStreamActive => streamState == 1;

  bool get isCascadeChannel => isCascade == 1;

  ChannelModel({
    required this.id,
    required this.deviceUniqueId,
    required this.uniqueId,
    required this.originalChannelUniqueId,
    required this.name,
    required this.label,
    required this.cascadeChannelUniqueId,
    required this.cascadeDepUniqueId,
    required this.isCascade,
    required this.ptzType,
    required this.streamUrl,
    required this.cdnState,
    required this.cdnUrl,
    required this.longitude,
    required this.latitude,
    required this.onDemandLiveState,
    required this.audioState,
    required this.transCodedState,
    required this.onlineAt,
    required this.online,
    required this.streamState,
    required this.recordingState,
    required this.streamMSId,
    required this.parentID,
    required this.parental,
    required this.videos,
    required this.screenshots,
    required this.original,
    required this.depIds,
    required this.snapshot,
    required this.createdAt,
    required this.updatedAt,
  });

  ChannelModel.empty()
      : id = 0,
        deviceUniqueId = '',
        uniqueId = '',
        originalChannelUniqueId = '',
        name = '',
        label = '',
        cascadeChannelUniqueId = '',
        cascadeDepUniqueId = '',
        isCascade = 0,
        ptzType = 0,
        streamUrl = '',
        cdnState = 0,
        cdnUrl = '',
        longitude = 0.0,
        latitude = 0.0,
        onDemandLiveState = 0,
        audioState = 0,
        transCodedState = 0,
        onlineAt = 0,
        online = 1,
        streamState = 0,
        recordingState = 0,
        streamMSId = 0,
        parentID = '',
        parental = 0,
        videos = [],
        screenshots = [],
        original = {},
        depIds = [],
        snapshot = '',
        createdAt = 0,
        updatedAt = 0;

  factory ChannelModel.readFromMap(Map<String, dynamic> data) {
    final videosData = data['videos'] as List?;
    final screenshotsData = data['screenshots'] as List?;
    final originalData = data['original'] as Map<String, dynamic>? ?? {};
    final depIdsData = data['depIds'] as List?;

    return ChannelModel(
      id: data['id'] ?? 0,
      deviceUniqueId: data['deviceUniqueId'] ?? '',
      uniqueId: data['uniqueId'] ?? '',
      originalChannelUniqueId: data['originalChannelUniqueId'] ?? '',
      name: data['name'] ?? '',
      label: data['label'] ?? '',
      cascadeChannelUniqueId: data['cascadeChannelUniqueId'] ?? '',
      cascadeDepUniqueId: data['cascadeDepUniqueId'] ?? '',
      isCascade: data['isCascade'] ?? 0,
      ptzType: data['ptzType'] ?? 0,
      streamUrl: data['streamUrl'] ?? '',
      cdnState: data['cdnState'] ?? 0,
      cdnUrl: data['cdnUrl'] ?? '',
      longitude: (data['longitude'] is num) ? (data['longitude'] as num).toDouble() : 0.0,
      latitude: (data['latitude'] is num) ? (data['latitude'] as num).toDouble() : 0.0,
      onDemandLiveState: data['onDemandLiveState'] ?? 0,
      audioState: data['audioState'] ?? 0,
      transCodedState: data['transCodedState'] ?? 0,
      onlineAt: data['onlineAt'] ?? 0,
      online: data['online'] ?? 1,
      streamState: data['streamState'] ?? 0,
      recordingState: data['recordingState'] ?? 0,
      streamMSId: data['streamMSId'] ?? 0,
      parentID: data['parentID'] ?? '',
      parental: data['parental'] ?? 0,
      videos: (videosData?.map((e) => ChannelVideoItemModel.readFromMap(e as Map<String, dynamic>)).toList()) ?? [],
      screenshots: (screenshotsData?.map((e) => e as String).toList()) ?? [],
      original: originalData,
      depIds: (depIdsData?.map((e) => e as int).toList()) ?? [],
      snapshot: data['snapshot'] ?? '',
      createdAt: data['createdAt'] ?? 0,
      updatedAt: data['updatedAt'] ?? 0,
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
      'deviceUniqueId': deviceUniqueId,
      'uniqueId': uniqueId,
      'originalChannelUniqueId': originalChannelUniqueId,
      'name': name,
      'label': label,
      'cascadeChannelUniqueId': cascadeChannelUniqueId,
      'cascadeDepUniqueId': cascadeDepUniqueId,
      'isCascade': isCascade,
      'ptzType': ptzType,
      'streamUrl': streamUrl,
      'cdnState': cdnState,
      'cdnUrl': cdnUrl,
      'longitude': longitude,
      'latitude': latitude,
      'onDemandLiveState': onDemandLiveState,
      'audioState': audioState,
      'transCodedState': transCodedState,
      'onlineAt': onlineAt,
      'online': online,
      'streamState': streamState,
      'recordingState': recordingState,
      'streamMSId': streamMSId,
      'parentID': parentID,
      'parental': parental,
      'videos': videos.map((v) => v.toMap()).toList(),
      'screenshots': screenshots,
      'original': original,
      'depIds': depIds,
      'snapshot': snapshot,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  List<String> updatableColumns() {
    return [
      'name',
      'label',
      'streamUrl',
      'cdnState',
      'cdnUrl',
      'longitude',
      'latitude',
      'onDemandLiveState',
      'audioState',
      'transCodedState',
    ];
  }

  @override
  ChannelModel fromMap(Map<String, dynamic> data) => ChannelModel.readFromMap(data);

  @override
  bool deletable() => false;

  @override
  bool editable() => true;

  @override
  Future<DataValidateResponse> dataValidate(ActionType type) async {
    return DataValidateResponse.S(true, '');
  }

  @override
  ChannelModel copyWith([Map<String, dynamic>? data]) {
    return ChannelModel(
      id: data?['id'] ?? id,
      deviceUniqueId: data?['deviceUniqueId'] ?? deviceUniqueId,
      uniqueId: data?['uniqueId'] ?? uniqueId,
      originalChannelUniqueId: data?['originalChannelUniqueId'] ?? originalChannelUniqueId,
      name: data?['name'] ?? name,
      label: data?['label'] ?? label,
      cascadeChannelUniqueId: data?['cascadeChannelUniqueId'] ?? cascadeChannelUniqueId,
      cascadeDepUniqueId: data?['cascadeDepUniqueId'] ?? cascadeDepUniqueId,
      isCascade: data?['isCascade'] ?? isCascade,
      ptzType: data?['ptzType'] ?? ptzType,
      streamUrl: data?['streamUrl'] ?? streamUrl,
      cdnState: data?['cdnState'] ?? cdnState,
      cdnUrl: data?['cdnUrl'] ?? cdnUrl,
      longitude: (data?['longitude'] is num) ? (data!['longitude'] as num).toDouble() : longitude,
      latitude: (data?['latitude'] is num) ? (data!['latitude'] as num).toDouble() : latitude,
      onDemandLiveState: data?['onDemandLiveState'] ?? onDemandLiveState,
      audioState: data?['audioState'] ?? audioState,
      transCodedState: data?['transCodedState'] ?? transCodedState,
      onlineAt: data?['onlineAt'] ?? onlineAt,
      online: data?['online'] ?? online,
      streamState: data?['streamState'] ?? streamState,
      recordingState: data?['recordingState'] ?? recordingState,
      streamMSId: data?['streamMSId'] ?? streamMSId,
      parentID: data?['parentID'] ?? parentID,
      parental: data?['parental'] ?? parental,
      videos: data?['videos'] != null ? (data!['videos'] as List).map((e) => ChannelVideoItemModel.readFromMap(e as Map<String, dynamic>)).toList() : videos,
      screenshots: data?['screenshots'] ?? screenshots,
      original: data?['original'] ?? original,
      depIds: data?['depIds'] ?? depIds,
      snapshot: data?['snapshot'] ?? snapshot,
      createdAt: data?['createdAt'] ?? createdAt,
      updatedAt: data?['updatedAt'] ?? updatedAt,
    );
  }

  @override
  void updateWithMap(Map<String, dynamic> data) {
    if (data.containsKey('name')) name = '${data['name']}';
    if (data.containsKey('label')) label = '${data['label']}';
    if (data.containsKey('streamUrl')) streamUrl = '${data['streamUrl']}';
    if (data.containsKey('cdnState')) cdnState = parseInt(data['cdnState']);
    if (data.containsKey('cdnUrl')) cdnUrl = '${data['cdnUrl']}';
    if (data.containsKey('longitude')) longitude = (data['longitude'] as num?)?.toDouble() ?? longitude;
    if (data.containsKey('latitude')) latitude = (data['latitude'] as num?)?.toDouble() ?? latitude;
    if (data.containsKey('onDemandLiveState')) onDemandLiveState = parseInt(data['onDemandLiveState']);
    if (data.containsKey('audioState')) audioState = parseInt(data['audioState']);
    if (data.containsKey('transCodedState')) transCodedState = parseInt(data['transCodedState']);
  }

  @override
  ChannelModel empty() => ChannelModel.empty();

  RestUpdateModel toUpdateRecords({RestUpdateDataItemModel? updateItem, List<String>? columns}) {
    return RestUpdateModel(
      conditions: [ConditionItemModel(column: 'id', value: id)],
      data: [
        if (updateItem != null)
          updateItem
        else
          ...[
            RestUpdateDataItemModel(column: 'name', value: name),
          ].where((item) => columns != null ? columns.contains(item.column) : true),
      ],
    );
  }
}

/// 录像项
class ChannelVideoItemModel {
  /// 录像时间范围
  final ChannelRangeDateItemModel? date;

  /// 录像文件路径
  final String path;

  ChannelVideoItemModel({required this.path, this.date});

  factory ChannelVideoItemModel.readFromMap(Map<String, dynamic> json) {
    final dateJson = json['date'] as Map<String, dynamic>?;
    return ChannelVideoItemModel(
      path: json['path'] ?? '',
      date: dateJson != null ? ChannelRangeDateItemModel.readFromMap(dateJson) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date?.toMap(),
      'path': path,
    };
  }
}

/// 时间范围
class ChannelRangeDateItemModel {
  /// 开始时间戳
  final int start;

  /// 结束时间戳
  final int end;

  ChannelRangeDateItemModel({required this.start, required this.end});

  factory ChannelRangeDateItemModel.readFromMap(Map<String, dynamic> json) {
    return ChannelRangeDateItemModel(
      start: json['start'] ?? 0,
      end: json['end'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'start': start,
      'end': end,
    };
  }
}
