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
  
//   OrgDetailedPostData.fromJson(Map<String, dynamic> json){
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
  
//   Data.fromJson(Map<String, dynamic> json){
//     id = json['id'];
//     organization = Organization.fromJson(json['organization']);
//     characterTitle = json['character_title'];
//     lookingFor = json['looking_for'];
//     gender = json['gender'];
//     age = json['age'];
//     lastDate = json['last_date'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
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
//   late final List<Languages> languages;
//   late final List<Platforms> platforms;
//   late final String createdAt;
//   late final String updatedAt;
//   late final String mobile;
//   late final String profilePic;
//   late final bool contactEnable;
//   late final String fullname;
//   late final String email;
//   late final String password;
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
//   late final List<dynamic> likedArtists;
  
//   Organization.fromJson(Map<String, dynamic> json){
//     id = json['id'];
//     languages = List.from(json['languages']).map((e)=>Languages.fromJson(e)).toList();
//     platforms = List.from(json['platforms']).map((e)=>Platforms.fromJson(e)).toList();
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
//     likedArtists = List.castFrom<dynamic, dynamic>(json['liked_artists']);
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['id'] = id;
//     _data['languages'] = languages.map((e)=>e.toJson()).toList();
//     _data['platforms'] = platforms.map((e)=>e.toJson()).toList();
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

// class Languages {
//   Languages({
//     required this.id,
//     required this.createdAt,
//     required this.name,
//     required this.updatedAt,
//   });
//   late final int id;
//   late final String createdAt;
//   late final String name;
//   late final String updatedAt;
  
//   Languages.fromJson(Map<String, dynamic> json){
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

// class Platforms {
//   Platforms({
//     required this.id,
//     required this.createdAt,
//     required this.name,
//     required this.updatedAt,
//   });
//   late final int id;
//   late final String createdAt;
//   late final String name;
//   late final String updatedAt;
  
//   Platforms.fromJson(Map<String, dynamic> json){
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


class OrgDetailedPostData {
  OrgDetailedPostData({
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

  OrgDetailedPostData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];
    data = Data.fromJson(json['data']);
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
    required this.isConnected,
    required this.connectedArtist,
  });

  late final int id;
  late final Organization organization;
  late final String characterTitle;
  late final String lookingFor;
  late final String gender;
  late final String age;
  late final String lastDate;
  late final String createdAt;
  late final String updatedAt;
  late final bool isConnected;
  late final List<int> connectedArtist;

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    organization = Organization.fromJson(json['organization']);
    characterTitle = json['character_title'];
    lookingFor = json['looking_for'];
    gender = json['gender'];
    age = json['age'];
    lastDate = json['last_date'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    isConnected = json['is_connected'];
    connectedArtist = List<int>.from(json['connected_artist']);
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
    _data['is_connected'] = isConnected;
    _data['connected_artist'] = connectedArtist;
    return _data;
  }
}

class Organization {
  Organization({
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
    required this.likedArtists,
  });

  late final int id;
  late final List<Language> languages;
  late final List<Platform> platforms;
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
  late final List<dynamic> likedArtists;

  Organization.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    languages = List.from(json['languages']).map((e) => Language.fromJson(e)).toList();
    platforms = List.from(json['platforms']).map((e) => Platform.fromJson(e)).toList();
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    mobile = json['mobile'];
    profilePic = json['profile_pic'];
    contactEnable = json['contact_enable'];
    fullname = json['fullname'];
    email = json['email'];
    password = json['password'];
    address = json['address'];
    bio = json['bio'];
    location = json['location'];
    references = json['references'];
    loginType = json['login_type'];
    accountType = json['account_type'];
    isActive = json['is_active'];
    isLoggedIn = json['is_logged_in'];
    lastLogin = json['last_login'];
    termsAndConditions = json['terms_and_conditions'];
    isVerified = json['is_verified'];
    isRegistered = json['is_registered'];
    likedArtists = json['liked_artists'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['languages'] = languages.map((e) => e.toJson()).toList();
    _data['platforms'] = platforms.map((e) => e.toJson()).toList();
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
    _data['liked_artists'] = likedArtists;
    return _data;
  }
}

class Language {
  Language({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  late final int id;
  late final String createdAt;
  late final String name;
  late final String updatedAt;

  Language.fromJson(Map<String, dynamic> json) {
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

class Platform {
  Platform({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  late final int id;
  late final String createdAt;
  late final String name;
  late final String updatedAt;

  Platform.fromJson(Map<String, dynamic> json) {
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
