import '../../../utils/functions.dart';
import '../../foundations/model/base_model.dart';
import '../../foundations/rest/rest_model.dart';
import '../../foundations/types/base.dart';
import '../../foundations/types/primary_key_type.dart';

class DeviceModel extends XModel {
  /// 主键
  final int id;

  /// 设备名称
  String name;

  /// 自定义标签
  String label;

  /// 接入协议 1 流媒体源 2 RTMP推流 3 ONVIF协议 4 GB28181协议 5 EHOME协议
  int accessProtocol;

  /// 设备id
  final String deviceUniqueId;

  /// 原始id
  final String originalDeviceUniqueId;

  /// 启用状态 0 未启用 1 启用
  int state;

  /// 在线状态 0 不在线 1 在线
  final int online;

  /// 注册有效期(到期时间) 单位/s
  final int expire;

  /// 来源 0 主动注册 1 后台添加
  final int sourceType;

  /// 设备接入地址，如：UDP://ip:port
  String address;

  /// 流媒体传输模式 0-UDP 1-TCP被动 2-TCP主动；模式2只有GB接入时有效
  int mediaTransMode;

  /// 设备登录用户名
  String username;

  /// 设备登录密码
  String password;

  /// 输入接入码流地址，流媒体源类型接入有效
  String streamUrl;

  /// 通道数量
  final int chanelCount;

  /// 设备推流给指定的流媒体服务器IP，为空则采用全局配置本地流媒体
  String smsIP;

  /// 集群服务器ID，预留
  final String clusterServerId;

  /// 设备/平台厂商 字典关联id
  int manufacturerId;

  /// 设备/平台型号以及版本号
  String modelVersion;

  /// 订阅项目 目录 报警 位置 PTZ
  final SubscriptionModel sub;

  /// media server id list
  final List<int> msIds;

  /// 部门id集合
  final List<int> depIds;

  /// 通道id过滤
  final List<String> channelFilters;

  /// 码流索引
  int bitstreamIndex;

  /// 下线时间
  final int offlineAt;

  /// 上线时间
  final int onlineAt;

  /// 心跳时间
  final int keepaliveAt;

  /// 最后一次注册时间
  final int registerAt;

  /// 创建时间
  final int createdAt;

  /// 更新时间
  final int updatedAt;

  /// 手动输入onvif信息（非持久化字段）
  bool onvifManualOperationState;

  bool get isEnabled => state == 1;

  bool get isOnline => online == 1;

  bool get isRegistered => registerAt > 0;

  DeviceModel({
    required this.id,
    required this.name,
    required this.label,
    required this.accessProtocol,
    required this.deviceUniqueId,
    required this.originalDeviceUniqueId,
    required this.state,
    required this.online,
    required this.expire,
    required this.sourceType,
    required this.address,
    required this.mediaTransMode,
    required this.username,
    required this.password,
    required this.streamUrl,
    required this.chanelCount,
    required this.smsIP,
    required this.clusterServerId,
    required this.manufacturerId,
    required this.modelVersion,
    required this.sub,
    required this.msIds,
    required this.depIds,
    required this.channelFilters,
    required this.bitstreamIndex,
    required this.offlineAt,
    required this.onlineAt,
    required this.keepaliveAt,
    required this.registerAt,
    required this.createdAt,
    required this.updatedAt,
    this.onvifManualOperationState = false,
  });

  DeviceModel.empty()
      : id = 0,
        name = '',
        label = '',
        accessProtocol = 0,
        deviceUniqueId = '',
        originalDeviceUniqueId = '',
        state = 1,
        online = 1,
        expire = 0,
        sourceType = 0,
        address = '',
        mediaTransMode = 1,
        username = '',
        password = '',
        streamUrl = '',
        chanelCount = 0,
        smsIP = '',
        clusterServerId = '',
        manufacturerId = 0,
        modelVersion = '',
        sub = SubscriptionModel.empty(),
        msIds = [],
        depIds = [],
        channelFilters = [],
        bitstreamIndex = 0,
        offlineAt = 0,
        onlineAt = 0,
        keepaliveAt = 0,
        registerAt = 0,
        createdAt = 0,
        updatedAt = 0,
        onvifManualOperationState = false;

