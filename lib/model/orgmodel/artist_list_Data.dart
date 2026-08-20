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
      status: json['status'] ?? false,
      statusCode: (json['status_code'] as num?)?.toInt() ?? 0,
      code: (json['code'] as num?)?.toInt() ?? 0,
      message: json['message']?.toString() ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => Data.fromJson(item as Map<String, dynamic>))
          .toList(),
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
    List<Languages> parseLanguages(dynamic raw) {
      if (raw is! List) return <Languages>[];
      return raw.map((e) => Languages.fromDynamic(e)).toList();
    }

    List<Intersts> parseInterests(dynamic raw) {
      if (raw is! List) return <Intersts>[];
      return raw.map((e) => Intersts.fromDynamic(e)).toList();
    }

    return Data(
      id: (json['id'] as num?)?.toInt() ?? 0,
      languages: parseLanguages(json['languages']),
      intersts: parseInterests(json['intersts']),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      loginType: json['login_type']?.toString() ?? '',
      accountType: json['account_type']?.toString() ?? '',
      profilePic: json['profile_pic']?.toString() ?? '',
      fullname: json['fullname']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      age: json['age'].toString(), // Ensure age is a string
      height: json['height'].toString(), // Ensure height is a string
      weight: json['weight'].toString(), // Ensure weight is a string
      bio: json['bio']?.toString() ?? '',
      membership: json['membership'] ?? false,
      location: json['location']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      contactEnable: json['contact_enable'] ?? false,
      address: json['address']?.toString() ?? '',
      yourStyle: json['your_style']?.toString() ?? '',
      certifications: json['certifications']?.toString(),
      references: json['references']?.toString() ?? '',
      isActive: json['is_active'] ?? false,
      isLoggedIn: json['is_logged_in'] ?? false,
      lastLogin: json['last_login']?.toString() ?? '',
      termsAndConditions: json['terms_and_conditions'] ?? false,
      isVerified: json['is_verified'] ?? false,
      isRegistered: json['is_registered'] ?? false,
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
    id = (json['id'] as num?)?.toInt() ?? 0;
    createdAt = json['created_at']?.toString() ?? '';
    name = json['name']?.toString() ?? '';
    updatedAt = json['updated_at']?.toString() ?? '';
  }

  factory Languages.fromDynamic(dynamic value) {
    if (value is Map<String, dynamic>) {
      return Languages.fromJson(value);
    }
    if (value is String) {
      return Languages(id: 0, createdAt: '', name: value, updatedAt: '');
    }
    return Languages(
      id: 0,
      createdAt: '',
      name: value?.toString() ?? '',
      updatedAt: '',
    );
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
    id = (json['id'] as num?)?.toInt() ?? 0;
    createdAt = json['created_at']?.toString() ?? '';
    name = json['name']?.toString() ?? '';
    updatedAt = json['updated_at']?.toString() ?? '';
  }

  factory Intersts.fromDynamic(dynamic value) {
    if (value is Map<String, dynamic>) {
      return Intersts.fromJson(value);
    }
    if (value is String) {
      return Intersts(id: 0, createdAt: '', name: value, updatedAt: '');
    }
    return Intersts(
      id: 0,
      createdAt: '',
      name: value?.toString() ?? '',
      updatedAt: '',
    );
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
