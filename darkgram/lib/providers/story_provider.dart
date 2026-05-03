import 'dart:convert';
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/story.dart';

class StoryProvider with ChangeNotifier {
  List<Story> _stories = [];
  bool _isLoading = false;

  List<Story> get stories => _stories;
  bool get isLoading => _isLoading;

  Future<void> fetchStories(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getStories(token);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _stories = data.map((item) => Story.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching stories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createStory(String token, List<int> mediaBytes, String filename) async {
    try {
      final response = await ApiService.createStory(token, mediaBytes, filename);
      if (response.statusCode == 201) {
        fetchStories(token);
      }
    } catch (e) {
      debugPrint('Error creating story: $e');
    }
  }
}
