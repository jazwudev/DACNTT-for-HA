import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ForumService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3007/api/forums';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3007/api/forums';
      baseUrl = 'http://192.168.1.6:3007/api/forums';
    } else if (Platform.isIOS) {
      // baseUrl = 'http://localhost:3007/api/forums';
      // baseUrl = 'http://192.168.1.6:3007/api/forums';
      baseUrl = 'http://192.168.1.4:3007/api/forums';
    } else {
      baseUrl = 'http://192.168.1.6:3007/api/forums';
    }
  }

  static Future<void> likePost(String postId, String userId) async {
    final url = Uri.parse('$baseUrl/like');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'postId': postId, 'userId': userId}),
    );

    if (response.statusCode == 200) {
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
      print('Post unliked successfully');
    } else {
      throw Exception('Failed to unlike post: ${response.body}');
    }
  }

  // Add a comment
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
      print('Comment added successfully');
    } else {
      throw Exception('Failed to add comment: ${response.body}');
    }
  }

  // Get comments with pagination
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

  static Future<Map<String, dynamic>> uploadPost({
    required String content,
    String? hashtags,
    dynamic post,
  }) async {
    try {
      final String? userId =
          await const FlutterSecureStorage().read(key: 'userId');
      if (userId == null) {
        throw Exception('User ID not found');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/'),
      );

      request.fields['userId'] = userId;
      request.fields['content'] = content;
      if (hashtags != null) {
        request.fields['hashtags'] = hashtags;
      }

      if (post != null) {
        if (kIsWeb) {
          if (post is! Uint8List) {
            throw ArgumentError('Web image must be Uint8List');
          }
          request.files.add(
            http.MultipartFile.fromBytes(
              'post',
              post,
              filename: 'image.png',
              contentType: MediaType('image', 'png'),
            ),
          );
        } else {
          if (post is! File) {
            throw ArgumentError('Mobile image must be File');
          }

          final fileBytes = await post.readAsBytes();
          final fileName = post.path.split('/').last;

          request.files.add(
            http.MultipartFile.fromBytes(
              'post',
              fileBytes,
              filename: fileName,
              contentType: MediaType('image', 'png'),
            ),
          );
        }
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        return jsonDecode(responseData);
      } else {
        throw Exception('Failed to upload post: $responseData');
      }
    } catch (e) {
      throw Exception('Error uploading post: $e');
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

  static Future<Map<String, dynamic>> getPostById(String postId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$postId'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch post: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching post: $e');
    }
  }

  // 4. Cập nhật bài đăng
  static Future<Map<String, dynamic>> updatePost({
    required String postId,
    required String content,
    String? file, // File dưới dạng base64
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

  // 5. Xóa bài đăng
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
