import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../providers/post_provider.dart';
import '../providers/auth_provider.dart';
import '../models/post.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Consumer<PostProvider>(
        builder: (context, postProvider, _) {
          final reels = postProvider.posts
              .where(
                (post) => post.mediaType == 'video' || post.videoUrl != null,
              )
              .toList();

          if (reels.isEmpty) {
            return const Center(
              child: Text(
                'No Reels yet.\nUpload one!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
            );
          }

          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: reels.length,
            itemBuilder: (context, index) {
              return ReelItem(post: reels[index]);
            },
          );
        },
      ),
    );
  }
}

class ReelItem extends StatefulWidget {
  final Post post;
  const ReelItem({super.key, required this.post});

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    if (widget.post.videoUrl == null || widget.post.videoUrl!.isEmpty) {
      debugPrint('Reel Error: videoUrl is null or empty');
      return;
    }

    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.post.videoUrl!),
    );
    try {
      await _controller.initialize();
      _controller.setLooping(true);
      _controller.play();
      if (mounted) setState(() => _isInitialized = true);
    } catch (e) {
      debugPrint('Reel Error during init: $e');
      if (mounted)
        setState(() => _isInitialized = false); // Ensure it's not stuck
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final postProvider = Provider.of<PostProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video Player
          GestureDetector(
            onTap: () {
              if (!_isInitialized) return;
              setState(() {
                if (_controller.value.isPlaying) {
                  _controller.pause();
                  _isPlaying = false;
                } else {
                  _controller.play();
                  _isPlaying = true;
                }
              });
            },
            child: widget.post.videoUrl == null
                ? const Center(
                    child: Text(
                      'No Video URL',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : _isInitialized
                ? Center(
                    child: AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
                  )
                : const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 10),
                        Text(
                          'Loading Video...',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
          ),

          // Play/Pause Overlay Animation
          if (!_isPlaying)
            const Center(
              child: Icon(Icons.play_arrow, color: Colors.white54, size: 80),
            ),

          // Bottom Info Gradient
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.5),
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.4, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Content Box
          Positioned(
            bottom: 30,
            left: 15,
            right: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: widget.post.profilePic != null
                          ? NetworkImage(widget.post.profilePic!)
                          : null,
                      child: widget.post.profilePic == null
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      widget.post.username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'Follow',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.post.caption,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.music_note, color: Colors.white, size: 16),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Original Audio • ${widget.post.username}',
                        style: const TextStyle(color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Side Actions
          Positioned(
            bottom: 40,
            right: 15,
            child: Column(
              children: [
                _buildAction(
                  Icon(
                    widget.post.isLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: widget.post.isLiked ? Colors.red : Colors.white,
                    size: 30,
                  ),
                  '${widget.post.likeCount}',
                  () => postProvider.toggleLike(auth.token!, widget.post.id),
                ),
                _buildAction(
                  const Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white,
                    size: 30,
                  ),
                  '${widget.post.commentCount}',
                  () {},
                ),
                _buildAction(
                  const Icon(
                    Icons.send_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                  '',
                  () {},
                ),
                _buildAction(
                  const Icon(Icons.more_vert, color: Colors.white, size: 28),
                  '',
                  () {},
                ),
                const SizedBox(height: 10),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.white, width: 2),
                    image: widget.post.profilePic != null
                        ? DecorationImage(
                            image: NetworkImage(widget.post.profilePic!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: widget.post.profilePic == null
                      ? const Icon(
                          Icons.music_note,
                          color: Colors.white,
                          size: 15,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAction(Widget icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          IconButton(
            onPressed: onTap,
            icon: icon,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
