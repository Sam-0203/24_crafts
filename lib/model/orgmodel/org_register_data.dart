class OrgRegisterData {
  OrgRegisterData({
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
  
  OrgRegisterData.fromJson(Map<String, dynamic> json){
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
    required this.createdAt,
    required this.updatedAt,
    required this.mobile,
    required this.profilePic,
    required this.contactEnable,
    required this.fullname,
    required this.email,
    required this.address,
    required this.bio,
    required this.location,
    required this.references,
    required this.accountType,
    required this.isVerified,
    required this.isRegistered,
  });
  late final int id;
  late final String createdAt;
  late final String updatedAt;
  late final String mobile;
  late final String profilePic;
  late final bool contactEnable;
  late final String fullname;
  late final String email;
  late final String address;
  late final String bio;
  late final String location;
  late final String references;
  late final String accountType;
  late final bool isVerified;
  late final bool isRegistered;
  
  Data.fromJson(Map<String, dynamic> json){
    id = json['id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    mobile = json['mobile'];
    profilePic = json['profile_pic'];
    contactEnable = json['contact_enable'];
    fullname = json['fullname'];
    email = json['email'];
    address = json['address'];
    bio = json['bio'];
    location = json['location'];
    references = json['references'];
    accountType = json['account_type'];
    isVerified = json['is_verified'];
    isRegistered = json['is_registered'];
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
    _data['address'] = address;
    _data['bio'] = bio;
    _data['location'] = location;
    _data['references'] = references;
    _data['account_type'] = accountType;
    _data['is_verified'] = isVerified;
    _data['is_registered'] = isRegistered;
    return _data;
  }
}