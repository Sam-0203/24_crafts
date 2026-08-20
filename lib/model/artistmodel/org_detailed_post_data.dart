// class OrgDetailedPostData {
//   OrgDetailedPostData({
//     required this.status,
//     required this.statusCode,
//     required this.code,
//     required this.message,
//     required this.data,
//   });

//   late final bool status;
//   late final int statusCode;
//   late final int code;
//   late final String message;
//   late final Data data;

//   OrgDetailedPostData.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     statusCode = json['status_code'];
//     code = json['code'];
//     message = json['message'];
//     data = Data.fromJson(json['data']);
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['status'] = status;
//     _data['status_code'] = statusCode;
//     _data['code'] = code;
//     _data['message'] = message;
//     _data['data'] = data.toJson();
//     return _data;
//   }
// }

// class Data {
//   Data({
//     required this.id,
//     required this.organization,
//     required this.characterTitle,
//     required this.lookingFor,
//     required this.gender,
//     required this.age,
//     required this.lastDate,
//     required this.createdAt,
//     required this.updatedAt,
//     required this.isConnected,
//     required this.connectedArtist,
//   });

//   late final int id;
//   late final Organization organization;
//   late final String characterTitle;
//   late final String lookingFor;
//   late final String gender;
//   late final String age;
//   late final String lastDate;
//   late final String createdAt;
//   late final String updatedAt;
//   late final bool isConnected;
//   late final List<int> connectedArtist;

//   Data.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     organization = Organization.fromJson(json['organization']);
//     characterTitle = json['character_title'];
//     lookingFor = json['looking_for'];
//     gender = json['gender'];
//     age = json['age'];
//     lastDate = json['last_date'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//     isConnected = json['is_connected'];
//     connectedArtist = List<int>.from(json['connected_artist'] ?? []);
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['id'] = id;
//     _data['organization'] = organization.toJson();
//     _data['character_title'] = characterTitle;
//     _data['looking_for'] = lookingFor;
//     _data['gender'] = gender;
//     _data['age'] = age;
//     _data['last_date'] = lastDate;
//     _data['created_at'] = createdAt;
//     _data['updated_at'] = updatedAt;
//     _data['is_connected'] = isConnected;
//     _data['connected_artist'] = connectedArtist;
//     return _data;
//   }
// }

// class Organization {
//   Organization({
//     required this.id,
//     required this.languages,
//     required this.platforms,
//     required this.createdAt,
//     required this.updatedAt,
//     required this.mobile,
//     required this.profilePic,
//     required this.contactEnable,
//     required this.fullname,
//     required this.email,
//     required this.password,
//     required this.address,
//     required this.bio,
//     required this.location,
//     required this.references,
//     required this.loginType,
//     required this.accountType,
//     required this.isActive,
//     required this.isLoggedIn,
//     required this.lastLogin,
//     required this.termsAndConditions,
//     required this.isVerified,
//     required this.isRegistered,
//     required this.likedArtists,
//   });

//   late final int id;
//   late final List<OrgLanguage> languages;
//   late final List<OrgPlatform> platforms;
//   late final String createdAt;
//   late final String updatedAt;
//   late final String mobile;
//   late final String profilePic;
//   late final bool contactEnable;
//   late final String fullname;
//   late final String email;
//   late final String? password;
//   late final String address;
//   late final String bio;
//   late final String location;
//   late final String references;
//   late final String loginType;
//   late final String accountType;
//   late final bool isActive;
//   late final bool isLoggedIn;
//   late final String lastLogin;
//   late final bool termsAndConditions;
//   late final bool isVerified;
//   late final bool isRegistered;
//   late final List<int> likedArtists;

