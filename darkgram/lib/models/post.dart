class Post {
  final int id;
  final int userId;
  final String? videoUrl;
  final String caption;
  final String? thumbnailUrl;
  final String mediaType;
  final String createdAt;
  final String username;
  final String email;
  final String? profilePic;
  final int likeCount;
  final int commentCount;
  final bool isLiked;

  Post({
    required this.id,
    required this.userId,
    this.videoUrl,
    required this.caption,
    this.thumbnailUrl,
    required this.mediaType,
    required this.createdAt,
    required this.username,
    required this.email,
    this.profilePic,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['user_id'],
      videoUrl: json['video_url'], // matching backend postModel.js line 5
      caption: json['caption'] ?? '',
      thumbnailUrl: json['thumbnail_url'],
      mediaType: json['media_type'] ?? 'video',
      createdAt: json['created_at'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      profilePic: json['profile_pic'],
      likeCount: json['like_count'] ?? 0,
      commentCount: json['comment_count'] ?? 0,
      isLiked: json['is_liked'] ?? false,
    );
  }
}
