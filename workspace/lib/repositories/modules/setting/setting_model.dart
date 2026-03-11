import '../../foundations/model/base_model.dart';

class SystemConfigModel implements BaseModel {
  final bool showcase;
  final int superVal;
  final Map<String, String> systemOperationLogTypes;
  final PermissionsModel permissions;
  final List<String> permissionIds;
  final String internalIp;
  final SettingModel setting;
  final Map<String, String> mediaTransModes;
  final Map<String, String> accessProtocols;
  final Map<String, String> accessProtocolColors;
  final Map<String, String> channelFilters;
  final Map<String, String> bitstreamIndexes;
  final Map<String, String> ptzTypes;
  final String vssHttpUrl;
  final String vssSseUrl;
  final String msUrl;
  final String wsUrl;
  final int rtmpPort;
  final String proxyFileUrl;
  final List<String> msVideoPlayAddressTypes;
  final List<PProfModel> pprof;
  final String pprofFileDir;
  final Map<String, String> alarmTypes;
  final Map<String, String> eventTypes;
  final Map<String, String> alarmMethods;
  final Map<String, String> alarmPriorities;
  final Map<String, String> cascadeSipProtocols;
  final int sipPort;
  final int cascadeSipPort;
  final String apiDocDir;
  final String referer;
  final String bt;
  final String tmapKey;

  SystemConfigModel({
    required this.showcase,
    required this.superVal,
    required this.systemOperationLogTypes,
    required this.permissions,
    required this.permissionIds,
    required this.internalIp,
    required this.setting,
    required this.mediaTransModes,
    required this.accessProtocols,
    required this.accessProtocolColors,
    required this.channelFilters,
    required this.bitstreamIndexes,
    required this.ptzTypes,
    required this.vssHttpUrl,
    required this.vssSseUrl,
    required this.msUrl,
    required this.wsUrl,
    required this.rtmpPort,
    required this.proxyFileUrl,
    required this.msVideoPlayAddressTypes,
    required this.pprof,
    required this.pprofFileDir,
    required this.alarmTypes,
    required this.eventTypes,
    required this.alarmMethods,
    required this.alarmPriorities,
    required this.cascadeSipProtocols,
    required this.sipPort,
    required this.cascadeSipPort,
    required this.apiDocDir,
    required this.referer,
    required this.bt,
    required this.tmapKey,
  });

  factory SystemConfigModel.readFromMap(Map<String, dynamic> json) {
    return SystemConfigModel(
      showcase: json['showcase'] ?? false,
      superVal: json['super'] ?? 0,
      systemOperationLogTypes: Map<String, String>.from(json['system-operation-log-types'] ?? {}),
      permissions: PermissionsModel.readFromMap(json['permissions'] ?? {}),
      permissionIds: List<String>.from(json['permissionIds'] ?? []),
      internalIp: json['internal-ip'] ?? '',
      setting: SettingModel.readFromMap(json['setting'] ?? {}),
      mediaTransModes: Map<String, String>.from(json['media-trans-modes'] ?? {}),
      accessProtocols: Map<String, String>.from(json['access-protocols'] ?? {}),
      accessProtocolColors: Map<String, String>.from(json['access-protocol-colors'] ?? {}),
      channelFilters: Map<String, String>.from(json['channel-filters'] ?? {}),
      bitstreamIndexes: Map<String, String>.from(json['bitstream-indexes'] ?? {}),
      ptzTypes: Map<String, String>.from(json['ptz-types'] ?? {}),
      vssHttpUrl: json['vssHttpUrl'] ?? '',
      vssSseUrl: json['vssSseUrl'] ?? '',
      msUrl: json['msUrl'] ?? '',
      wsUrl: json['wsUrl'] ?? '',
      rtmpPort: json['rtmpPort'] ?? 0,
      proxyFileUrl: json['proxy-file-url'] ?? '',
      msVideoPlayAddressTypes: List<String>.from(json['ms-video-play-address-types'] ?? []),
      pprof: (json['pprof'] as List<dynamic>? ?? []).map((e) => PProfModel.readFromMap(e)).toList(),
      pprofFileDir: json['pprof-file-dir'] ?? '',
      alarmTypes: Map<String, String>.from(json['alarm-types'] ?? {}),
      eventTypes: Map<String, String>.from(json['event-types'] ?? {}),
      alarmMethods: Map<String, String>.from(json['alarm-methods'] ?? {}),
      alarmPriorities: Map<String, String>.from(json['alarm-priorities'] ?? {}),
      cascadeSipProtocols: Map<String, String>.from(json['cascade-sip-protocols'] ?? {}),
      sipPort: json['sip-port'] ?? 0,
      cascadeSipPort: json['cascade-sip-port'] ?? 0,
      apiDocDir: json['api-doc-dir'] ?? '',
      referer: json['referer'] ?? '',
      bt: json['bt'] ?? '',
      tmapKey: json['tmap-key'] ?? '',
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'showcase': showcase,
      'super': superVal,
      'system-operation-log-types': systemOperationLogTypes,
      'permissions': permissions.toMap(),
      'permissionIds': permissionIds,
      'internal-ip': internalIp,
      'setting': setting.toMap(),
      'media-trans-modes': mediaTransModes,
      'access-protocols': accessProtocols,
      'access-protocol-colors': accessProtocolColors,
      'channel-filters': channelFilters,
      'bitstream-indexes': bitstreamIndexes,
      'ptz-types': ptzTypes,
      'vssHttpUrl': vssHttpUrl,
      'vssSseUrl': vssSseUrl,
      'msUrl': msUrl,
      'wsUrl': wsUrl,
      'rtmpPort': rtmpPort,
      'proxy-file-url': proxyFileUrl,
      'ms-video-play-address-types': msVideoPlayAddressTypes,
      'pprof': pprof.map((e) => e.toMap()).toList(),
      'pprof-file-dir': pprofFileDir,
      'alarm-types': alarmTypes,
      'event-types': eventTypes,
      'alarm-methods': alarmMethods,
      'alarm-priorities': alarmPriorities,
      'cascade-sip-protocols': cascadeSipProtocols,
      'sip-port': sipPort,
      'cascade-sip-port': cascadeSipPort,
      'api-doc-dir': apiDocDir,
      'referer': referer,
      'bt': bt,
      'tmap-key': tmapKey,
    };
  }

