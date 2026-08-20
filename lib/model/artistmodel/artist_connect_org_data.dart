class ArtistConnectOrgData {
  ArtistConnectOrgData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
  });
  late final bool status;
  late final int statusCode;
  late final int code;
  late final String message;

  ArtistConnectOrgData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['status'] = status;
    _data['status_code'] = statusCode;
    _data['code'] = code;
    _data['message'] = message;
    return _data;
  }
}
