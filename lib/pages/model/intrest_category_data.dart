class IntrestsCategoryData {
  bool status;
  int statusCode;
  int code;
  String message;
  List<Intrests> data;

  IntrestsCategoryData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  factory IntrestsCategoryData.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      throw ArgumentError('Invalid JSON: Null');
    }
    return IntrestsCategoryData(
      status: json['status'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data:
          (json['data'] as List?)?.map((i) => Intrests.fromJson(i)).toList() ??
              [],
    );
  }
}

class Intrests {
  int id;
  DateTime createdAt;
  String name;
  DateTime updatedAt;

  Intrests({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  factory Intrests.fromJson(Map<String, dynamic> json) {
    return Intrests(
      id: json['id'] ?? 0, // Default to 0 if null
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      name: json['name'] ?? 'Unknown', // Default to 'Unknown' if null
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }
}