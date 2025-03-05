import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:zap/Api/config/BaseUrlConfig.dart';
import 'package:zap/Function/UserHelper.dart';

class ForumService {
  static late String baseUrl;
  static Map<String, dynamic>? _userData;
  static final UserDataService _userDataService = UserDataService();
  static Completer<void>? _loadingCompleter;

  static Future<void> initialize() async {
    baseUrl = BaseUrlConfig.getBaseUrl('forum');

    await loadUserData();
  }

  static Future<void> loadUserData() async {
    if (_userData != null) return;

    if (_loadingCompleter == null || _loadingCompleter!.isCompleted) {
      _loadingCompleter = Completer<void>();
      try {
        _userData = await _userDataService.loadUserData();
        _loadingCompleter!.complete();
      } catch (e) {
        _loadingCompleter!.completeError(e);
        debugPrint("Error loading user data: $e");
      }
    }

    return _loadingCompleter!.future;
  }

  static Future<void> likePost(String postId, String userId) async {
    final url = Uri.parse('$baseUrl/like');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'postId': postId, 'userId': userId}),
    );

    if (response.statusCode == 200) {
      if (kDebugMode) {
        print('Post liked successfully');
      }
    } else {
      throw Exception('Failed to like post: ${response.body}');
    }
  }

  static Future<void> unlikePost(String postId, String userId) async {
    final url = Uri.parse('$baseUrl/unlike');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'postId': postId, 'userId': userId}),
    );

    if (response.statusCode == 200) {
      if (kDebugMode) {
        print('Post unliked successfully');
      }
    } else {
      throw Exception('Failed to unlike post: ${response.body}');
    }
  }

  static Future<void> addComment(
      String postId, String userId, String content) async {
    final url = Uri.parse('$baseUrl/comment');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body:
          jsonEncode({'postId': postId, 'userId': userId, 'content': content}),
    );

    if (response.statusCode == 201) {
      if (kDebugMode) {
        print('Comment added successfully');
      }
    } else {
      throw Exception('Failed to add comment: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> getComments(String postId,
      {int page = 1, int limit = 10}) async {
    final url = Uri.parse('$baseUrl/$postId/comments?page=$page&limit=$limit');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch comments: ${response.body}');
    }
  }

  Future<String> uploadImage(dynamic image) async {
    try {
      if (_userData!['uid'] == null) {
        throw Exception('User ID not found');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload-image'),
      );

      request.fields['userId'] = _userData!['uid'];

      if (kIsWeb) {
        if (image is! Uint8List) {
          throw ArgumentError('Web image must be Uint8List');
        }
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            image,
            filename: 'image_${DateTime.now().millisecondsSinceEpoch}.png',
            contentType: MediaType('image', 'png'),
          ),
        );
      } else {
        if (image is! File) {
          throw ArgumentError('Mobile image must be File');
        }

        final fileBytes = await image.readAsBytes();
        final fileName = image.path.split('/').last;

        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            fileBytes,
            filename: fileName,
            contentType: MediaType('image', 'png'),
          ),
        );
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        return responseData;
      } else {
        throw Exception('Failed to upload image: $responseData');
      }
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  Future<Map<String, dynamic>> uploadPost({
    required String content,
    String? hashtags,
    List<String>? images,
  }) async {
    try {
      if (_userData!['uid'] == null) {
        throw Exception('User ID not found');
      }

      final Map<String, dynamic> body = {
        'userId': _userData!['uid'],
        'content': content,
        if (hashtags != null) 'hashtags': hashtags,
        if (images != null) 'imageUrls': images,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/create-post'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create post: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating post: $e');
    }
  }

  Future<Map<String, dynamic>> uploadPostWithImages({
    required String content,
    String? hashtags,
    List<dynamic>? images,
  }) async {
    try {
      if (_userData!['uid'] == null) {
        throw Exception('User ID not found');
      }

      List<String> imageUrls = [];

      if (images != null && images.isNotEmpty) {
        for (var image in images) {
          final imageUrl = await uploadImage(image);
          imageUrls.add(imageUrl);
        }
      }

      return await uploadPost(
        content: content,
        hashtags: hashtags,
        images: imageUrls,
      );
    } catch (e) {
      throw Exception('Error uploading post with images: $e');
    }
  }


  static Future<List<dynamic>> getPosts({int page = 1, int limit = 10}) async {
    final url = Uri.parse('$baseUrl?page=$page&limit=$limit');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final posts = data['posts'] as List<dynamic>;
      return posts.map((post) {
        post['likes'] = post['likes'] is int ? post['likes'] : 0;
        post['likedBy'] = post['likedBy'] is Map ? post['likedBy'] : {};
        post['comments'] = post['comments'] is List ? post['comments'] : [];
        return post;
      }).toList();
    } else {
      throw Exception('Failed to fetch posts: ${response.body}');
    }
  }

  static Future<List<dynamic>> getPostsByUserId(String userId) async {
    final url = Uri.parse('$baseUrl/user/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data as List<dynamic>;
    } else {
      throw Exception('Failed to fetch posts by user ID: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> updatePost({
    required String postId,
    required String content,
    String? file,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$postId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'content': content,
          'file': file,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update post: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error updating post: $e');
    }
  }

  static Future<void> deletePost(String postId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$postId'));

      if (response.statusCode != 200) {
        throw Exception('Failed to delete post: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error deleting post: $e');
    }
  }
}
