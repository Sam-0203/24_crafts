class GetVideoData {
  bool? status;
  int? statusCode;
  int? code;
  String? message;
  List<VideoData>? data;

  GetVideoData({
    this.status,
    this.statusCode,
    this.code,
    this.message,
    this.data,
  });

  factory GetVideoData.fromJson(Map<String, dynamic> json) {
    return GetVideoData(
      status: json['status'],
      statusCode: json['status_code'],
      code: json['code'],
      message: json['message'],
      data: (json['data'] is List)
          ? (json['data'] as List).map((item) => VideoData.fromJson(item as Map<String, dynamic>)).toList()
          : [VideoData.fromJson(json['data'] as Map<String, dynamic>)],
    );
  }
}

class VideoData {
  int? id;
  String? video;
  bool? isActive;
  String? createdAt;
  String? updatedAt;
  int? artist;

  VideoData({
    this.id,
    this.video,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.artist,
  });

  factory VideoData.fromJson(Map<String, dynamic> json) {
    return VideoData(
      id: json['id'],
      video: json['video'],
      isActive: json['is_active'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      artist: json['artist'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'video': video,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'artist': artist,
    };
  }
}