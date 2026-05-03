class Comment {
  final int id;
  final int postId;
  final int userId;
  final String text;
  final String username;
  final String? profilePic;
  final String createdAt;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.text,
    required this.username,
    this.profilePic,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      postId: json['post_id'],
      userId: json['user_id'],
      text: json['comment_text'] ?? json['comment'] ?? '',
      username: json['username'] ?? 'User',
      profilePic: json['profile_pic'],
      createdAt: json['created_at'] ?? DateTime.now().toIso8601String(),
    );
  }
}
