// class GetArtistData {
//   final int? id;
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
//   final String? location;
//   final String email;
//   final bool contactEnable;
//   final String address;
//   final String yourStyle;
//   final String? certifications;
//   final String references;
//   final bool isActive;
//   final bool isLoggedIn;
//   final String lastLogin;
//   final bool termsAndConditions;
//   final bool isVerified;
//   final bool isRegistered;
//   final List<Languages> languages;
//   final List<Intersts> interests;

//   GetArtistData({
//     required this.id,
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
//     this.location,
//     required this.email,
//     required this.contactEnable,
//     required this.address,
//     required this.yourStyle,
//     this.certifications,
//     required this.references,
//     required this.isActive,
//     required this.isLoggedIn,
//     required this.lastLogin,
//     required this.termsAndConditions,
//     required this.isVerified,
//     required this.isRegistered,
//     required this.languages,
//     required this.interests,
//   });

//   factory GetArtistData.fromJson(Map<String, dynamic> json) {
//     List<Languages> parsedLanguages = [];
//     List<Intersts> parsedInterests = [];

//     if (json['languages'] != null) {
//       parsedLanguages = List.from(json['languages'])
//           .map((e) => Languages.fromJson(e))
//           .toList();
//     }

//     if (json['intersts'] != null) {
//       parsedInterests =
//           List.from(json['intersts']).map((e) => Intersts.fromJson(e)).toList();
//     }

//     return GetArtistData(
//       id: json['id'],
//       createdAt: json['created_at'],
//       updatedAt: json['updated_at'],
//       mobile: json['mobile'],
//       loginType: json['login_type'],
//       accountType: json['account_type'],
//       profilePic: json['profile_pic'],
//       fullname: json['fullname'],
//       gender: json['gender'],
//       age: json['age'].toString(),
//       height: json['height'].toString(),
//       weight: json['weight'].toString(),
//       bio: json['bio'],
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
//       languages: parsedLanguages,
//       interests: parsedInterests,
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

// class Intersts {
//   final int id;
//   final String createdAt;
//   final String name;
//   final String updatedAt;

//   Intersts({
//     required this.id,
//     required this.createdAt,
//     required this.name,
//     required this.updatedAt,
//   });

//   factory Intersts.fromJson(Map<String, dynamic> json) {
//     return Intersts(
//       id: json['id'],
//       createdAt: json['created_at'],
//       name: json['name'],
//       updatedAt: json['updated_at'],
//     );
//   }

//   static map(Function(dynamic interest) param0) {}
// }

// class GetArtistData {
//   final int? id;  // Made nullable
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
//   final String? location;
//   final String email;
//   final bool contactEnable;
//   final String address;
//   final String yourStyle;
//   final String? certifications;
//   final String references;
//   final bool isActive;
//   final bool isLoggedIn;
//   final String lastLogin;
//   final bool termsAndConditions;
//   final bool isVerified;
//   final bool isRegistered;
//   final List<Languages> languages;
//   final List<Intersts> interests;

//   GetArtistData({
//     this.id,  // Allow id to be null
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
//     this.location,
//     required this.email,
//     required this.contactEnable,
//     required this.address,
//     required this.yourStyle,
//     this.certifications,
//     required this.references,
//     required this.isActive,
//     required this.isLoggedIn,
//     required this.lastLogin,
//     required this.termsAndConditions,
//     required this.isVerified,
//     required this.isRegistered,
//     required this.languages,
//     required this.interests,
//   });

//   factory GetArtistData.fromJson(Map<String, dynamic> json) {
//     List<Languages> parsedLanguages = [];
//     List<Intersts> parsedInterests = [];

//     if (json['languages'] != null) {
//       parsedLanguages = List.from(json['languages'])
//           .map((e) => Languages.fromJson(e))
//           .toList();
//     }

//     if (json['intersts'] != null) {
//       parsedInterests = List.from(json['intersts'])
//           .map((e) => Intersts.fromJson(e))
//           .toList();
//     }

