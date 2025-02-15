import 'package:flutter/material.dart';
import 'package:zap/Desktop/tab_screen/forum/ForumBody.dart';

class Forum extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const Forum({
    super.key, 
    this.userData, 
  });

  @override
  State<Forum> createState() => _ForumState();
}

class _ForumState extends State<Forum> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xfff2f4fa),
        body: Stack(
          children: [
            ForumBody(
              userData: widget.userData,
            ),
          ],
        ),
      ),
    );
  }
}
