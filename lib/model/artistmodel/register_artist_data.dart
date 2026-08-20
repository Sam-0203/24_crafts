class RegisterArtistData {
  RegisterArtistData({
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
  late final Data data;

  RegisterArtistData.fromJson(Map<String, dynamic> json) {
    status = json['status'] ?? false;
    statusCode = json['status_code'] ?? 0;
    code = json['code'] ?? 0;
    message = (json['message'] ?? json['Message'] ?? '').toString();
    data = Data.fromJson(
        (json['data'] ?? <String, dynamic>{}) as Map<String, dynamic>);
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['status'] = status;
    _data['status_code'] = statusCode;
    _data['code'] = code;
    _data['message'] = message;
    _data['data'] = data.toJson();
    return _data;
  }
}

class Data {
  Data({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.mobile,
    required this.loginType,
    required this.accountType,
    this.otp,
    required this.isOtpVerified,
    this.otpCreatedAt,
    this.profilePic,
    required this.fullname,
    required this.gender,
    required this.age,
    required this.height,
    required this.weight,
    required this.bio,
    required this.membership,
    required this.location,
    required this.email,
    required this.contactEnable,
    required this.address,
    required this.yourStyle,
    this.certifications,
    required this.references,
    required this.isActive,
    required this.isLoggedIn,
    required this.lastLogin,
    required this.termsAndConditions,
    required this.isVerified,
    required this.isRegistered,
    required this.languages,
    required this.intersts,
  });
  late final int id;
  late final String createdAt;
  late final String updatedAt;
  late final String mobile;
  late final String loginType;
  late final String accountType;
  late final String? otp;
  late final bool isOtpVerified;
  late final String? otpCreatedAt;
  late final String? profilePic;
  late final String fullname;
  late final String gender;
  late final String age;
  late final String height;
  late final String weight;
  late final String bio;
  late final bool membership;
  late final String location;
  late final String email;
  late final bool contactEnable;
  late final String address;
  late final String yourStyle;
  late final String? certifications;
  late final String references;
  late final bool isActive;
  late final bool isLoggedIn;
  late final String lastLogin;
  late final bool termsAndConditions;
  late final bool isVerified;
  late final bool isRegistered;
  late final List<int> languages;
  late final List<int> intersts;

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    createdAt = (json['created_at'] ?? '').toString();
    updatedAt = (json['updated_at'] ?? '').toString();
    mobile = (json['mobile'] ?? '').toString();
    loginType = (json['login_type'] ?? '').toString();
    accountType = (json['account_type'] ?? '').toString();
    otp = json['otp']?.toString();
    isOtpVerified = json['is_otp_verified'] ?? false;
    otpCreatedAt = json['otp_created_at']?.toString();
    profilePic = json['profile_pic']?.toString();
    fullname = (json['fullname'] ?? '').toString();
    gender = (json['gender'] ?? '').toString();
    age = (json['age'] ?? '').toString();
    height = (json['height'] ?? '').toString();
    weight = (json['weight'] ?? '').toString();
    bio = (json['bio'] ?? '').toString();
    membership = json['membership'] ?? false;
    location = (json['location'] ?? '').toString();
    email = (json['email'] ?? '').toString();
    contactEnable = json['contact_enable'] ?? false;
    address = (json['address'] ?? '').toString();
    yourStyle = (json['your_style'] ?? '').toString();
    certifications = json['certifications'];
    references = (json['references'] ?? '').toString();
    isActive = json['is_active'] ?? false;
    isLoggedIn = json['is_logged_in'] ?? false;
    lastLogin = (json['last_login'] ?? '').toString();
    termsAndConditions = json['terms_and_conditions'] ?? false;
    isVerified = json['is_verified'] ?? false;
    isRegistered = json['is_registered'] ?? false;
    languages = _parseIntList(json['languages']);
    intersts = _parseIntList(json['intersts']);
  }

  static List<int> _parseIntList(dynamic value) {
    if (value is! List) return <int>[];
    return value
        .map((e) {
          if (e is int) return e;
          if (e is Map<String, dynamic> && e['id'] is int)
            return e['id'] as int;
          if (e is Map && e['id'] is int) return e['id'] as int;
          return null;
        })
        .whereType<int>()
        .toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['created_at'] = createdAt;
    _data['updated_at'] = updatedAt;
    _data['mobile'] = mobile;
    _data['login_type'] = loginType;
    _data['account_type'] = accountType;
    _data['otp'] = otp;
    _data['is_otp_verified'] = isOtpVerified;
    _data['otp_created_at'] = otpCreatedAt;
    _data['profile_pic'] = profilePic;
    _data['fullname'] = fullname;
    _data['gender'] = gender;
    _data['age'] = age;
    _data['height'] = height;
    _data['weight'] = weight;
    _data['bio'] = bio;
    _data['membership'] = membership;
    _data['location'] = location;
    _data['email'] = email;
    _data['contact_enable'] = contactEnable;
    _data['address'] = address;
    _data['your_style'] = yourStyle;
    _data['certifications'] = certifications;
    _data['references'] = references;
    _data['is_active'] = isActive;
    _data['is_logged_in'] = isLoggedIn;
    _data['last_login'] = lastLogin;
    _data['terms_and_conditions'] = termsAndConditions;
    _data['is_verified'] = isVerified;
    _data['is_registered'] = isRegistered;
    _data['languages'] = languages;
    _data['intersts'] = intersts;
    return _data;
  }
}
