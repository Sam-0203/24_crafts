class CreateAccountOrg {
  bool status;
  int statusCode;
  int code;
  String message;

  CreateAccountOrg({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
  });

  factory CreateAccountOrg.fromJson(Map<String, dynamic> json) {
    return CreateAccountOrg(
      status: json['status'],
      statusCode: json['status_code'],
      code: json['code'],
      message: json['message'],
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