  factory DeviceModel.readFromMap(Map<String, dynamic> data) {
    final subData = data['sub'] as Map<String, dynamic>? ?? {};
    final msIdsData = data['msIds'] as List?;
    final depIdsData = data['depIds'] as List?;
    final channelFiltersData = data['channelFilters'] as List?;

    return DeviceModel(
      id: data['id'] ?? 0,
      name: data['name'] ?? '',
      label: data['label'] ?? '',
      accessProtocol: data['accessProtocol'] ?? 0,
      deviceUniqueId: data['deviceUniqueId'] ?? '',
      originalDeviceUniqueId: data['originalDeviceUniqueId'] ?? '',
      state: data['state'] ?? 1,
      online: data['online'] ?? 1,
      expire: data['expire'] ?? 0,
      sourceType: data['sourceType'] ?? 0,
      address: data['address'] ?? '',
      mediaTransMode: data['mediaTransMode'] ?? 1,
      username: data['username'] ?? '',
      password: data['password'] ?? '',
      streamUrl: data['streamUrl'] ?? '',
      chanelCount: data['chanelCount'] ?? 0,
      smsIP: data['smsIP'] ?? '',
      clusterServerId: data['clusterServerId'] ?? '',
      manufacturerId: data['manufacturerId'] ?? 0,
      modelVersion: data['modelVersion'] ?? '',
      sub: SubscriptionModel.readFromMap(subData),
      msIds: (msIdsData?.map((e) => e as int).toList()) ?? [],
      depIds: (depIdsData?.map((e) => e as int).toList()) ?? [],
      channelFilters: (channelFiltersData?.map((e) => e as String).toList()) ?? [],
      bitstreamIndex: data['bitstreamIndex'] ?? 0,
      offlineAt: data['offlineAt'] ?? 0,
      onlineAt: data['onlineAt'] ?? 0,
      keepaliveAt: data['keepaliveAt'] ?? 0,
      registerAt: data['registerAt'] ?? 0,
      createdAt: data['createdAt'] ?? 0,
      updatedAt: data['updatedAt'] ?? 0,
      onvifManualOperationState: data['onvifManualOperationState'] ?? false,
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
      'label': label,
      'accessProtocol': accessProtocol,
      'deviceUniqueId': deviceUniqueId,
      'originalDeviceUniqueId': originalDeviceUniqueId,
      'state': state,
      'online': online,
      'expire': expire,
      'sourceType': sourceType,
      'address': address,
      'mediaTransMode': mediaTransMode,
      'username': username,
      'password': password,
      'streamUrl': streamUrl,
      'chanelCount': chanelCount,
      'smsIP': smsIP,
      'clusterServerId': clusterServerId,
      'manufacturerId': manufacturerId,
      'modelVersion': modelVersion,
      'sub': sub.toMap(),
      'msIds': msIds,
      'depIds': depIds,
      'channelFilters': channelFilters,
      'bitstreamIndex': bitstreamIndex,
      'offlineAt': offlineAt,
      'onlineAt': onlineAt,
      'keepaliveAt': keepaliveAt,
      'registerAt': registerAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'onvifManualOperationState': onvifManualOperationState,
    };
  }

  @override
  List<String> updatableColumns() {
    return [
      'name',
      'label',
      'accessProtocol',
      'state',
      'address',
      'mediaTransMode',
      'username',
      'password',
      'streamUrl',
      'smsIP',
      'manufacturerId',
      'modelVersion',
      'bitstreamIndex',
      'onvifManualOperationState',
    ];
  }

  @override
  DeviceModel fromMap(Map<String, dynamic> data) => DeviceModel.readFromMap(data);

  @override
  bool deletable() => false;

  @override
  bool editable() => true;

  @override
  Future<DataValidateResponse> dataValidate(ActionType type) async {
    return DataValidateResponse.S(true, '');
  }

