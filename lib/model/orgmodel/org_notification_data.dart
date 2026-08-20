// Artist model
// class OrgNotificationData {
//   final int id;
//   final List<dynamic> languages;
//   final List<dynamic> interests;
//   final String createdAt;
//   final String updatedAt;
//   final String mobile;
//   final String loginType;
//   final String accountType;
//   final String profilePic;
//   final String fullname;
//   final String gender;
//   final String age;
//   final String height;
//   final String weight;
//   final String bio;
//   final bool membership;
//   final String location;
//   final String email;
//   final bool contactEnable;
//   final String address;
//   final String yourStyle;
//   final dynamic certifications;
//   final String references;
//   final bool isActive;
//   final bool isLoggedIn;
//   final String lastLogin;
//   final bool termsAndConditions;
//   final bool isVerified;
//   final bool isRegistered;

//   OrgNotificationData({
//     required this.id,
//     required this.languages,
//     required this.interests,
//     required this.createdAt,
//     required this.updatedAt,
//     required this.mobile,
//     required this.loginType,
//     required this.accountType,
//     required this.profilePic,
//     required this.fullname,
//     required this.gender,
//     required this.age,
//     required this.height,
//     required this.weight,
//     required this.bio,
//     required this.membership,
//     required this.location,
//     required this.email,
//     required this.contactEnable,
//     required this.address,
//     required this.yourStyle,
//     required this.certifications,
//     required this.references,
//     required this.isActive,
//     required this.isLoggedIn,
//     required this.lastLogin,
//     required this.termsAndConditions,
//     required this.isVerified,
//     required this.isRegistered,
//   });

//   factory OrgNotificationData.fromJson(Map<String, dynamic> json) {
//     return OrgNotificationData(
//       id: json['id'],
//       languages: json['languages'],
//       interests: json['intersts'],
//       createdAt: json['created_at'],
//       updatedAt: json['updated_at'],
//       mobile: json['mobile'],
//       loginType: json['login_type'],
//       accountType: json['account_type'],
//       profilePic: json['profile_pic'],
//       fullname: json['fullname'],
//       gender: json['gender'],
//       age: json['age'],
//       height: json['height'],
//       weight: json['weight'],
//       bio: json['bio'],
//       membership: json['membership'],
//       location: json['location'],
//       email: json['email'],
//       contactEnable: json['contact_enable'],
//       address: json['address'],
//       yourStyle: json['your_style'],
//       certifications: json['certifications'],
//       references: json['references'],
//       isActive: json['is_active'],
//       isLoggedIn: json['is_logged_in'],
//       lastLogin: json['last_login'],
//       termsAndConditions: json['terms_and_conditions'],
//       isVerified: json['is_verified'],
//       isRegistered: json['is_registered'],
//     );
//   }
// }

// // Organization model
// class Organization {
//   final int id;
//   final List<dynamic> languages;
//   final List<dynamic> platforms;
//   final String createdAt;
//   final String updatedAt;
//   final String mobile;
//   final String profilePic;
//   final bool contactEnable;
//   final String fullname;
//   final String email;
//   final String password;
//   final String address;
//   final String bio;
//   final String location;
//   final String references;
//   final String loginType;
//   final String accountType;
//   final bool isActive;
//   final bool isLoggedIn;
//   final String lastLogin;
//   final bool termsAndConditions;
//   final bool isVerified;
//   final bool isRegistered;
//   final List<dynamic> likedArtists;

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

//   factory Organization.fromJson(Map<String, dynamic> json) {
//     return Organization(
//       id: json['id'],
//       languages: json['languages'],
//       platforms: json['platforms'],
//       createdAt: json['created_at'],
//       updatedAt: json['updated_at'],
//       mobile: json['mobile'],
//       profilePic: json['profile_pic'],
//       contactEnable: json['contact_enable'],
//       fullname: json['fullname'],
//       email: json['email'],
//       password: json['password'],
//       address: json['address'],
//       bio: json['bio'],
//       location: json['location'],
//       references: json['references'],
//       loginType: json['login_type'],
//       accountType: json['account_type'],
//       isActive: json['is_active'],
//       isLoggedIn: json['is_logged_in'],
//       lastLogin: json['last_login'],
//       termsAndConditions: json['terms_and_conditions'],
//       isVerified: json['is_verified'],
//       isRegistered: json['is_registered'],
//       likedArtists: json['liked_artists'],
//     );
//   }
// }

// // Notification model
// class Notification {
//   final int id;
//   final Artist artist;
//   final Organization organization;
//   final String message;
//   final bool isRead;
//   final String timestamp;

