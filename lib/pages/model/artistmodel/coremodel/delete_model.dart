class DeleteModel {
  final bool status;
  final int statusCode;
  final int code;
  final String message;

  DeleteModel({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
  });

  factory DeleteModel.fromJson(Map<String, dynamic> json) {
    return DeleteModel(
      status: json['status'] as bool,
      statusCode: json['status_code'] as int,
      code: json['code'] as int,
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'status_code': statusCode,
      'code': code,
      'message': message,
    };
  }
}
