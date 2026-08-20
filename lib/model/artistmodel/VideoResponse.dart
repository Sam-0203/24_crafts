class VideoResponse {
  bool? status;
  int? statusCode;
  int? code;
  String? message;
  List<VideoData>? data; // This will be a list even if it's just one video

  VideoResponse({
    this.status,
    this.statusCode,
    this.code,
    this.message,
    this.data,
  });

  // Factory constructor to parse JSON
  factory VideoResponse.fromJson(Map<String, dynamic> json) {
    List<VideoData>? videoData;

    if (json['data'] is List) {
      // If 'data' is a list of videos
      videoData = (json['data'] as List)
          .map((item) => VideoData.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (json['data'] is Map) {
      // If 'data' is a single video object
      videoData = [VideoData.fromJson(json['data'] as Map<String, dynamic>)];
    }

    return VideoResponse(
      status: json['status'],
      statusCode: json['status_code'],
      code: json['code'],
      message: json['message'],
      data: videoData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'status_code': statusCode,
      'code': code,
      'message': message,
      'data': data?.map((video) => video.toJson()).toList(),
    };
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

  // Factory constructor to parse JSON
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
