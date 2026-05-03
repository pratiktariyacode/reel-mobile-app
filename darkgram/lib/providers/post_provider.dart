import 'dart:convert';
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/post.dart';

class PostProvider with ChangeNotifier {
  List<Post> _posts = [];
  bool _isLoading = false;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;

  Future<void> fetchPosts(String token) async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getPosts(token);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _posts = data.map((item) => Post.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching posts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleLike(String token, int postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      final wasLiked = post.isLiked;
      
      _posts[index] = Post(
        id: post.id,
        userId: post.userId,
        videoUrl: post.videoUrl,
        caption: post.caption,
        thumbnailUrl: post.thumbnailUrl,
        mediaType: post.mediaType,
        createdAt: post.createdAt,
        username: post.username,
        email: post.email,
        profilePic: post.profilePic,
        likeCount: wasLiked ? post.likeCount - 1 : post.likeCount + 1,
        commentCount: post.commentCount,
        isLiked: !wasLiked,
      );
      notifyListeners();

      try {
        final response = await ApiService.toggleLike(token, postId);
        if (response.statusCode != 200) {
          _posts[index] = post;
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Error toggling like: $e');
        _posts[index] = post;
        notifyListeners();
      }
    }
  }

  Future<void> updatePost(String token, int postId, String newCaption) async {
    try {
      final response = await ApiService.updatePost(token, postId, newCaption);
      if (response.statusCode == 200) {
        final index = _posts.indexWhere((p) => p.id == postId);
        if (index != -1) {
          final oldPost = _posts[index];
          _posts[index] = Post(
            id: oldPost.id,
            userId: oldPost.userId,
            videoUrl: oldPost.videoUrl,
            caption: newCaption,
            thumbnailUrl: oldPost.thumbnailUrl,
            mediaType: oldPost.mediaType,
            createdAt: oldPost.createdAt,
            username: oldPost.username,
            email: oldPost.email,
            profilePic: oldPost.profilePic,
            likeCount: oldPost.likeCount,
            commentCount: oldPost.commentCount,
            isLiked: oldPost.isLiked,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error updating post: $e');
    }
  }

  Future<void> deletePost(String token, int postId) async {
    try {
      final response = await ApiService.deletePost(token, postId);
      if (response.statusCode == 200) {
        _posts.removeWhere((p) => p.id == postId);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error deleting post: $e');
    }
  }
}
