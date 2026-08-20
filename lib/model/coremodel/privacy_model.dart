// class PrivacyModel {
//   final bool status;
//   final int statusCode;
//   final int code;
//   final String message;
//   final List<String> data;

//   PrivacyModel({
//     required this.status,
//     required this.statusCode,
//     required this.code,
//     required this.message,
//     required this.data,
//   });

//   factory PrivacyModel.fromJson(Map<String, dynamic> json) {
//     return PrivacyModel(
//       status: json['status'] ?? false,
//       statusCode: json['status_code'] ?? 0,
//       code: json['code'] ?? 0,
//       message: json['message'] ?? '',
//       data: List<String>.from(json['data'] ?? []),
//     );
//   }
// }
class PrivacyModel {
  final bool status;
  final int statusCode;
  final int code;
  final String message;
  final List<PrivacyData> data;

  PrivacyModel({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  factory PrivacyModel.fromJson(Map<String, dynamic> json) {
    return PrivacyModel(
      status: json['status'] ?? false,
      statusCode: json['status_code'] ?? 0,
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => PrivacyData.fromJson(e))
          .toList(),
    );
  }
}


class PrivacyData {
  final int id;
  final String heading;
  final String title;
  final String description;

  PrivacyData({
    required this.id,
    required this.heading,
    required this.title,
    required this.description,
  });

  factory PrivacyData.fromJson(Map<String, dynamic> json) {
    return PrivacyData(
      id: json['id'] ?? 0,
      heading: json['heading'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