//   Notification({
//     required this.id,
//     required this.artist,
//     required this.organization,
//     required this.message,
//     required this.isRead,
//     required this.timestamp,
//   });

//   factory Notification.fromJson(Map<String, dynamic> json) {
//     return Notification(
//       id: json['id'],
//       artist: Artist.fromJson(json['artist']),
//       organization: Organization.fromJson(json['organization']),
//       message: json['message'],
//       isRead: json['is_read'],
//       timestamp: json['timestamp'],
//     );
//   }
// }

// // Main response class
// class NotificationResponse {
//   final bool status;
//   final int statusCode;
//   final int code;
//   final String message;
//   final List<Notification> data;

//   NotificationResponse({
//     required this.status,
//     required this.statusCode,
//     required this.code,
//     required this.message,
//     required this.data,
//   });

//   factory NotificationResponse.fromJson(Map<String, dynamic> json) {
//     return NotificationResponse(
//       status: json['status'],
//       statusCode: json['status_code'],
//       code: json['code'],
//       message: json['message'],
//       data: List<Notification>.from(json['data'].map((item) => Notification.fromJson(item))),
//     );
//   }
// }


class OrgNotificationData {
  OrgNotificationData({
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
  late final List<Data> data;
  
  OrgNotificationData.fromJson(Map<String, dynamic> json){
    status = json['status'];
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];
    data = List.from(json['data']).map((e)=>Data.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['status'] = status;
    _data['status_code'] = statusCode;
    _data['code'] = code;
    _data['message'] = message;
    _data['data'] = data.map((e)=>e.toJson()).toList();
    return _data;
  }
}

class Data {
  Data({
    required this.id,
    required this.artist,
    required this.organization,
    required this.message,
    required this.timestamp,
    required this.isRead,
  });
  late final int id;
  late final Artist artist;
  late final Organization organization;
  late final String message;
  late final String timestamp;
  late final bool isRead;
  
  Data.fromJson(Map<String, dynamic> json){
    id = json['id'];
    artist = Artist.fromJson(json['artist']);
    organization = Organization.fromJson(json['organization']);
    message = json['message'];
    timestamp = json['timestamp'];
    isRead = json['is_read'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['artist'] = artist.toJson();
    _data['organization'] = organization.toJson();
    _data['message'] = message;
    _data['timestamp'] = timestamp;
    _data['is_read'] = isRead;
    return _data;
  }
}

class Artist {
  Artist({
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
  late final String? certifications;
  late final String references;
  late final bool isActive;
  late final bool isLoggedIn;
  late final String lastLogin;
  late final bool termsAndConditions;
  late final bool isVerified;
  late final bool isRegistered;
  
  Artist.fromJson(Map<String, dynamic> json){
    id = json['id'];
    languages = List.from(json['languages']).map((e)=>Languages.fromJson(e)).toList();
    intersts = List.from(json['intersts']).map((e)=>Intersts.fromJson(e)).toList();
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    mobile = json['mobile'];
    loginType = json['login_type'];
    accountType = json['account_type'];
    profilePic = json['profile_pic'];
    fullname = json['fullname'];
    gender = json['gender'];
    age = json['age'];
    height = json['height'];
    weight = json['weight'];
    bio = json['bio'];
    membership = json['membership'];
    location = json['location'];
    email = json['email'];
    contactEnable = json['contact_enable'];
    address = json['address'];
    yourStyle = json['your_style'];
    certifications = null;
    references = json['references'];
    isActive = json['is_active'];
    isLoggedIn = json['is_logged_in'];
    lastLogin = json['last_login'];
    termsAndConditions = json['terms_and_conditions'];
    isVerified = json['is_verified'];
    isRegistered = json['is_registered'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['languages'] = languages.map((e)=>e.toJson()).toList();
    _data['intersts'] = intersts.map((e)=>e.toJson()).toList();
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
  
  Languages.fromJson(Map<String, dynamic> json){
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
  
  Intersts.fromJson(Map<String, dynamic> json){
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
  late final List<dynamic> languages;
  late final List<dynamic> platforms;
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
  
  Organization.fromJson(Map<String, dynamic> json){
    id = json['id'];
    languages = List.castFrom<dynamic, dynamic>(json['languages']);
    platforms = List.castFrom<dynamic, dynamic>(json['platforms']);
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
    likedArtists = List.castFrom<dynamic, dynamic>(json['liked_artists']);
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['id'] = id;
    _data['languages'] = languages;
    _data['platforms'] = platforms;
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
