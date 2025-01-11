import 'package:flutter/material.dart';
import 'package:my_project/pages/Exercises/Speaking/SpeakingExercisesPage.dart';
import 'package:my_project/pages/Vocabularies/topics_page.dart';
import 'package:my_project/pages/forum_appbar_mobile.dart'; // Import ForumAppbarMobile

class ForumPageMobile extends StatefulWidget {
  const ForumPageMobile({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ForumPageMobileState createState() => _ForumPageMobileState();
}

class _ForumPageMobileState extends State<ForumPageMobile> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: ForumAppbarMobile(
        userInfo: _loadUserInfo(),
        onDataReceived: (groupId, groupName) {},
      ),
      body: Column(
        children: [],
      ),
    );
  }

  Future<Map<String, dynamic>> _loadUserInfo() async {
    return {
      "displayName": "Người dùng",
      "email": "email@example.com",
      "photoUrl": null,
    };
  }
}
