class GetAlbumData {
  bool status;
  int statusCode;
  int code;
  String message;
  List<Datum> data;

  GetAlbumData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  factory GetAlbumData.fromJson(Map<String, dynamic> json) {
    // Check if 'data' is a list
    var dataList = json['data'] is List
        ? (json['data'] as List).map((i) => Datum.fromJson(i)).toList()
        : <Datum>[]; // handle the case where data is not a list

    return GetAlbumData(
      status: json['status'] ?? false,
      statusCode: json['status_code'] ?? 0,
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: dataList,
    );
  }
}

class Datum {
  int id;
  String image;
  bool isActive;
  DateTime createdAt;
  DateTime updatedAt;
  int artist;

  Datum({
    required this.id,
    required this.image,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.artist,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      id: json['id'] ?? 0,
      image: json['image'] ?? '',
      isActive: json['is_active'] ?? false,
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          json['updated_at'] ?? DateTime.now().toIso8601String()),
      artist: json['artist'] ?? 0,
    );
  }
}