//   Organization.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     languages = (json['languages'] as List<dynamic>?)
//             ?.map((e) => OrgLanguage.fromJson(e))
//             .toList() ??
//         [];
//     platforms = (json['platforms'] as List<dynamic>?)
//             ?.map((e) => OrgPlatform.fromJson(e))
//             .toList() ??
//         [];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//     mobile = json['mobile'];
//     profilePic = json['profile_pic'];
//     contactEnable = json['contact_enable'];
//     fullname = json['fullname'];
//     email = json['email'];
//     password = json['password'];
//     address = json['address'];
//     bio = json['bio'];
//     location = json['location'];
//     references = json['references'];
//     loginType = json['login_type'];
//     accountType = json['account_type'];
//     isActive = json['is_active'];
//     isLoggedIn = json['is_logged_in'];
//     lastLogin = json['last_login'];
//     termsAndConditions = json['terms_and_conditions'];
//     isVerified = json['is_verified'];
//     isRegistered = json['is_registered'];
//     likedArtists = List<int>.from(json['liked_artists'] ?? []);
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['id'] = id;
//     _data['languages'] = languages.map((e) => e.toJson()).toList();
//     _data['platforms'] = platforms.map((e) => e.toJson()).toList();
//     _data['created_at'] = createdAt;
//     _data['updated_at'] = updatedAt;
//     _data['mobile'] = mobile;
//     _data['profile_pic'] = profilePic;
//     _data['contact_enable'] = contactEnable;
//     _data['fullname'] = fullname;
//     _data['email'] = email;
//     _data['password'] = password;
//     _data['address'] = address;
//     _data['bio'] = bio;
//     _data['location'] = location;
//     _data['references'] = references;
//     _data['login_type'] = loginType;
//     _data['account_type'] = accountType;
//     _data['is_active'] = isActive;
//     _data['is_logged_in'] = isLoggedIn;
//     _data['last_login'] = lastLogin;
//     _data['terms_and_conditions'] = termsAndConditions;
//     _data['is_verified'] = isVerified;
//     _data['is_registered'] = isRegistered;
//     _data['liked_artists'] = likedArtists;
//     return _data;
//   }
// }

// class OrgLanguage {
//   OrgLanguage({
//     required this.id,
//     required this.createdAt,
//     required this.name,
//     required this.updatedAt,
//   });

//   late final int id;
//   late final String createdAt;
//   late final String name;
//   late final String updatedAt;

//   OrgLanguage.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     createdAt = json['created_at'];
//     name = json['name'];
//     updatedAt = json['updated_at'];
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['id'] = id;
//     _data['created_at'] = createdAt;
//     _data['name'] = name;
//     _data['updated_at'] = updatedAt;
//     return _data;
//   }
// }

// class OrgPlatform {
//   OrgPlatform({
//     required this.id,
//     required this.createdAt,
//     required this.name,
//     required this.updatedAt,
//   });

//   late final int id;
//   late final String createdAt;
//   late final String name;
//   late final String updatedAt;

//   OrgPlatform.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     createdAt = json['created_at'];
//     name = json['name'];
//     updatedAt = json['updated_at'];
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['id'] = id;
//     _data['created_at'] = createdAt;
//     _data['name'] = name;
//     _data['updated_at'] = updatedAt;
//     return _data;
//   }
// }

// ✅ FIXED: All 'late final' removed
// ✅ factory constructor pattern used (standard Flutter approach)
// ✅ null safety added for all fields
// ✅ isConnected is non-final so it can be updated in setState

class OrgDetailedPostData {
  final bool status;
  final int statusCode;
  final int code;
  final String message;
  final DetailedData data;

