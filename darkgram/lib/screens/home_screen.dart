import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/post_provider.dart';
import '../providers/story_provider.dart';
import '../widgets/post_card.dart';
import '../widgets/story_circle.dart';
import '../utils/theme.dart';
import 'package:image_picker/image_picker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.isAuthenticated) {
        Provider.of<PostProvider>(context, listen: false).fetchPosts(auth.token!);
        Provider.of<StoryProvider>(context, listen: false).fetchStories(auth.token!);
      }
    });
  }

  void _addStory() async {
    final picker = ImagePicker();
    final pickedFile = await showModalBottomSheet<XFile?>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Photo'),
              onTap: () async {
                final file = await picker.pickImage(source: ImageSource.gallery);
                Navigator.pop(context, file);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Video'),
              onTap: () async {
                final file = await picker.pickVideo(source: ImageSource.gallery);
                Navigator.pop(context, file);
              },
            ),
          ],
        ),
      ),
    );

    if (pickedFile != null) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final bytes = await pickedFile.readAsBytes();
      final storyProvider = Provider.of<StoryProvider>(context, listen: false);
      
      await storyProvider.createStory(
        auth.token!,
        bytes,
        pickedFile.path.split('/').last,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Story shared!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Darkgram',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Billabong',
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {}),
          IconButton(icon: const Icon(Icons.maps_ugc_outlined), onPressed: () {}),
        ],
      ),
      body: Consumer<PostProvider>(
        builder: (context, postProvider, _) {
          if (postProvider.isLoading && postProvider.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () async {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              await postProvider.fetchPosts(auth.token!);
            },
            child: CustomScrollView(
              slivers: [
                // Stories section
                SliverToBoxAdapter(
                  child: Consumer<StoryProvider>(
                    builder: (context, storyProvider, _) {
                      final auth = Provider.of<AuthProvider>(context, listen: false);
                      return Container(
                        height: 110,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppTheme.borderColor, width: 0.5)),
                        ),
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            StoryCircle(
                              username: 'Your Story',
                              isLive: false,
                              profilePic: auth.user?.profilePic,
                              onTap: _addStory,
                            ),
                            ...storyProvider.stories.map((story) => StoryCircle(
                              username: story.username,
                              isLive: false,
                              profilePic: story.profilePic,
                            )),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                
                // Posts feed
                if (postProvider.posts.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: Text('No posts yet')),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => PostCard(post: postProvider.posts[index]),
                      childCount: postProvider.posts.length,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
