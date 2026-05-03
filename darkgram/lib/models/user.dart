class User {
  final int id;
  final String email;
  final String username;
  final String? profilePic;
  final String? bio;
  final int postCount;
  final int followerCount;
  final int followingCount;
  final bool isFollowing;

  User({
    required this.id,
    required this.email,
    required this.username,
    this.profilePic,
    this.bio,
    this.postCount = 0,
    this.followerCount = 0,
    this.followingCount = 0,
    this.isFollowing = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] ?? {};
    return User(
      id: json['id'],
      email: json['email'] ?? '',
      username: json['username'] ?? 'User${json['id']}',
      profilePic: json['profile_pic'],
      bio: json['bio'],
      postCount: stats['post_count'] ?? 0,
      followerCount: stats['follower_count'] ?? 0,
      followingCount: stats['following_count'] ?? 0,
      isFollowing: json['is_following'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'profile_pic': profilePic,
      'bio': bio,
      'stats': {
        'post_count': postCount,
        'follower_count': followerCount,
        'following_count': followingCount,
      }
    };
  }
}
