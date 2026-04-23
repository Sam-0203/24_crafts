class ALogindata {
  bool status;
  int statusCode;
  int code;
  String message;
  Data data;

  ALogindata({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });
}

class Data {
  String token;

  Data({
    required this.token,
  });
}
