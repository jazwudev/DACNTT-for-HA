import 'package:my_project/Api/ForumService.dart';

class PostActions {
 static Future<void> handleLike(String postId, String userId, Function setState, List<dynamic> posts) async {
    try {
      await ForumService.likePost(postId, userId);

      setState(() {
        final postIndex = posts.indexWhere((post) => post['id'] == postId);
        if (postIndex != -1) {
          if (posts[postIndex]['likes'] == null || posts[postIndex]['likes'] is! int) {
            posts[postIndex]['likes'] = 0;
          }
          if (posts[postIndex]['likedBy'] == null) {
            posts[postIndex]['likedBy'] = {};
          }
          posts[postIndex]['likes'] = (posts[postIndex]['likes'] as int) + 1;
          posts[postIndex]['likedBy'][userId] = true;
        }
      });
    } catch (e) {
      throw Exception('Failed to like post: $e');
    }
  }

static Future<void> handleUnlike(String postId, String userId, Function setState, List<dynamic> posts) async {
    try {
      await ForumService.unlikePost(postId, userId);

      setState(() {
        final postIndex = posts.indexWhere((post) => post['id'] == postId);
        if (postIndex != -1) {
          if (posts[postIndex]['likes'] == null || posts[postIndex]['likes'] is! int) {
            posts[postIndex]['likes'] = 0;
          }
          if (posts[postIndex]['likedBy'] == null) {
            posts[postIndex]['likedBy'] = {};
          }
          posts[postIndex]['likes'] = (posts[postIndex]['likes'] as int) - 1;
          posts[postIndex]['likedBy'].remove(userId);
        }
      });
    } catch (e) {
      throw Exception('Failed to unlike post: $e');
    }
  }

static Future<void> handleAddComment(
    String postId,
    String userId,
    String content,
    Function setState,
    List<dynamic> posts,
  ) async {
    try {
      if (postId.isEmpty) {
        throw Exception('Post ID is empty');
      }
      if (userId.isEmpty) {
        throw Exception('User ID is empty');
      }
      if (content.isEmpty) {
        throw Exception('Content is empty');
      }
      if (posts == null) {
        throw Exception('Posts list is null');
      }

      await ForumService.addComment(postId, userId, content);

      setState(() {
        final postIndex = posts.indexWhere((post) => post['id'] == postId);
        if (postIndex != -1) {
          if (posts[postIndex]['comments'] == null) {
            posts[postIndex]['comments'] = [];
          }
          final newComment = {
            'userId': userId,
            'content': content,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
            'likes': 0,
            'likedBy': {}
          };
          posts[postIndex]['comments'].add(newComment);
        } else {
          throw Exception('Post not found in the list');
        }
      });
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }
}