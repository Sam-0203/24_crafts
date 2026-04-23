// class LikedListData {
//   final bool status;
//   final int statusCode;
//   final int code;
//   final String message;
//   final List<Data> data;

//   LikedListData({
//     required this.status,
//     required this.statusCode,
//     required this.code,
//     required this.message,
//     required this.data,
//   });

//   factory LikedListData.fromJson(Map<String, dynamic> json) {
//     return LikedListData(
//       status: json['status'],
//       statusCode: json['status_code'],
//       code: json['code'],
//       message: json['message'],
//       data: (json['data'] as List).map((e) => Data.fromJson(e)).toList(),
//     );
//   }
// }

// class Data {
//   final int id;
//   final List<Languages> languages;
//   final List<Interests> interests;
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
//   final String certifications;
//   final String references;
//   final bool isActive;
//   final bool isLoggedIn;
//   final String lastLogin;
//   final bool termsAndConditions;
//   final bool isVerified;
//   final bool isRegistered;

//   Data({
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

//   factory Data.fromJson(Map<String, dynamic> json) {
//     return Data(
//       id: json['id'] ??
//           0, // Default value or handle differently if 'id' can't be null
//       languages: (json['languages'] != null)
//           ? List<Languages>.from(
//               json['languages'].map((x) => Languages.fromJson(x)))
//           : [],
//       interests: (json['interests'] != null)
//           ? List<Interests>.from(
//               json['interests'].map((x) => Interests.fromJson(x)))
//           : [],
//       createdAt: json['created_at'] ?? '',
//       updatedAt: json['updated_at'] ?? '',
//       mobile: json['mobile'] ?? '',
//       loginType: json['login_type'] ?? '',
//       accountType: json['account_type'] ?? '',
//       profilePic: json['profile_pic'] ?? '',
//       fullname: json['fullname'] ?? '',
//       gender: json['gender'] ?? '',
//       age: json['age'] ?? '',
//       height: json['height'] ?? '',
//       weight: json['weight'] ?? '',
//       bio: json['bio'] ?? '',
//       membership: json['membership'] ?? false,
//       location: json['location'] ?? '',
//       email: json['email'] ?? '',
//       contactEnable: json['contact_enable'] ?? false,
//       address: json['address'] ?? '',
//       yourStyle: json['your_style'] ?? '',
//       certifications: json['certifications'] ?? '',
//       references: json['references'] ?? '',
//       isActive: json['is_active'] ?? false,
//       isLoggedIn: json['is_logged_in'] ?? false,
//       lastLogin: json['last_login'] ?? '',
//       termsAndConditions: json['terms_and_conditions'] ?? false,
//       isVerified: json['is_verified'] ?? false,
//       isRegistered: json['is_registered'] ?? false,
//     );
//   }
// }

// class Languages {
//   final int id;
//   final String createdAt;
//   final String name;
//   final String updatedAt;

//   Languages({
//     required this.id,
//     required this.createdAt,
//     required this.name,
//     required this.updatedAt,
//   });

//   factory Languages.fromJson(Map<String, dynamic> json) {
//     return Languages(
//       id: json['id'],
//       createdAt: json['created_at'],
//       name: json['name'],
//       updatedAt: json['updated_at'],
//     );
//   }
// }

// class Interests {
//   final int id;
//   final String createdAt;
//   final String name;
//   final String updatedAt;

//   Interests({
//     required this.id,
//     required this.createdAt,
//     required this.name,
//     required this.updatedAt,
//   });

//   factory Interests.fromJson(Map<String, dynamic> json) {
//     return Interests(
//       id: json['id'],
//       createdAt: json['created_at'],
//       name: json['name'],
//       updatedAt: json['updated_at'],
//     );
//   }
// }


class LikedListData {
  final bool status;
  final int statusCode;
  final int code;
  final String message;
  final List<Data> data;

  LikedListData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data,
  });

  factory LikedListData.fromJson(Map<String, dynamic> json) {
    return LikedListData(
      status: json['status'],
      statusCode: json['status_code'],
      code: json['code'],
      message: json['message'],
      data: (json['data'] as List).map((e) => Data.fromJson(e)).toList(),
    );
  }
}

class Data {
  final int id;
  final List<Languages> languages;
  final List<Interests> interests;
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
  final String certifications;
  final String references;
  final bool isActive;
  final bool isLoggedIn;
  final String lastLogin;
  final bool termsAndConditions;
  final bool isVerified;
  final bool isRegistered;

  Data({
    required this.id,
    required this.languages,
    required this.interests,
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

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'] ?? 0,
      languages: (json['languages'] != null)
          ? List<Languages>.from(json['languages'].map((x) => Languages.fromJson(x)))
          : [],
      interests: (json['intersts'] != null) // Handle misspelled key
          ? List<Interests>.from(json['intersts'].map((x) => Interests.fromJson(x)))
          : [],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      mobile: json['mobile'] ?? '',
      loginType: json['login_type'] ?? '',
      accountType: json['account_type'] ?? '',
      profilePic: json['profile_pic'] ?? '',
      fullname: json['fullname'] ?? '',
      gender: json['gender'] ?? '',
      age: json['age'] ?? '',
      height: json['height'] ?? '',
      weight: json['weight'] ?? '',
      bio: json['bio'] ?? '',
      membership: json['membership'] ?? false,
      location: json['location'] ?? '',
      email: json['email'] ?? '',
      contactEnable: json['contact_enable'] ?? false,
      address: json['address'] ?? '',
      yourStyle: json['your_style'] ?? '',
      certifications: json['certifications'] ?? '',
      references: json['references'] ?? '',
      isActive: json['is_active'] ?? false,
      isLoggedIn: json['is_logged_in'] ?? false,
      lastLogin: json['last_login'] ?? '',
      termsAndConditions: json['terms_and_conditions'] ?? false,
      isVerified: json['is_verified'] ?? false,
      isRegistered: json['is_registered'] ?? false,
    );
  }
}

class Languages {
  final int id;
  final String createdAt;
  final String name;
  final String updatedAt;

  Languages({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  factory Languages.fromJson(Map<String, dynamic> json) {
    return Languages(
      id: json['id'],
      createdAt: json['created_at'],
      name: json['name'],
      updatedAt: json['updated_at'],
    );
  }
}
class Interests {
  final int id;
  final String createdAt;
  final String name;
  final String updatedAt;

  Interests({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  factory Interests.fromJson(Map<String, dynamic> json) {
    return Interests(
      id: json['id'],
      createdAt: json['created_at'],
      name: json['name'],
      updatedAt: json['updated_at'],
    );
  }
}
