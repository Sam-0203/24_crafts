class LoginOrgData {
  LoginOrgData({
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
  late final Data data;

  LoginOrgData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];
    data = Data.fromJson(json['data']);
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['status'] = status;
    _data['status_code'] = statusCode;
    _data['code'] = code;
    _data['message'] = message;
    _data['data'] = data.toJson();
    return _data;
  }
}

class Data {
  Data({
    required this.token,
  });
  late final String token;

  Data.fromJson(Map<String, dynamic> json) {
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['token'] = token;
    return _data;
  }
}
