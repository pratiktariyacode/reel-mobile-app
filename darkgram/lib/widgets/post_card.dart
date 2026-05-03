import 'package:flutter/material.dart';
import '../widgets/video_player_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../providers/auth_provider.dart';
import '../providers/post_provider.dart';
import '../utils/theme.dart';

import '../screens/comment_screen.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final bool isDetailView;

  const PostCard({super.key, required this.post, this.isDetailView = false});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final postProvider = Provider.of<PostProvider>(context, listen: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.borderColor,
                backgroundImage: post.profilePic != null
                    ? CachedNetworkImageProvider(post.profilePic!)
                    : null,
                child: post.profilePic == null
                    ? const Icon(Icons.person, size: 20, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  post.username,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
            ],
          ),
        ),

        // Image / Video Placeholder
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 300, maxHeight: 500),
          color: AppTheme.cardBackground,
          child: post.videoUrl != null
              ? (post.mediaType == 'video'
                    ? DarkVideoPlayer(
                        videoUrl: post.videoUrl!,
                        autoPlay: isDetailView,
                        looping: true,
                      )
                    : CachedNetworkImage(
                        imageUrl: post.videoUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: AppTheme.cardBackground),
                        errorWidget: (context, url, error) =>
                            const Center(child: Icon(Icons.error)),
                      ))
              : const Center(
                  child: Icon(
                    Icons.image,
                    size: 50,
                    color: AppTheme.secondaryText,
                  ),
                ),
        ),

        // Action Buttons
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  post.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: post.isLiked ? Colors.red : Colors.white,
                ),
                onPressed: () => postProvider.toggleLike(auth.token!, post.id),
              ),
              IconButton(
                icon: const Icon(Icons.mode_comment_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CommentScreen(postId: post.id),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send_outlined),
                onPressed: () {},
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.bookmark_border),
                onPressed: () {},
              ),
            ],
          ),
        ),

        // Likes & Caption
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${post.likeCount} likes',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.white),
                  children: [
                    TextSpan(
                      text: '${post.username} ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: post.caption),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              if (post.commentCount > 0)
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CommentScreen(postId: post.id),
                    ),
                  ),
                  child: Text(
                    'View all ${post.commentCount} comments',
                    style: const TextStyle(
                      color: AppTheme.secondaryText,
                      fontSize: 14,
                    ),
                  ),
                ),
              const SizedBox(height: 5),
              Text(
                post.createdAt.split('T')[0], // Shows YYYY-MM-DD
                style: const TextStyle(
                  color: AppTheme.secondaryText,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
