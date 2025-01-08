import 'package:flutter/material.dart';
import 'package:my_project/Api/ForumService.dart';

class AdvForum extends StatefulWidget {
  const AdvForum({super.key});

  @override
  State<AdvForum> createState() => _AdvForumState();
}

class _AdvForumState extends State<AdvForum> {
  List<String> hotHashtags = [];

  @override
  void initState() {
    super.initState();
    fetchAndProcessHashtags();
  }

  Future<void> fetchAndProcessHashtags() async {
    try {
      final posts = await ForumService.getPosts();

      final hashtagCountMap = <String, int>{};

      for (final post in posts) {
        if (post['hashtags'] != null && post['hashtags'] is List) {
          final hashtags = post['hashtags'] as List<dynamic>;

          for (final hashtag in hashtags) {
            final hashtagString = hashtag.toString().toLowerCase();
            hashtagCountMap[hashtagString] = (hashtagCountMap[hashtagString] ?? 0) + 1;
          }
        }
      }

      final sortedHashtags = hashtagCountMap.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      final top10Hashtags = sortedHashtags.take(10).map((entry) => '#${entry.key}').toList();

      setState(() {
        hotHashtags = top10Hashtags;
      });
    } catch (error) {
      print('Error fetching or processing hashtags: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(0.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Hot Hashtags",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Hiển thị danh sách hashtag hot
                      Wrap(
                        spacing: 8.0, // Khoảng cách giữa các hashtag
                        runSpacing: 8.0, // Khoảng cách giữa các dòng
                        children: hotHashtags
                            .map((hashtag) => Chip(
                                  label: Text(
                                    hashtag,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                  backgroundColor: Colors.blue,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              // Ô thứ hai
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text(
                    "Part 2",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              // Ô thứ ba
              Container(
                height: 600,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text(
                    "Part 3",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}