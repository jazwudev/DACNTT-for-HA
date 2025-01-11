import 'dart:convert';
import 'package:http/http.dart' as http;

class YoutubeService {
  static const String apiKey = "AIzaSyCq3AOZWDCCtt4EJIhrcFqpuBe63qVGuFQ";

  static Future<List<Map<String, dynamic>>> searchVideos(String query) async {
    try {
      final url = Uri.parse(
        "https://www.googleapis.com/youtube/v3/search?part=snippet&q=$query&type=video&key=$apiKey",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List<Map<String, dynamic>> videos = [];
        for (var item in data["items"]) {
          final video = {
            "title": item["snippet"]["title"],
            "description": item["snippet"]["description"],
            "videoId": item["id"]["videoId"],
            "thumbnail": item["snippet"]["thumbnails"]["default"]["url"],
          };
          videos.add(video);
        }

        return videos;
      } else {
        throw Exception("Failed to load videos: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  static void initialize() {}
}
