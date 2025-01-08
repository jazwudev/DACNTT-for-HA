import 'package:flutter/material.dart';
import 'package:my_project/Api/ForumService.dart';
import 'package:my_project/Api/UserService.dart';

class NewsForum extends StatefulWidget {
  const NewsForum({super.key});

  @override
  State<NewsForum> createState() => _NewsForumState();
}

class _NewsForumState extends State<NewsForum> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: ForumService.getPosts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No posts available'));
        } else {
          final posts = snapshot.data!;
          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              final userId = post['userId'];

              return FutureBuilder<Map<String, dynamic>>(
                future: UserService().getUserProfile(userId),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (userSnapshot.hasError) {
                    return Center(child: Text('Error: ${userSnapshot.error}'));
                  } else if (!userSnapshot.hasData) {
                    return const Center(child: Text('User not found'));
                  } else {
                    final userProfile = userSnapshot.data!;
                    final username = userProfile['username'] ?? 'username';
                    final avatarUrl = userProfile['photoUrl'];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.blue.withOpacity(0.1),
                                      radius: 15,
                                      child: avatarUrl != null
                                          ? Image.network(
                                              avatarUrl,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.asset(
                                              'assets/images/profile.png',
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                    const SizedBox(
                                      width: 8,
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          username,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          "What's new",
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if (post['content'] != null && post['content'].isNotEmpty)
                                                Text(
                                                  post['content'],
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              const SizedBox(height: 4),

                                              if (post['hashtags'] != null && post['hashtags'].isNotEmpty)
                                                Wrap(
                                                  spacing: 4.0,
                                                  children: post['hashtags']
                                                      .map<Widget>((hashtag) => Chip(
                                                            label: Text(
                                                              '#$hashtag',
                                                              style: const TextStyle(
                                                                fontSize: 12,
                                                                color: Colors.blue,
                                                              ),
                                                            ),
                                                            backgroundColor: Colors.blue.withOpacity(0.1),
                                                          ))
                                                      .toList(),
                                                ),

                                              const SizedBox(height: 8),

                                              Container(
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(5),
                                                  color: Colors.yellow,
                                                ),
                                                child: post['fileUrl'] != null
                                                    ? Image.network(
                                                        post['fileUrl']['url'],
                                                        width: 550,
                                                        height: 200,
                                                        fit: BoxFit.cover,
                                                      )
                                                    : Image.asset(
                                                        'assets/images/gamebuttonimages/finishgame.png',
                                                        width: 550,
                                                        height: 200,
                                                        fit: BoxFit.cover,
                                                      ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Divider(
                            color: Color(0xfff5f6fc),
                            thickness: 1,
                            height: 1,
                          ),
                        ],
                      ),
                    );
                  }
                },
              );
            },
          );
        }
      },
    );
  }
}