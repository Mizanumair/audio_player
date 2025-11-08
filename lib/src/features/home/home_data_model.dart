class AudioMainResponse {
  final bool success;
  final String message;
  final AudioListResponse data;

  AudioMainResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AudioMainResponse.fromJson(Map<String, dynamic> json) {
    return AudioMainResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: AudioListResponse.fromJson(json['data']),
    );
  }
}

class AudioListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<AudioFeed> results;

  AudioListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory AudioListResponse.fromJson(Map<String, dynamic> json) {
    return AudioListResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List<dynamic>?)
          ?.map((e) => AudioFeed.fromJson(e))
          .toList() ??
          [],
    );
  }
}

class AudioFeed {
  final int id;
  final int author;
  final String userName;
  final bool showProfile;
  final String profileImage;
  final String content;
  final AudioData? audio;
  final String createdAt;
  final String timesAgo;
  final int viewsCount;
  final int totalLikes;
  final int commentsCount;
  final bool isFollowing;

  AudioFeed({
    required this.id,
    required this.author,
    required this.userName,
    required this.showProfile,
    required this.profileImage,
    required this.content,
    required this.audio,
    required this.createdAt,
    required this.timesAgo,
    required this.viewsCount,
    required this.totalLikes,
    required this.commentsCount,
    required this.isFollowing,
  });

  factory AudioFeed.fromJson(Map<String, dynamic> json) {
    return AudioFeed(
      id: json['id'] ?? 0,
      author: json['author'] ?? 0,
      userName: json['user_name'] ?? '',
      showProfile: json['show_profile'] ?? false,
      profileImage: json['profile_image'] ?? '',
      content: json['content'] ?? '',
      audio: json['audio'] != null ? AudioData.fromJson(json['audio']) : null,
      createdAt: json['created_at'] ?? '',
      timesAgo: json['times_ago'] ?? '',
      viewsCount: json['views_count'] ?? 0,
      totalLikes: json['total_likes'] ?? 0,
      commentsCount: json['comments_count'] ?? 0,
      isFollowing: json['is_following'] ?? false,
    );
  }
}

class AudioData {
  final int id;
  final int feedPost;
  final String title;
  final String audioUrl;
  final String coverImage;
  final String? duration;
  final String createdAt;
  final String updatedAt;

  AudioData({
    required this.id,
    required this.feedPost,
    required this.title,
    required this.audioUrl,
    required this.coverImage,
    this.duration,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AudioData.fromJson(Map<String, dynamic> json) {
    return AudioData(
      id: json['id'] ?? 0,
      feedPost: json['feed_post'] ?? 0,
      title: json['title'] ?? '',
      audioUrl: json['audio'] ?? '',
      coverImage: json['cover_image'] ?? '',
      duration: json['duration'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}