  @override
  DeviceModel copyWith([Map<String, dynamic>? data]) {
    return DeviceModel(
      id: data?['id'] ?? id,
      name: data?['name'] ?? name,
      label: data?['label'] ?? label,
      accessProtocol: data?['accessProtocol'] ?? accessProtocol,
      deviceUniqueId: data?['deviceUniqueId'] ?? deviceUniqueId,
      originalDeviceUniqueId: data?['originalDeviceUniqueId'] ?? originalDeviceUniqueId,
      state: data?['state'] ?? state,
      online: data?['online'] ?? online,
      expire: data?['expire'] ?? expire,
      sourceType: data?['sourceType'] ?? sourceType,
      address: data?['address'] ?? address,
      mediaTransMode: data?['mediaTransMode'] ?? mediaTransMode,
      username: data?['username'] ?? username,
      password: data?['password'] ?? password,
      streamUrl: data?['streamUrl'] ?? streamUrl,
      chanelCount: data?['chanelCount'] ?? chanelCount,
      smsIP: data?['smsIP'] ?? smsIP,
      clusterServerId: data?['clusterServerId'] ?? clusterServerId,
      manufacturerId: data?['manufacturerId'] ?? manufacturerId,
      modelVersion: data?['modelVersion'] ?? modelVersion,
      sub: (data?['sub'] != null) ? SubscriptionModel.readFromMap(data!['sub'] as Map<String, dynamic>) : sub,
      msIds: data?['msIds'] ?? msIds,
      depIds: data?['depIds'] ?? depIds,
      channelFilters: data?['channelFilters'] ?? channelFilters,
      bitstreamIndex: data?['bitstreamIndex'] ?? bitstreamIndex,
      offlineAt: data?['offlineAt'] ?? offlineAt,
      onlineAt: data?['onlineAt'] ?? onlineAt,
      keepaliveAt: data?['keepaliveAt'] ?? keepaliveAt,
      registerAt: data?['registerAt'] ?? registerAt,
      createdAt: data?['createdAt'] ?? createdAt,
      updatedAt: data?['updatedAt'] ?? updatedAt,
      onvifManualOperationState: data?['onvifManualOperationState'] ?? onvifManualOperationState,
    );
  }

  @override
  void updateWithMap(Map<String, dynamic> data) {
    if (data.containsKey('name')) name = '${data['name']}';
    if (data.containsKey('label')) label = '${data['label']}';
    if (data.containsKey('accessProtocol')) accessProtocol = parseInt(data['accessProtocol']);
    if (data.containsKey('state')) state = parseInt(data['state']);
    if (data.containsKey('address')) address = '${data['address']}';
    if (data.containsKey('mediaTransMode')) mediaTransMode = parseInt(data['mediaTransMode']);
    if (data.containsKey('username')) username = '${data['username']}';
    if (data.containsKey('password')) password = '${data['password']}';
    if (data.containsKey('streamUrl')) streamUrl = '${data['streamUrl']}';
    if (data.containsKey('smsIP')) smsIP = '${data['smsIP']}';
    if (data.containsKey('manufacturerId')) manufacturerId = parseInt(data['manufacturerId']);
    if (data.containsKey('modelVersion')) modelVersion = '${data['modelVersion']}';
    if (data.containsKey('bitstreamIndex')) bitstreamIndex = parseInt(data['bitstreamIndex']);
    if (data.containsKey('onvifManualOperationState')) {
      onvifManualOperationState = data['onvifManualOperationState'] as bool;
    }
  }

  @override
  DeviceModel empty() => DeviceModel.empty();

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

  static String accessProtocolExample(int accessProtocol) {
    switch (accessProtocol) {
      case 1:
        return '流媒体源';
      case 2:
        return 'RTMP推流';
      case 3:
        return 'ONVIF';
      case 4:
        return 'GB28181';
      case 5:
        return 'EHOME';
    }

    return '-';
  }
}

/// 订阅能力配置
class SubscriptionModel {
  /// 目录
  final bool catalog;

  /// 报警
  final bool emergencyCall;

  /// 位置
  final bool location;

  /// PTZ
  final bool ptz;

  SubscriptionModel({
    required this.catalog,
    required this.emergencyCall,
    required this.location,
    required this.ptz,
  });

  SubscriptionModel.empty()
      : catalog = false,
        emergencyCall = false,
        location = false,
        ptz = false;

  factory SubscriptionModel.readFromMap(Map<String, dynamic> json) {
    return SubscriptionModel(
      catalog: json['catalog'] ?? false,
      emergencyCall: json['emergencyCall'] ?? false,
      location: json['location'] ?? false,
      ptz: json['ptz'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'catalog': catalog,
      'emergencyCall': emergencyCall,
      'location': location,
      'ptz': ptz,
    };
  }
}
