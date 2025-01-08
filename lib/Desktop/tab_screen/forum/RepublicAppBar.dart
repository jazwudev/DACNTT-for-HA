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
          // Logo "Zap"
          Image.asset(
            'assets/images/logo.png',
            width: 40,
            height: 40,
          ),

          const SizedBox(width: 20),
          // Home Tab
          TextButton(
            onPressed: () {},
            child: const Text(
              "Trang chủ",
              style: TextStyle(
                  color: Color(0xff8492a3),
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),

          // Forum Tab
          TextButton(
            onPressed: () {},
            child: const Text(
              "Diễn đàn",
              style: TextStyle(
                  color: Color(0xff8492a3),
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
          ),

          const SizedBox(width: 20),
          // Search Bar
          Expanded(
            child: SizedBox(
              height: 32,
              child: TextField(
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
              EvaIcons.bellOutline,
              color: Color(0xff8492a3),
              size: 18,
            ),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          // Sử dụng FutureBuilder để xử lý dữ liệu bất đồng bộ
          FutureBuilder<Map<String, dynamic>>(
            future: userInfo,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                // Hiển thị loading nếu dữ liệu đang được tải
                return const CircularProgressIndicator();
              } else if (snapshot.hasError) {
                // Hiển thị thông báo lỗi nếu có lỗi
                return const Icon(Icons.error);
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                // Hiển thị nếu không có dữ liệu
                return const Icon(Icons.person);
              } else {
                // Hiển thị thông tin người dùng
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
                    // ignore: deprecated_member_use
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    radius: 15,
                    backgroundImage: userData["photoUrl"] != null
                        ? NetworkImage(userData["photoUrl"])
                        : const AssetImage('assets/images/profile.png') as ImageProvider,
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