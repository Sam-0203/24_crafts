class UpdateOrgProfileData {
  UpdateOrgProfileData({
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

  UpdateOrgProfileData.fromJson(Map<String, dynamic> json) {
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
    required this.createdAt,
    required this.updatedAt,
    required this.mobile,
    required this.profilePic,
    required this.contactEnable,
    required this.fullname,
    required this.email,
    required this.password,
    required this.address,
    required this.bio,
    required this.location,
    required this.references,
    required this.loginType,
    required this.accountType,
    required this.isActive,
    required this.isLoggedIn,
    required this.lastLogin,
    required this.termsAndConditions,
    required this.isVerified,
    required this.isRegistered,
    required this.languages,
    required this.platforms,
    required this.likedArtists,
  });

  late final int id;
  late final String createdAt;
  late final String updatedAt;
  late final String mobile;
  late final String profilePic;
  late final bool contactEnable;
  late final String fullname;
  late final String email;
  late final String password;
  late final String address;
  late final String bio;
  late final String location;
  late final String references;
  late final String loginType;
  late final String accountType;
  late final bool isActive;
  late final bool isLoggedIn;
  late final String lastLogin;
  late final bool termsAndConditions;
  late final bool isVerified;
  late final bool isRegistered;
  late final List<int> languages;
  late final List<int> platforms;
  late final List<int> likedArtists;

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    createdAt = json['created_at'] ?? '';
    updatedAt = json['updated_at'] ?? '';
    mobile = json['mobile'] ?? '';
    profilePic = json['profile_pic'] ?? '';
    contactEnable = json['contact_enable'] ?? false;
    fullname = json['fullname'] ?? '';
    email = json['email'] ?? '';
    password = json['password'] ?? '';
    address = json['address'] ?? '';
    bio = json['bio'] ?? '';
    location = json['location'] ?? '';
    references = json['references'] ?? '';
    loginType = json['login_type'] ?? '';
    accountType = json['account_type'] ?? '';
    isActive = json['is_active'] ?? false;
    isLoggedIn = json['is_logged_in'] ?? false;
    lastLogin = json['last_login'] ?? '';
    termsAndConditions = json['terms_and_conditions'] ?? false;
    isVerified = json['is_verified'] ?? false;
    isRegistered = json['is_registered'] ?? false;
    languages = List<int>.from(json['languages'] ?? []);
    platforms = List<int>.from(json['platforms'] ?? []);
    likedArtists = List<int>.from(json['liked_artists'] ?? []);
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['created_at'] = createdAt;
    _data['updated_at'] = updatedAt;
    _data['mobile'] = mobile;
    _data['profile_pic'] = profilePic;
    _data['contact_enable'] = contactEnable;
    _data['fullname'] = fullname;
    _data['email'] = email;
    _data['password'] = password;
    _data['address'] = address;
    _data['bio'] = bio;
    _data['location'] = location;
    _data['references'] = references;
    _data['login_type'] = loginType;
    _data['account_type'] = accountType;
    _data['is_active'] = isActive;
    _data['is_logged_in'] = isLoggedIn;
    _data['last_login'] = lastLogin;
    _data['terms_and_conditions'] = termsAndConditions;
    _data['is_verified'] = isVerified;
    _data['is_registered'] = isRegistered;
    _data['languages'] = languages;
    _data['platforms'] = platforms;
    _data['liked_artists'] = likedArtists;
    return _data;
  }
}