import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../providers/auth_provider.dart';
import '../models/comment.dart';
import '../utils/theme.dart';

class CommentScreen extends StatefulWidget {
  final int postId;
  const CommentScreen({super.key, required this.postId});

  @override
  State<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends State<CommentScreen> {
  final TextEditingController _commentController = TextEditingController();
  List<Comment> _comments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  void _fetchComments() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final response = await ApiService.getComments(auth.token!, widget.postId);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _comments = data.map((json) => Comment.fromJson(json)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching comments: $e');
      setState(() => _isLoading = false);
    }
  }

  void _addComment() async {
    if (_commentController.text.isEmpty) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final response = await ApiService.addComment(
        auth.token!,
        widget.postId,
        _commentController.text,
      );
      if (response.statusCode == 200) {
        _commentController.clear();
        _fetchComments(); // Reload comments
      }
    } catch (e) {
      debugPrint('Error adding comment: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Comments')),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _comments.isEmpty
                    ? const Center(child: Text('No comments yet'))
                    : ListView.builder(
                        itemCount: _comments.length,
                        itemBuilder: (context, index) {
                          final comment = _comments[index];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 15,
                              backgroundImage: comment.profilePic != null ? NetworkImage(comment.profilePic!) : null,
                              child: comment.profilePic == null ? const Icon(Icons.person, size: 15) : null,
                            ),
                            title: Text(comment.username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text(comment.text, style: const TextStyle(color: Colors.white, fontSize: 14)),
                            trailing: Text(
                              comment.createdAt.split('T')[0],
                              style: const TextStyle(color: Colors.grey, fontSize: 10),
                            ),
                          );
                        },
                      ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      hintText: 'Add a comment...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _addComment,
                  child: const Text('Post', style: TextStyle(color: AppTheme.primaryColor)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