  @override
  SystemConfigModel fromMap(Map<String, dynamic> data) => SystemConfigModel.readFromMap(data);
}

class PermissionsModel implements BaseModel {
  final List<PermissionItemModel> backend;
  final List<PermissionItemModel> frontend;

  PermissionsModel({
    required this.backend,
    required this.frontend,
  });

  factory PermissionsModel.readFromMap(Map<String, dynamic> json) {
    return PermissionsModel(
      backend: (json['backend'] as List<dynamic>? ?? []).map((e) => PermissionItemModel.readFromMap(e)).toList(),
      frontend: (json['frontend'] as List<dynamic>? ?? []).map((e) => PermissionItemModel.readFromMap(e)).toList(),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'backend': backend.map((e) => e.toMap()).toList(),
      'frontend': frontend.map((e) => e.toMap()).toList(),
    };
  }

  @override
  PermissionsModel fromMap(Map<String, dynamic> data) => PermissionsModel.readFromMap(data);
}

class PermissionItemModel implements BaseModel {
  final String uniqueId;
  final String name;
  final bool superVal;
  final bool universal;
  final String type;
  final int level;
  final List<PermissionItemModel>? children;

  PermissionItemModel({
    required this.uniqueId,
    required this.name,
    required this.superVal,
    required this.universal,
    required this.type,
    required this.level,
    required this.children,
  });

  factory PermissionItemModel.readFromMap(Map<String, dynamic> json) {
    return PermissionItemModel(
      uniqueId: json['uniqueId'] ?? '',
      name: json['name'] ?? '',
      superVal: json['super'] ?? false,
      universal: json['universal'] ?? false,
      type: json['type'] ?? '',
      level: json['level'] ?? 0,
      children: json['children'] != null ? (json['children'] as List<dynamic>).map((e) => PermissionItemModel.readFromMap(e)).toList() : null,
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'uniqueId': uniqueId,
      'name': name,
      'super': superVal,
      'universal': universal,
      'type': type,
      'level': level,
      'children': children?.map((e) => e.toMap()).toList(),
    };
  }

  @override
  PermissionItemModel fromMap(Map<String, dynamic> data) => PermissionItemModel.readFromMap(data);
}

class SettingModel implements BaseModel {
  final String mediaServerVideoPlayAddressType;
  final String banIp;
  final String logo;
  final String webManageTitle;
  final String website;
  final String mapTiles;
  final String mapCenterPoints;
  final int mapZoom;

  SettingModel({
    required this.mediaServerVideoPlayAddressType,
    required this.banIp,
    required this.logo,
    required this.webManageTitle,
    required this.website,
    required this.mapTiles,
    required this.mapCenterPoints,
    required this.mapZoom,
  });

  factory SettingModel.readFromMap(Map<String, dynamic> json) {
    return SettingModel(
      mediaServerVideoPlayAddressType: json['mediaServerVideoPlayAddressType'] ?? '',
      banIp: json['banIp'] ?? '',
      logo: json['logo'] ?? '',
      webManageTitle: json['webManageTitle'] ?? '',
      website: json['website'] ?? '',
      mapTiles: json['mapTiles'] ?? '',
      mapCenterPoints: json['mapCenterPoints'] ?? '',
      mapZoom: json['mapZoom'] ?? 0,
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'mediaServerVideoPlayAddressType': mediaServerVideoPlayAddressType,
      'banIp': banIp,
      'logo': logo,
      'webManageTitle': webManageTitle,
      'website': website,
      'mapTiles': mapTiles,
      'mapCenterPoints': mapCenterPoints,
      'mapZoom': mapZoom,
    };
  }

  @override
  SettingModel fromMap(Map<String, dynamic> data) => SettingModel.readFromMap(data);
}

class PProfModel implements BaseModel {
  final String title;
  final int value;

  PProfModel({
    required this.title,
    required this.value,
  });

  factory PProfModel.readFromMap(Map<String, dynamic> json) {
    return PProfModel(
      title: json['title'] ?? '',
      value: json['value'] ?? 0,
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'value': value,
    };
  }

  @override
  PProfModel fromMap(Map<String, dynamic> data) => PProfModel.readFromMap(data);
}
