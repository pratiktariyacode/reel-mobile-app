import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiService {
  static const String _baseUrl = AppConstants.baseUrl;

  // --- Auth ---
  static Future<http.Response> login(String email, String password) async {
    return await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
  }

  static Future<http.StreamedResponse> signup(
    String email,
    String password,
    String username, {
    String? bio,
    List<int>? imageBytes,
    String? filename,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/auth/register'));
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['username'] = username;
    if (bio != null) request.fields['bio'] = bio;
    if (imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes('profile_pic', imageBytes, filename: filename ?? 'profile.jpg'));
    }
    return await request.send();
  }

  // --- Posts ---
  static Future<http.Response> getPosts(String token) async {
    return await http.get(Uri.parse('$_baseUrl/posts'), headers: AppConstants.headers(token));
  }

  static Future<http.StreamedResponse> createPost(String token, String caption, List<int> mediaBytes, String filename) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/posts'));
    request.headers.addAll(AppConstants.headers(token));
    request.fields['caption'] = caption;
    request.files.add(http.MultipartFile.fromBytes('media', mediaBytes, filename: filename));
    return await request.send();
  }

  static Future<http.Response> toggleLike(String token, int postId) async {
    return await http.post(Uri.parse('$_baseUrl/likes/toggle/$postId'), headers: AppConstants.headers(token));
  }

  static Future<http.Response> updatePost(String token, int postId, String caption) async {
    return await http.put(Uri.parse('$_baseUrl/posts/$postId'), headers: AppConstants.headers(token), body: jsonEncode({'caption': caption}));
  }

  static Future<http.Response> deletePost(String token, int postId) async {
    return await http.delete(Uri.parse('$_baseUrl/posts/$postId'), headers: AppConstants.headers(token));
  }

  // --- Comments ---
  static Future<http.Response> getComments(String token, int postId) async {
    return await http.get(Uri.parse('$_baseUrl/comments/$postId'), headers: AppConstants.headers(token));
  }

  static Future<http.Response> addComment(String token, int postId, String text) async {
    return await http.post(
      Uri.parse('$_baseUrl/comments/$postId'),
      headers: AppConstants.headers(token),
      body: jsonEncode({'comment': text}),
    );
  }

  // --- Users & Profile ---
  static Future<http.Response> getProfile(String token, {int? userId}) async {
    final url = userId != null ? '$_baseUrl/users/$userId' : '$_baseUrl/users/me';
    return await http.get(Uri.parse(url), headers: AppConstants.headers(token));
  }

  static Future<http.Response> updateProfile(String token, String username, String bio) async {
    return await http.put(
      Uri.parse('$_baseUrl/users/me'),
      headers: AppConstants.headers(token),
      body: jsonEncode({'username': username, 'bio': bio}),
    );
  }

  static Future<http.StreamedResponse> uploadProfilePic(String token, List<int> bytes, String filename) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/users/upload-pic'));
    request.headers.addAll(AppConstants.headers(token));
    request.files.add(http.MultipartFile.fromBytes('profile_pic', bytes, filename: filename));
    return await request.send();
  }

  static Future<http.Response> updateProfileWithPic(String token, String profilePicUrl) async {
    return await http.put(
      Uri.parse('$_baseUrl/users/me'),
      headers: AppConstants.headers(token),
      body: jsonEncode({'profile_pic': profilePicUrl}),
    );
  }

  static Future<http.Response> searchUsers(String token, String query) async {
    return await http.get(Uri.parse('$_baseUrl/users/search?query=$query'), headers: AppConstants.headers(token));
  }

  static Future<http.Response> toggleFollow(String token, int userId, bool isFollowing) async {
    final url = Uri.parse('$_baseUrl/follow/$userId');
    if (isFollowing) {
      return await http.post(url, headers: AppConstants.headers(token));
    } else {
      return await http.delete(url, headers: AppConstants.headers(token));
    }
  }

  // --- Stories ---
  static Future<http.Response> getStories(String token) async {
    return await http.get(Uri.parse('$_baseUrl/stories'), headers: AppConstants.headers(token));
  }

  static Future<http.StreamedResponse> createStory(String token, List<int> mediaBytes, String filename) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/stories'));
    request.headers.addAll(AppConstants.headers(token));
    request.files.add(http.MultipartFile.fromBytes('media', mediaBytes, filename: filename));
    return await request.send();
  }
}
