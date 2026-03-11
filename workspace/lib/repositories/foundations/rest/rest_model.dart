import 'package:flutter/foundation.dart';

import '../types/operator_type.dart';
import '../types/sort_type.dart';

/// REST API 响应模型
///
/// 泛型说明：
/// - T: 解析数据的类型
/// - R: 返回 data 类型
/// - V: 服务器响应 data 类型,数组对应 []V
class RestResponseModel<T, R, V> {
  /// 节点信息
  final String? node;

  /// 版本信息
  final String? version;

  /// 响应数据(已解析)
  R? data;

  /// 时间戳
  final int timestamp;

  /// 响应时间
  final double cc;

  /// 许可证信息
  final String license;

  /// 是否需要重置密码
  final bool? resetPwd;

  /// 是否需要登出
  final bool? logout;

  /// 响应消息
  final String? message;

  /// 错误信息
  final String? error;

  /// 认证令牌
  final String? token;

  /// 业务状态码
  final int? code;

  /// 构造函数
  RestResponseModel({
    this.node,
    this.version,
    this.data,
    required this.timestamp,
    required this.cc,
    required this.license,
    this.resetPwd,
    this.logout,
    this.message,
    this.error,
    this.token,
    this.code,
  });

  /// 从 JSON 创建响应模型
  /// [json] JSON 数据
  /// [dataParser] 数据解析函数,用于将服务器返回的数据转换为目标类型
  /// 支持单个对象,数组和 null 三种情况
  static RestResponseModel<T, R, V> fromJson<T, R, V>(
    Map<String, dynamic> json,
    T Function(V) dataParser,
  ) {
    final data = json['data'];
    R? parsedData;
    try {
      if (data is V) {
        // 单个对象
        parsedData = dataParser(data) as R;
      } else if (data is List<dynamic>) {
        // 数组
        final List<dynamic> list = data.map((item) => dataParser(item)).toList();
        parsedData = list as R;
      } else if (data == null) {
        // null 值
        parsedData = null;
      }
    } catch (e) {
      throw e;
    }

    return RestResponseModel<T, R, V>(
      node: json['node'] as String?,
      version: json['version'] as String?,
      data: parsedData,
      timestamp: json['timestamp'] as int? ?? 0,
      cc: (json['cc'] as num?)?.toDouble() ?? 0.0,
      license: json['license'] as String? ?? '',
      resetPwd: json['reset-pwd'] as bool?,
      logout: json['logout'] as bool?,
      message: json['message'] as String?,
      error: json['error'] as String?,
      token: json['token'] as String?,
      code: json['code'] as int?,
    );
  }
}

class RestSortItemModel {
  final String column;
  final SortType value;

  const RestSortItemModel({
    required this.column,
    required this.value,
  });

  const RestSortItemModel.S(
    String column,
    SortType value,
  ) : this(column: column, value: value);

  Map<String, dynamic> toMap() {
    return {
      'column': column,
      'value': value.toReqString(),
    };
  }
}

/// 查询条件项模型
///
/// 查询条件结构 支持字段,值,操作符,逻辑连接符及嵌套条件
class ConditionItemModel {
  /// 字段名
  final String column;

  /// 字段值
  final Object value;

  /// 操作符比较 [column] 与 [value]
  ///
  /// 默认null(=)
  final XOperator? operator;

  /// 用于连接多个条件 逻辑连接符
  ///
  /// 通常在复合条件或嵌套结构中使用,顶层条件可能忽略此字段
  final XOperatorOuter? logicalOperator;

  /// 嵌套的子条件列表(用于构建 AND/OR 分组)
  ///
  /// 当前条件作为父节点时,[inner] 包含其子条件；
  /// 若 [inner] 不为空,则 [column] 和 [value] 可能被忽略(取决于后端设计)
  final List<ConditionItemModel>? inner;

  const ConditionItemModel({
    required this.column,
    required this.value,
    this.operator,
    this.logicalOperator,
    this.inner,
  });

  const ConditionItemModel.S(
    String column,
    Object value,
  ) : this(column: column, value: value);

  Map<String, dynamic> toMap() {
    Map<String, Object> map = {'column': column};
    if (value is List) {
      map['values'] = value;
    } else {
      map['value'] = value;
    }

    if (operator != null) map['operator'] = operator!.toReqString();
    if (logicalOperator != null) map['logicalOperator'] = logicalOperator!.toReqString();
    if (inner != null && inner!.length > 0) map['inner'] = inner!.map((item) => item.toMap()).toString();

    return map;
  }

  /// 判断是否与另一个模型具有相同的字段名和操作符
  ///
  /// 用于识别同一条件
  bool _compareWithColumnOperator(ConditionItemModel other) {
    return column == other.column && operator == other.operator;
  }

