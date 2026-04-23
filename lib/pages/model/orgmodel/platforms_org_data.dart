class PlatformsOrgData {
  PlatformsOrgData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  late final bool status;
  late final int statusCode;
  late final int code;
  late final String message;
  late final List<PlatformData> data;

  PlatformsOrgData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];
    data = List.from(json['data']).map((e) => PlatformData.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final dataMap = <String, dynamic>{};
    dataMap['status'] = status;
    dataMap['status_code'] = statusCode;
    dataMap['code'] = code;
    dataMap['message'] = message;
    dataMap['data'] = data.map((e) => e.toJson()).toList();
    return dataMap;
  }
}
class PlatformData {
  PlatformData({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  late final int id;
  late final String createdAt;
  late final String name;
  late final String updatedAt;

  PlatformData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    createdAt = json['created_at'];
    name = json['name'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['created_at'] = createdAt;
    data['name'] = name;
    data['updated_at'] = updatedAt;
    return data;
  }
}
