class ArtistListData {
  ArtistListData({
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
  final List<Data> data;

  factory ArtistListData.fromJson(Map<String, dynamic> json) {
    return ArtistListData(
      status: json['status'],
      statusCode: json['status_code'],
      code: json['code'],
      message: json['message'],
      data: List<Data>.from(json['data'].map((item) => Data.fromJson(item))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'status_code': statusCode,
      'code': code,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
    };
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
    this.certifications,
    required this.references,
    required this.isActive,
    required this.isLoggedIn,
    required this.lastLogin,
    required this.termsAndConditions,
    required this.isVerified,
    required this.isRegistered,
  });

  final int id;
  final List<Languages> languages;
  final List<Intersts> intersts;
  final String createdAt;
  final String updatedAt;
  final String mobile;
  final String loginType;
  final String accountType;
  final String profilePic;
  final String fullname;
  final String gender;
  final String age;
  final String height;
  final String weight;
  final String bio;
  final bool membership;
  final String location;
  final String email;
  final bool contactEnable;
  final String address;
  final String yourStyle;
  final String? certifications; // Nullable
  final String references;
  final bool isActive;
  final bool isLoggedIn;
  final String lastLogin;
  final bool termsAndConditions;
  final bool isVerified;
  final bool isRegistered;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'],
      languages: (json['languages'] as List<dynamic>)
          .map((e) => Languages.fromJson(e))
          .toList(),
      intersts: (json['intersts'] as List<dynamic>)
          .map((e) => Intersts.fromJson(e))
          .toList(),
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      mobile: json['mobile'],
      loginType: json['login_type'],
      accountType: json['account_type'],
      profilePic: json['profile_pic'],
      fullname: json['fullname'],
      gender: json['gender'],
      age: json['age'].toString(), // Ensure age is a string
      height: json['height'].toString(), // Ensure height is a string
      weight: json['weight'].toString(), // Ensure weight is a string
      bio: json['bio'],
      membership: json['membership'],
      location: json['location'],
      email: json['email'],
      contactEnable: json['contact_enable'],
      address: json['address'],
      yourStyle: json['your_style'],
      certifications: json['certifications'],
      references: json['references'],
      isActive: json['is_active'],
      isLoggedIn: json['is_logged_in'],
      lastLogin: json['last_login'],
      termsAndConditions: json['terms_and_conditions'],
      isVerified: json['is_verified'],
      isRegistered: json['is_registered'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'languages': languages.map((e) => e.toJson()).toList(),
      'intersts': intersts.map((e) => e.toJson()).toList(),
      'created_at': createdAt,
      'updated_at': updatedAt,
      'mobile': mobile,
      'login_type': loginType,
      'account_type': accountType,
      'profile_pic': profilePic,
      'fullname': fullname,
      'gender': gender,
      'age': age,
      'height': height,
      'weight': weight,
      'bio': bio,
      'membership': membership,
      'location': location,
      'email': email,
      'contact_enable': contactEnable,
      'address': address,
      'your_style': yourStyle,
      'certifications': certifications,
      'references': references,
      'is_active': isActive,
      'is_logged_in': isLoggedIn,
      'last_login': lastLogin,
      'terms_and_conditions': termsAndConditions,
      'is_verified': isVerified,
      'is_registered': isRegistered,
    };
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
    id = json['id'];
    createdAt = json['created_at'];
    name = json['name'];
    updatedAt = json['updated_at'];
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
    id = json['id'];
    createdAt = json['created_at'];
    name = json['name'];
    updatedAt = json['updated_at'];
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
