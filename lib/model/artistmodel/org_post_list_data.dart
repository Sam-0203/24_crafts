
// class OrgPostListData {
//   OrgPostListData({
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
//   late final List<Data> data;
  
//   OrgPostListData.fromJson(Map<String, dynamic> json){
//     status = json['status'] ?? false; // Handling null value
//     statusCode = json['status_code'];
//     code = json['code'];
//     message = json['message'];
//     data = json['data'] != null 
//         ? List.from(json['data']).map((e) => Data.fromJson(e)).toList()
//         : []; // Fallback to empty list if data is null
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['status'] = status;
//     _data['status_code'] = statusCode;
//     _data['code'] = code;
//     _data['message'] = message;
//     _data['data'] = data.map((e) => e.toJson()).toList();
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
//     contactEnable = json['contact_enable'] ?? false; // Handling null value
//     fullname = json['fullname'];
//     email = json['email'];
//     password = json['password'];
//     address = json['address'];
//     bio = json['bio'];
//     location = json['location'];
//     references = json['references'];
//     loginType = json['login_type'];
//     accountType = json['account_type'];
//     isActive = json['is_active'] ?? false; // Handling null value
//     isLoggedIn = json['is_logged_in'] ?? false; // Handling null value
//     lastLogin = json['last_login'];
//     termsAndConditions = json['terms_and_conditions'] ?? false; // Handling null value
//     isVerified = json['is_verified'] ?? false; // Handling null value
//     isRegistered = json['is_registered'] ?? false; // Handling null value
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


class OrgPostListData {
  OrgPostListData({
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

   late final List<Data> data; // Change to List<Data>

  OrgPostListData.fromJson(Map<String, dynamic> json) {
    status = json['status'] ?? false; // Handling null value
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];
    data = json['data'] != null
        ? List<Data>.from(json['data'].map((item) => Data.fromJson(item)))
        : []; // Convert to List<Data> or fallback to an empty list
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['status'] = status;
    _data['status_code'] = statusCode;
    _data['code'] = code;
    _data['message'] = message;
    _data['data'] = this.data.map((e) => e.toJson()).toList(); // Convert to JSON
    return _data;
  }
}
//   late final List<Data> data;
//   // late final Data data; // Change to single Data instance
  
//   OrgPostListData.fromJson(Map<String, dynamic> json) {
//     status = json['status'] ?? false; // Handling null value
//     statusCode = json['status_code'];
//     code = json['code'];
//     message = json['message'];
//     data = Data.fromJson(json['data']); // Directly map to a single Data instance
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['status'] = status;
//     _data['status_code'] = statusCode;
//     _data['code'] = code;
//     _data['message'] = message;
//     _data['data'] = data.toJson(); // Convert to JSON
//     return _data;
//   }
// }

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
  late final List<int> connectedArtist; // Change to List<int> based on the IDs
  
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
    isConnected = json['is_connected'] ?? false; // Handle null value
    connectedArtist = List<int>.from(json['connected_artist']); // Cast directly to List<int>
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
    _data['connected_artist'] = connectedArtist; // Return as List<int>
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
  late final List<dynamic> likedArtists; // Assuming it can be dynamic or empty

  Organization.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    languages = List<Language>.from(json['languages'].map((e) => Language.fromJson(e)));
    platforms = List<Platform>.from(json['platforms'].map((e) => Platform.fromJson(e)));
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    mobile = json['mobile'];
    profilePic = json['profile_pic'];
    contactEnable = json['contact_enable'] ?? false; // Handle null value
    fullname = json['fullname'];
    email = json['email'];
    password = json['password'];
    address = json['address'];
    bio = json['bio'];
    location = json['location'] ?? ''; // Handle null value
    references = json['references'] ?? ''; // Handle null value
    loginType = json['login_type'];
    accountType = json['account_type'];
    isActive = json['is_active'] ?? false; // Handle null value
    isLoggedIn = json['is_logged_in'] ?? false; // Handle null value
    lastLogin = json['last_login'];
    termsAndConditions = json['terms_and_conditions'] ?? false; // Handle null value
    isVerified = json['is_verified'] ?? false; // Handle null value
    isRegistered = json['is_registered'] ?? false; // Handle null value
    likedArtists = List<dynamic>.from(json['liked_artists']); // Cast directly to List<dynamic>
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
    _data['liked_artists'] = likedArtists; // Return as List<dynamic>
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


