class CreatePostData {
  CreatePostData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  final bool status;
  final int statusCode;
  final int code;
  final String message;
  final Data data;

  factory CreatePostData.fromJson(Map<String, dynamic> json) {
    return CreatePostData(
      status: json['status'] ?? false,
      statusCode: json['status_code'] ?? 0,
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: Data.fromJson(json['data'] ?? {}),
    );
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
    required this.organization,
    required this.characterTitle,
    required this.lookingFor,
    required this.gender,
    required this.age,
    required this.lastDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final Organization organization;
  final String characterTitle;
  final String lookingFor;
  final String gender;
  final String age;
  final String lastDate;
  final String createdAt;
  final String updatedAt;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'] ?? 0,
      organization: Organization.fromJson(json['organization'] ?? {}),
      characterTitle: json['character_title'] ?? '',
      lookingFor: json['looking_for'] ?? '',
      gender: json['gender'] ?? '',
      age: json['age'] ?? '',
      lastDate: json['last_date'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['organization'] = organization.toJson();
    _data['character_title'] = characterTitle;
    _data['looking_for'] = lookingFor;
    _data['gender'] = gender;
    _data['age'] = age;
    _data['last_date'] = lastDate;
    _data['created_at'] = createdAt;
    _data['updated_at'] = updatedAt;
    return _data;
  }
}

class Organization {
  Organization({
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

  final int id;
  final String createdAt;
  final String updatedAt;
  final String mobile;
  final String profilePic;
  final bool contactEnable;
  final String fullname;
  final String email;
  final String password;
  final String address;
  final String bio;
  final String location;
  final String references;
  final String loginType;
  final String accountType;
  final bool isActive;
  final bool isLoggedIn;
  final String lastLogin;
  final bool termsAndConditions;
  final bool isVerified;
  final bool isRegistered;
  final List<int> languages;
  final List<int> platforms;
  final List<int> likedArtists;

  factory Organization.fromJson(Map<String, dynamic> json) {
    return Organization(
      id: json['id'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      mobile: json['mobile'] ?? '',
      profilePic: json['profile_pic'] ?? '',
      contactEnable: json['contact_enable'] ?? false,
      fullname: json['fullname'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      address: json['address'] ?? '',
      bio: json['bio'] ?? '',
      location: json['location'] ?? '',
      references: json['references'] ?? '',
      loginType: json['login_type'] ?? '',
      accountType: json['account_type'] ?? '',
      isActive: json['is_active'] ?? false,
      isLoggedIn: json['is_logged_in'] ?? false,
      lastLogin: json['last_login'] ?? '',
      termsAndConditions: json['terms_and_conditions'] ?? false,
      isVerified: json['is_verified'] ?? false,
      isRegistered: json['is_registered'] ?? false,
      languages: List<int>.from(json['languages'] ?? []),
      platforms: List<int>.from(json['platforms'] ?? []),
      likedArtists: List<int>.from(json['liked_artists'] ?? []),
    );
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