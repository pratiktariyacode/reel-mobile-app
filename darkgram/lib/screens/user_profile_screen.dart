import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../providers/auth_provider.dart';
import '../providers/post_provider.dart';
import '../models/user.dart';
import '../models/post.dart';
import '../utils/theme.dart';
import 'post_detail_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final int userId;
  const UserProfileScreen({super.key, required this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  User? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  void _fetchUserProfile() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final response = await ApiService.getProfile(
        auth.token!,
        userId: widget.userId,
      );
      if (response.statusCode == 200) {
        setState(() {
          _user = User.fromJson(jsonDecode(response.body));
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      setState(() => _isLoading = false);
    }
  }

  void _toggleFollow() async {
    if (_user == null) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Optimistic UI update
    setState(() {
      _user = User(
        id: _user!.id,
        email: _user!.email,
        username: _user!.username,
        profilePic: _user!.profilePic,
        bio: _user!.bio,
        postCount: _user!.postCount,
        followerCount: _user!.isFollowing
            ? _user!.followerCount - 1
            : _user!.followerCount + 1,
        followingCount: _user!.followingCount,
        isFollowing: !_user!.isFollowing,
      );
    });

    try {
      await ApiService.toggleFollow(
        auth.token!,
        widget.userId,
        _user!.isFollowing,
      );
      // Optional: Refetch stats to be 100% sure
    } catch (e) {
      debugPrint('Error following user: $e');
      // Revert on error
      _fetchUserProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_user == null)
      return const Scaffold(body: Center(child: Text('User not found')));

    return Scaffold(
      appBar: AppBar(title: Text(_user!.username)),
      body: Consumer<PostProvider>(
        builder: (context, postProvider, _) {
          final userPosts = postProvider.posts
              .where((p) => p.userId == _user!.id)
              .toList();

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(),
                _buildBio(),
                _buildActions(),
                const Divider(),
                _buildPostGrid(userPosts),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: _user!.profilePic != null
                ? NetworkImage(_user!.profilePic!)
                : null,
            child: _user!.profilePic == null
                ? const Icon(Icons.person, size: 40)
                : null,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatColumn('Posts', '${_user!.postCount}'),
                _buildStatColumn('Followers', '${_user!.followerCount}'),
                _buildStatColumn('Following', '${_user!.followingCount}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  Widget _buildBio() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _user!.username,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(_user!.bio ?? '', style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _toggleFollow,
              style: ElevatedButton.styleFrom(
                backgroundColor: _user!.isFollowing
                    ? AppTheme.cardBackground
                    : AppTheme.primaryColor,
              ),
              child: Text(_user!.isFollowing ? 'Unfollow' : 'Follow'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              child: const Text(
                'Message',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostGrid(List<Post> posts) {
    return posts.isEmpty
        ? const Padding(
            padding: EdgeInsets.all(20),
            child: Text('No posts yet'),
          )
        : GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PostDetailScreen(post: post),
                  ),
                ),
                child: post.videoUrl != null
                    ? Image.network(post.videoUrl!, fit: BoxFit.cover)
                    : Container(color: Colors.grey),
              );
            },
          );
  }
}
