import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../providers/auth_provider.dart';
import '../providers/post_provider.dart';
import '../utils/theme.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  File? _media;
  bool _isUploading = false;
  bool _isVideo = false;
  final _captionController = TextEditingController();
  final picker = ImagePicker();

  Future _pickMedia(bool isVideo) async {
    final pickedFile = isVideo 
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _media = File(pickedFile.path);
        _isVideo = isVideo;
      });
    }
  }

  void _uploadPost() async {
    if (_media == null) return;

    setState(() => _isUploading = true);

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final postProvider = Provider.of<PostProvider>(context, listen: false);

    try {
      final mediaBytes = await _media!.readAsBytes();
      final response = await ApiService.createPost(
        auth.token!,
        _captionController.text,
        mediaBytes,
        _media!.path.split('/').last,
      );

      if (response.statusCode == 201) {
        if (!mounted) return;
        await postProvider.fetchPosts(auth.token!);
        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post shared successfully!')),
        );
      } else {
        throw Exception('Failed to upload post');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing post: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Post'),
        actions: [
          _isUploading
              ? const Center(child: Padding(padding: EdgeInsets.only(right: 15), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))))
              : TextButton(
                  onPressed: _uploadPost,
                  child: const Text('Share', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  builder: (context) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.image),
                          title: const Text('Photo'),
                          onTap: () {
                            Navigator.pop(context);
                            _pickMedia(false);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.videocam),
                          title: const Text('Video'),
                          onTap: () {
                            Navigator.pop(context);
                            _pickMedia(true);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: Container(
                height: 300,
                width: double.infinity,
                color: AppTheme.cardBackground,
                child: _media != null
                    ? (_isVideo 
                        ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.video_library, size: 50, color: Colors.white), Text('Video Selected')]))
                        : Image.file(_media!, fit: BoxFit.cover))
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_to_photos, size: 50, color: AppTheme.secondaryText),
                          SizedBox(height: 10),
                          Text('Select Photo or Video', style: TextStyle(color: AppTheme.secondaryText)),
                        ],
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _captionController,
                decoration: const InputDecoration(
                  hintText: 'Write a caption...',
                  border: InputBorder.none,
                ),
                maxLines: 3,
              ),
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}