//     return GetArtistData(
//       id: json['id'],  // Now id can be null without causing an error
//       createdAt: json['created_at'] ?? '',
//       updatedAt: json['updated_at'] ?? '',
//       mobile: json['mobile'] ?? '',
//       loginType: json['login_type'] ?? '',
//       accountType: json['account_type'] ?? '',
//       profilePic: json['profile_pic'] ?? '',
//       fullname: json['fullname'] ?? '',
//       gender: json['gender'] ?? '',
//       age: json['age']?.toString() ?? '',  // Convert to string or provide a default
//       height: json['height']?.toString() ?? '',
//       weight: json['weight']?.toString() ?? '',
//       bio: json['bio'] ?? '',
//       location: json['location'],
//       email: json['email'] ?? '',
//       contactEnable: json['contact_enable'] ?? false,  // Ensure boolean is set
//       address: json['address'] ?? '',
//       yourStyle: json['your_style'] ?? '',
//       certifications: json['certifications'],
//       references: json['references'] ?? '',
//       isActive: json['is_active'] ?? false,
//       isLoggedIn: json['is_logged_in'] ?? false,
//       lastLogin: json['last_login'] ?? '',
//       termsAndConditions: json['terms_and_conditions'] ?? false,
//       isVerified: json['is_verified'] ?? false,
//       isRegistered: json['is_registered'] ?? false,
//       languages: parsedLanguages,
//       interests: parsedInterests,
//     );
//   }
// }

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
      id: (json['id'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }
}

class Intersts {
  final int id;
  final String createdAt;
  final String name;
  final String updatedAt;

  Intersts({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.updatedAt,
  });

  factory Intersts.fromJson(Map<String, dynamic> json) {
    return Intersts(
      id: (json['id'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }
}

class GetArtistData {
  final int id;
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
  final String? certifications;
  final String references;
  final bool isActive;
  final bool isLoggedIn;
  final String lastLogin;
  final bool termsAndConditions;
  final bool isVerified;
  final bool isRegistered;
  final List<Languages> languages;
  final List<Intersts> interests;

  GetArtistData({
    required this.id,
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
    required this.languages,
    required this.interests,
  });

  factory GetArtistData.fromJson(Map<String, dynamic> json) {
    List<Languages> parseLanguages(dynamic raw) {
      if (raw is! List) return <Languages>[];
      return raw.map((item) {
        if (item is Map<String, dynamic>) {
          return Languages.fromJson(item);
        }
        if (item is String) {
          return Languages(id: 0, createdAt: '', name: item, updatedAt: '');
        }
        return Languages(
            id: 0, createdAt: '', name: item.toString(), updatedAt: '');
      }).toList();
    }

    List<Intersts> parseInterests(dynamic raw) {
      if (raw is! List) return <Intersts>[];
      return raw.map((item) {
        if (item is Map<String, dynamic>) {
          return Intersts.fromJson(item);
        }
        if (item is String) {
          return Intersts(id: 0, createdAt: '', name: item, updatedAt: '');
        }
        return Intersts(
            id: 0, createdAt: '', name: item.toString(), updatedAt: '');
      }).toList();
    }

    return GetArtistData(
      id: (json['id'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      loginType: json['login_type']?.toString() ?? '',
      accountType: json['account_type']?.toString() ?? '',
      profilePic: json['profile_pic']?.toString() ?? '',
      fullname: json['fullname'] ?? '',
      gender: json['gender'] ?? '',
      age: json['age']?.toString() ?? '',
      height: json['height']?.toString() ?? '',
      weight: json['weight']?.toString() ?? '',
      bio: json['bio'] ?? '',
      membership: json['membership'] ?? false,
      location: json['location'] ?? '',
      email: json['email']?.toString() ?? '',
      contactEnable: json['contact_enable'] ?? false,
      address: json['address'] ?? '',
      yourStyle: json['your_style'] ?? '',
      certifications: json['certifications']?.toString(),
      references: json['references'] ?? '',
      isActive: json['is_active'] ?? false,
      isLoggedIn: json['is_logged_in'] ?? false,
      lastLogin: json['last_login']?.toString() ?? '',
      termsAndConditions: json['terms_and_conditions'] ?? false,
      isVerified: json['is_verified'] ?? false,
      isRegistered: json['is_registered'] ?? false,
      languages: parseLanguages(json['languages']),
      interests: parseInterests(json['intersts']),
    );
  }
}
