import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Profile/web_profile_tab.dart';

class RepublicAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Future<Map<String, dynamic>> userInfo;
  const RepublicAppBar({super.key, required this.userInfo});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                cursorColor: const Color(0xFF1c49ff),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  hintText: "Search...",
                  hintStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xff8492a3),
                  ),
                  prefixIcon: const Icon(
                    EvaIcons.searchOutline,
                    size: 20,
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

          const Spacer(),

          PopupMenuButton<int>(
            onSelected: (value) {},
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
              EvaIcons.bellOutline,
              color: Color(0xff8492a3),
              size: 18,
            ),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          // FutureBuilder Avatar
          FutureBuilder<Map<String, dynamic>>(
            future: userInfo,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return const Icon(Icons.error);
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Icon(Icons.person);
              } else {
                final userData = snapshot.data!;
                return IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const WebProfileTab()),
                    );
                  },
                  icon: CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    radius: 15,
                    backgroundImage: userData["photoUrl"] != null
                        ? NetworkImage(userData["photoUrl"])
                        : const AssetImage('assets/images/profile.png')
                            as ImageProvider,
                    child: userData["photoUrl"] == null
                        ? Image.asset(
                            'assets/images/profile.png',
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