  OrgDetailedPostData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  factory OrgDetailedPostData.fromJson(Map<String, dynamic> json) {
    return OrgDetailedPostData(
      status: json['status'] ?? false,
      statusCode: json['status_code'] ?? 0,
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: DetailedData.fromJson(json['data'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'status_code': statusCode,
        'code': code,
        'message': message,
        'data': data.toJson(),
      };
}

class DetailedData {
  final int id;
  final DetailedOrganization organization;
  final String characterTitle;
  final String lookingFor;
  final String gender;
  final String age;
  final String lastDate;
  final String createdAt;
  final String updatedAt;
  bool isConnected; // ✅ non-final: setState lo update possible
  final List<int> connectedArtist;

  DetailedData({
    required this.id,
    required this.organization,
    required this.characterTitle,
    required this.lookingFor,
    required this.gender,
    required this.age,
    required this.lastDate,
    required this.createdAt,
    required this.updatedAt,
    required this.isConnected,
    required this.connectedArtist,
  });

  factory DetailedData.fromJson(Map<String, dynamic> json) {
    return DetailedData(
      id: json['id'] ?? 0,
      organization: DetailedOrganization.fromJson(
          json['organization'] as Map<String, dynamic>? ?? {}),
      characterTitle: json['character_title'] ?? '',
      lookingFor: json['looking_for'] ?? '',
      gender: json['gender'] ?? '',
      age: json['age'] ?? '',
      lastDate: json['last_date'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      isConnected: json['is_connected'] ?? false, // ✅ null safe
      connectedArtist: (json['connected_artist'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'organization': organization.toJson(),
        'character_title': characterTitle,
        'looking_for': lookingFor,
        'gender': gender,
        'age': age,
        'last_date': lastDate,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'is_connected': isConnected,
        'connected_artist': connectedArtist,
      };
}

class DetailedOrganization {
  final int id;
  final List<OrgLanguage> languages;
  final List<OrgPlatform> platforms;
  final String createdAt;
  final String updatedAt;
  final String mobile;
  final String profilePic;
  final bool contactEnable;
  final String fullname;
  final String email;
  final String? password; // ✅ nullable — sensitive field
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
  final List<int> likedArtists;

  DetailedOrganization({
    required this.id,
    required this.languages,
    required this.platforms,
    required this.createdAt,
    required this.updatedAt,
    required this.mobile,
    required this.profilePic,
    required this.contactEnable,
    required this.fullname,
    required this.email,
    this.password,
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
    required this.likedArtists,
  });

  factory DetailedOrganization.fromJson(Map<String, dynamic> json) {
    return DetailedOrganization(
      id: json['id'] ?? 0,
      languages: (json['languages'] as List<dynamic>?)
              ?.map((e) => OrgLanguage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      platforms: (json['platforms'] as List<dynamic>?)
              ?.map((e) => OrgPlatform.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      mobile: json['mobile']?.toString() ??
          '', // ✅ toString() — int or string రావచ్చు
      profilePic: json['profile_pic'] ?? '',
      contactEnable: json['contact_enable'] ?? false,
      fullname: json['fullname'] ?? '',
      email: json['email'] ?? '',
      password: json['password'], // nullable ok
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
      likedArtists: (json['liked_artists'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'languages': languages.map((e) => e.toJson()).toList(),
        'platforms': platforms.map((e) => e.toJson()).toList(),
        'created_at': createdAt,
        'updated_at': updatedAt,
        'mobile': mobile,
        'profile_pic': profilePic,
        'contact_enable': contactEnable,
        'fullname': fullname,
        'email': email,
        'password': password,
        'address': address,
        'bio': bio,
        'location': location,
        'references': references,
        'login_type': loginType,
        'account_type': accountType,
        'is_active': isActive,
        'is_logged_in': isLoggedIn,
        'last_login': lastLogin,
        'terms_and_conditions': termsAndConditions,
        'is_verified': isVerified,
        'is_registered': isRegistered,
        'liked_artists': likedArtists,
      };
}

class OrgLanguage {
  final int id;
  final String createdAt;
  final String name;
  final String updatedAt;

  OrgLanguage({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  factory OrgLanguage.fromJson(Map<String, dynamic> json) {
    return OrgLanguage(
      id: json['id'] ?? 0,
      createdAt: json['created_at'] ?? '',
      name: json['name'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'created_at': createdAt,
        'name': name,
        'updated_at': updatedAt,
      };
}

class OrgPlatform {
  final int id;
  final String createdAt;
  final String name;
  final String updatedAt;

  OrgPlatform({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  factory OrgPlatform.fromJson(Map<String, dynamic> json) {
    return OrgPlatform(
      id: json['id'] ?? 0,
      createdAt: json['created_at'] ?? '',
      name: json['name'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'created_at': createdAt,
        'name': name,
        'updated_at': updatedAt,
      };
}
