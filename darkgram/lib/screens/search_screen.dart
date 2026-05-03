import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../providers/auth_provider.dart';
import '../providers/post_provider.dart';
import '../models/user.dart';
import '../utils/theme.dart';
import 'post_detail_screen.dart';
import 'user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  List<User> _searchResults = [];
  bool _isLoading = false;
  bool _isSearching = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Fetch posts for explorer grid if not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final postProvider = Provider.of<PostProvider>(context, listen: false);
      if (postProvider.posts.isEmpty) {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        if (auth.token != null) {
          postProvider.fetchPosts(auth.token!);
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isSearching = true;
    });

    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final response = await ApiService.searchUsers(auth.token!, query);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _searchResults = data.map((json) => User.fromJson(json)).toList();
        });
      }
    } catch (e) {
      debugPrint('Search error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: const InputDecoration(
              hintText: 'Search...',
              prefixIcon: Icon(
                Icons.search,
                color: AppTheme.secondaryText,
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
        bottom: _isSearching
            ? TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
                tabs: const [
                  Tab(text: 'Top'),
                  Tab(text: 'Accounts'),
                  Tab(text: 'Tags'),
                  Tab(text: 'Places'),
                ],
              )
            : null,
      ),
      body: _isSearching ? _buildSearchResults() : _buildExplorerGrid(),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_searchResults.isEmpty) {
      return const Center(
        child: Text('No results found', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final user = _searchResults[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: user.profilePic != null
                ? NetworkImage(user.profilePic!)
                : null,
            child: user.profilePic == null ? const Icon(Icons.person) : null,
          ),
          title: Text(
            user.username,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            user.bio ?? 'Darkgram User',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserProfileScreen(userId: user.id),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExplorerGrid() {
    return Consumer<PostProvider>(
      builder: (context, postProvider, _) {
        final posts = postProvider.posts;
        if (posts.isEmpty) {
          return const Center(child: Text('Exploring new trends...'));
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: MasonryGridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              // Every 5th item is larger to match Instagram style
              final isLarge = index % 5 == 0;

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PostDetailScreen(post: post),
                    ),
                  );
                },
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Stack(
                    fit: StackFit.loose,
                    children: [
                      post.videoUrl != null
                          ? Image.network(
                              post.videoUrl!,
                              fit: BoxFit.cover,
                              height: isLarge ? 250 : 125,
                              width: double.infinity,
                            )
                          : Container(color: Colors.grey[900], height: 125),
                      if (post.mediaType == 'video')
                        const Positioned(
                          top: 5,
                          right: 5,
                          child: Icon(
                            Icons.play_circle_fill,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
