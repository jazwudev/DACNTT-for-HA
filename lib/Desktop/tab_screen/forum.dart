import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/tab_screen/forum/adv_forum.dart';
import 'package:my_project/Desktop/tab_screen/forum/news_forum.dart';

class Forum extends StatefulWidget {
  const Forum({super.key});

  @override
  State<Forum> createState() => _RepublicState();
}

class _RepublicState extends State<Forum> {
  @override
  Widget build(BuildContext context) {
    // Lấy chiều cao màn hình của thiết bị
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            // Search Bar
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 300.0, right: 300),
                child: SizedBox(
                  height: 45,
                  child: TextField(
                    cursorColor: const Color(0xFF1c49ff),
                    decoration: InputDecoration(
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 6), // Reduced padding
                      hintText: "Search...",
                      hintStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12, // Reduced font size
                        color: Color(0xff8492a3),
                      ),
                      prefixIcon: const Icon(
                        EvaIcons.searchOutline,
                        size: 18, // Reduced icon size
                        color: Color(0xff8492a3),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color(0xfff2f4fa),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 20),

            PopupMenuButton<int>(
              onSelected: (value) {
                // Xử lý khi chọn menu
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 1,
                  child: Text(
                    "New Notification 1",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const PopupMenuItem(
                  value: 2,
                  child: Text(
                    "New Notification 2",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const PopupMenuItem(
                  value: 3,
                  child: Text(
                    "New Notification 3",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
              icon: const Icon(
                FontAwesomeIcons.solidBell,
                color: Color(0xff8492a3),
                size: 20,
              ),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Bo tròn menu
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: screenHeight,
              padding: const EdgeInsets.all(10),
              color: Colors.grey[200],
              child: const Padding(
                padding:
                    EdgeInsets.only(top: 16.0, left: 128, right: 128),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: NewsForum(),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      flex: 1,
                      child: AdvForum(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showFloatingActionDialog(context);
        },
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(
              color: Color(0xFF1c49ff), // Màu viền
              width: 2.0,
            ) // Hình chữ nhật bo góc
            ),
        backgroundColor: Colors.white,
        child: const Icon(
          Icons.add,
          color: Color(0xFF1c49ff),
        ),
      ),
    );
  }

  void _showFloatingActionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: Colors.white,
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.4,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0xFFe5e5e5),
                          width: 1.0,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                              onPressed: () {},
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              )),
                          const Text(
                            'New Post',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const Icon(
                            Iconsax.more_circle,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              radius: 50,
                              child: Image.asset(
                                'assets/images/profile.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                            const VerticalDivider(
                              color: Colors.black,
                              thickness: 2,
                              width: 20,
                            ),
                          ],
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'username',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  EvaIcons.imageOutline,
                                  size: 16,
                                  color: Colors.black54,
                                ),
                                SizedBox(
                                  width: 4,
                                ),
                                Icon(
                                  EvaIcons.hashOutline,
                                  size: 16,
                                  color: Colors.black54,
                                )
                              ],
                            ),
                            SizedBox(
                              width: 200,
                              child: TextField(
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black,
                                ),
                                decoration: InputDecoration(
                                  labelText: "What's new",
                                  labelStyle: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Profiles that you follow can reply and quote',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 11,
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  5), // No rounded corners
                            ),
                          ),
                          child: const Text(
                            'Post',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
