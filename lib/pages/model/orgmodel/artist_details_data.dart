class ArtistDetilsData {
  ArtistDetilsData({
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

  ArtistDetilsData.fromJson(Map<String, dynamic> json) {
    status = json['status'] ?? false;
    statusCode = json['status_code'] ?? 0;
    code = json['code'] ?? 0;
    message = json['message'] ?? '';
    data = Data.fromJson(json['data'] ?? {});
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
    required this.languages,
    required this.intersts,
    required this.createdAt,
    required this.updatedAt,
    required this.mobile,
    required this.loginType,
    required this.accountType,
    required this.profilePic,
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
    required this.certifications,
    required this.references,
    required this.isActive,
    required this.isLoggedIn,
    required this.lastLogin,
    required this.termsAndConditions,
    required this.isVerified,
    required this.isRegistered,
  });

  late final int id;
  late final List<Languages> languages;
  late final List<Intersts> intersts;
  late final String createdAt;
  late final String updatedAt;
  late final String mobile;
  late final String loginType;
  late final String accountType;
  late final String profilePic;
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
  late final String certifications;
  late final String references;
  late final bool isActive;
  late final bool isLoggedIn;
  late final String lastLogin;
  late final bool termsAndConditions;
  late final bool isVerified;
  late final bool isRegistered;

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    languages = (json['languages'] as List<dynamic>?)
            ?.map((e) => Languages.fromJson(e))
            .toList() ??
        [];
    intersts = (json['intersts'] as List<dynamic>?)
            ?.map((e) => Intersts.fromJson(e))
            .toList() ??
        [];
    createdAt = json['created_at'] ?? '';
    updatedAt = json['updated_at'] ?? '';
    mobile = json['mobile'] ?? '';
    loginType = json['login_type'] ?? '';
    accountType = json['account_type'] ?? '';
    profilePic = json['profile_pic'] ?? '';
    fullname = json['fullname'] ?? '';
    gender = json['gender'] ?? '';
    age = json['age'] ?? '';
    height = json['height'] ?? '';
    weight = json['weight'] ?? '';
    bio = json['bio'] ?? '';
    membership = json['membership'] ?? false;
    location = json['location'] ?? '';
    email = json['email'] ?? '';
    contactEnable = json['contact_enable'] ?? false;
    address = json['address'] ?? '';
    yourStyle = json['your_style'] ?? '';
    certifications = json['certifications'] ?? '';
    references = json['references'] ?? '';
    isActive = json['is_active'] ?? false;
    isLoggedIn = json['is_logged_in'] ?? false;
    lastLogin = json['last_login'] ?? '';
    termsAndConditions = json['terms_and_conditions'] ?? false;
    isVerified = json['is_verified'] ?? false;
    isRegistered = json['is_registered'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['languages'] = languages.map((e) => e.toJson()).toList();
    _data['intersts'] = intersts.map((e) => e.toJson()).toList();
    _data['created_at'] = createdAt;
    _data['updated_at'] = updatedAt;
    _data['mobile'] = mobile;
    _data['login_type'] = loginType;
    _data['account_type'] = accountType;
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
    return _data;
  }
}

class Languages {
  Languages({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  late final int id;
  late final String createdAt;
  late final String name;
  late final String updatedAt;

  Languages.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    createdAt = json['created_at'] ?? '';
    name = json['name'] ?? '';
    updatedAt = json['updated_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['created_at'] = createdAt;
    _data['name'] = name;
    _data['updated_at'] = updatedAt;
    return _data;
  }
}

class Intersts {
  Intersts({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  late final int id;
  late final String createdAt;
  late final String name;
  late final String updatedAt;

  Intersts.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    createdAt = json['created_at'] ?? '';
    name = json['name'] ?? '';
    updatedAt = json['updated_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['created_at'] = createdAt;
    _data['name'] = name;
    _data['updated_at'] = updatedAt;
    return _data;
  }
}