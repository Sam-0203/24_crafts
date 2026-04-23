class OrgGetArtistAlbum {
  OrgGetArtistAlbum({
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
  late final List<Data> data;

  OrgGetArtistAlbum.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];
    data = List.from(json['data']).map((e) => Data.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['status'] = status;
    _data['status_code'] = statusCode;
    _data['code'] = code;
    _data['message'] = message;
    _data['data'] = data.map((e) => e.toJson()).toList();
    return _data;
  }
}

class Data {
  Data({
    required this.id,
    required this.image,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.artist,
  });
  late final int id;
  late final String image;
  late final bool isActive;
  late final String createdAt;
  late final String updatedAt;
  late final int artist;

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    artist = json['artist'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['image'] = image;
    _data['is_active'] = isActive;
    _data['created_at'] = createdAt;
    _data['updated_at'] = updatedAt;
    _data['artist'] = artist;
    return _data;
  }
}