  /// 在条件列表中,用 [newCondition] 替换第一个匹配(column + operator 相同)的项
  /// 若无匹配,则将 [newCondition] 添加到列表末尾
  ///
  /// 返回新的列表(不修改原列表)。
  static List<ConditionItemModel> upsertByColumn(
    List<ConditionItemModel> conditions,
    ConditionItemModel newCondition,
  ) {
    final List<ConditionItemModel> result = List.of(conditions);
    final index = result.indexWhere((item) => item._compareWithColumnOperator(newCondition));

    if (index != -1) {
      result[index] = newCondition;
    } else {
      result.add(newCondition);
    }

    return result;
  }
}

class RestUpdateDataItemModel {
  /// 字段名
  final String column;

  /// 更新值
  final Object value;

  const RestUpdateDataItemModel({
    required this.column,
    required this.value,
  });

  const RestUpdateDataItemModel.S(
    String column,
    Object value,
  ) : this(column: column, value: value);

  Map<String, dynamic> toMap() {
    return {
      'column': column,
      'value': value,
    };
  }
}

class RestUpdateModel {
  /// 查询条件
  final List<ConditionItemModel> conditions;

  /// 更新数据
  final List<RestUpdateDataItemModel> data;

  const RestUpdateModel({
    required this.conditions,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'conditions': conditions.map((item) => item.toMap()).toList(),
      'data': data.map((item) => item.toMap()).toList(),
    };
  }
}

class RestCreateModel {
  /// 创建数据
  final Map<String, dynamic> record;

  const RestCreateModel({required this.record});

  Map<String, dynamic> toMap() => {'record': record};
}

class RestConditionQueryMode {
  /// 查询条件
  final List<ConditionItemModel> conditions;

  const RestConditionQueryMode(this.conditions);

  Map<String, dynamic> toMap() {
    return {
      'conditions': conditions.map((item) => item.toMap()).toList(),
    };
  }
}

class RestResponseListModel<T> {
  /// records
  final List<T> list;

  /// 记录总数
  final int count;

  /// 拓展字段 map
  final Map<String, dynamic>? maps;

  /// 拓展字段
  final dynamic ext;

  RestResponseListModel({
    required this.list,
    required this.count,
    this.maps,
    this.ext,
  });

  factory RestResponseListModel.readFromMap(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) dataParser,
  ) {
    return RestResponseListModel(
      list: (json['list'] as List?)?.map((item) => dataParser(item)).toList() ?? [],
      count: json['count'] ?? 0,
      maps: json['maps'],
      ext: json['ext'],
    );
  }
}

class RestRequestListParams with ChangeNotifier {
  /// limit
  int _limit = 20;

  /// page
  int _page = 1;

  /// 查询条件
  List<ConditionItemModel> _conditions = const <ConditionItemModel>[];

  /// 排序条件
  List<RestSortItemModel> _sorts = const <RestSortItemModel>[];

  /// 获取全部
  bool? all;

  int get limit => _limit;

  int get page => _page;

  /// init state
  bool fetchInitState = false;

  /// 是否有筛选条件
  bool get filterState {
    bool conditionState = _conditions.where((item) => item.operator != null).length > 0;
    return conditionState || _sorts.length > 0;
  }

  List<ConditionItemModel> get conditions => _conditions;

  List<RestSortItemModel> get sorts => _sorts;

  set limit(int value) {
    if (_limit != value) {
      _limit = value;
      notifyListeners();
    }
  }

  set page(int value) {
    if (_page != value) {
      _page = value;
      notifyListeners();
    }
  }

  set conditions(List<ConditionItemModel> value) {
    _conditions = value;
    notifyListeners();
  }

  set sorts(List<RestSortItemModel> value) {
    _sorts = value;
    notifyListeners();
  }

  void clear() {
    _conditions = [];
    _sorts = [];
    notifyListeners();
  }

  RestRequestListParams({
    int? limit,
    int? page,
    bool? all,
    List<ConditionItemModel>? conditions,
    List<RestSortItemModel>? sorts,
  }) {
    if (limit != null) _limit = limit;
    if (page != null) _page = page;
    if (all != null) this.all = all;
    _conditions = conditions ?? const <ConditionItemModel>[];
    _sorts = sorts ?? const <RestSortItemModel>[];
  }

  Map<String, dynamic> toMap() {
    final data = {
      'limit': limit,
      'page': page,
      'conditions': conditions.map((item) => item.toMap()).toList(),
      'orders': sorts.map((item) => item.toMap()).toList(),
    };
    if (all == true) {
      data['all'] = all!;
    }

    return data;
  }
}

/// 获取列表数据的函数类型
typedef ListFetcher<T> = Future<RestResponseListModel<T>?> Function(RestRequestListParams params);

/// 根据主键获取单条记录
typedef RowFetcher<T, PT> = Future<T?> Function(PT id);

/// 更新记录
typedef UpdateHandler<T> = Future<bool?> Function(T data, {RestUpdateDataItemModel? updateItem, List<String>? columns});

/// 删除记录
typedef DeleteHandler = Future<bool?> Function(List<ConditionItemModel> conditions);

/// 创建记录(返回新主键)
typedef InsertHandler<PT> = Future<PT?> Function(Map<String, dynamic> data);
