class Story {
  final int id;
  final int userId;
  final String mediaUrl;
  final String? createdAt;
  final String username;
  final String? profilePic;

  Story({
    required this.id,
    required this.userId,
    required this.mediaUrl,
    this.createdAt,
    required this.username,
    this.profilePic,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'],
      userId: json['user_id'],
      mediaUrl: json['video_url'] ?? json['media_url'] ?? '',
      createdAt: json['created_at'],
      username: json['username'] ?? '',
      profilePic: json['profile_pic'],
    );
  }
}
