// class OrgMsgtoArtistData {
//   OrgMsgtoArtistData({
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

//   OrgMsgtoArtistData.fromJson(Map<String, dynamic> json) {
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
//     required this.message,
//     required this.isRead,
//     required this.timestamp,
//     required this.artist,
//     required this.organization,
//   });
//   late final int id;
//   late final String message;
//   late final bool isRead;
//   late final String timestamp;
//   late final int artist;
//   late final int organization;

//   Data.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     message = json['message'];
//     isRead = json['is_read'];
//     timestamp = json['timestamp'];
//     artist = json['artist'];
//     organization = json['organization'];
//   }

//   Map<String, dynamic> toJson() {
//     final _data = <String, dynamic>{};
//     _data['id'] = id;
//     _data['message'] = message;
//     _data['is_read'] = isRead;
//     _data['timestamp'] = timestamp;
//     _data['artist'] = artist;
//     _data['organization'] = organization;
//     return _data;
//   }
// }
class OrgMsgtoArtistData {
  // Constructor
  OrgMsgtoArtistData({
    required this.status,
    required this.statusCode,
    required this.code,
    required this.message,
    required this.data, // This should be an instance of Data
  });

  late final bool status;
  late final int statusCode;
  late final int code;
  late final String message;
  late final ArtistData data; // Assuming 'data' should contain artist info

  // Factory constructor for creating an instance from JSON
  OrgMsgtoArtistData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    code = json['code'];
    message = json['message'];

    // Parse the artist data
    data = ArtistData.fromJson(json['data']); // Update this to reflect actual response
  }

  // Method to convert instance back to JSON
  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['status'] = status;
    _data['status_code'] = statusCode;
    _data['code'] = code;
    _data['message'] = message;
    _data['data'] = data.toJson(); // Convert data to JSON
    return _data;
  }
}

// Assuming the artist's data should be parsed separately
class ArtistData {
  ArtistData({
    required this.id,
    required this.languages,
    required this.interests,
  });

  late final int id;
  late final List<Language> languages; // Change based on actual structure
  late final List<Interest> interests; // Change based on actual structure

  ArtistData.fromJson(Map<String, dynamic> json) {
    id = json['id'];

    // Parse the languages and interests lists
    // languages = List<Language>.from(json['languages'].map((x) => Language.fromJson(x)));
    // interests = List<Interest>.from(json['intersts'].map((x) => Interest.fromJson(x))); // Note the typo in 'interests'
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'languages': languages.map((x) => x.toJson()).toList(),
      'intersts': interests.map((x) => x.toJson()).toList(), // Adjust accordingly
    };
  }
}

// Define the Language model
class Language {
  Language({
    required this.id,
    required this.name,
  });

  late final int id;
  late final String name;

  Language.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

// Define the Interest model
class Interest {
  Interest({
    required this.id,
    required this.name,
  });

  late final int id;
  late final String name;

  Interest.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
