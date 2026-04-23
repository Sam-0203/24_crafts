class LanguagesData {
  bool status;
  int statusCode;
  int code;
  String message;
  List<Language> data;

  LanguagesData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  factory LanguagesData.fromJson(Map<String, dynamic> json) {
    return LanguagesData(
      status: json['status'] ??
          false, // Provide a default value if 'status' is missing
      statusCode: json['status_code'] ??
          0, // Provide a default value if 'status_code' is missing
      code: json['code'] ?? 0, // Provide a default value if 'code' is missing
      message: json['message'] ??
          '', // Provide a default value if 'message' is missing
      data: (json['data'] as List).map((e) => Language.fromJson(e)).toList(),
    );
  }
}

class Language {
  int id;
  DateTime createdAt;
  String name;
  DateTime updatedAt;

  Language({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      id: json['id'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      name: json['name'] ?? 'Unknown',
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }
}