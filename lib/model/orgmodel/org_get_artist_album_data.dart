class OrgGetArtistAlbum {
  final bool status;
  final int statusCode;
  final int code;
  final String message;
  final List<Data> data;

  OrgGetArtistAlbum({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  factory OrgGetArtistAlbum.fromJson(Map<String, dynamic> json) {
    return OrgGetArtistAlbum(
      status: json['status'] ?? false,
      statusCode: json['status_code'] ?? 0,
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<Data>.from(
              json['data'].map(
                (e) => Data.fromJson(e),
              ),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'status_code': statusCode,
      'code': code,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class Data {
  final int id;
  final String image;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final int artist;

  Data({
    required this.id,
    required this.image,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.artist,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'] ?? 0,
      image: json['image'] ?? '',
      isActive: json['is_active'] ?? false,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      artist: json['artist'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'artist': artist,
    };
  }
}
