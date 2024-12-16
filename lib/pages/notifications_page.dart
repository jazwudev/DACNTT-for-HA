import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _selectedIndex = 0; // Theo dõi tab hiện tại
  String selectedButton = 'Hot'; // Giá trị mặc định của nút được chọn
  Map<int, int> likes = {}; // Lưu trạng thái like cho từng notification

  final List<Map<String, dynamic>> notifications = [
    {
      "title": "Gặp gỡ Ami và Sarah",
      "subtitle": "Trò chuyện, làm quen, giới thiệu",
      "icon": Iconsax.bank,
    },
    {
      "title": "Cùng đi dạo",
      "subtitle": "Cho đi với",
      "icon": Iconsax.tree,
    },
    {
      "title": "Áo đẹp",
      "subtitle": "Mua",
      "icon": Iconsax.shop,
    },
  ];

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildCard(Map<String, dynamic> item, int index) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0),
      child: Card(
        color: const Color(0XFFfdfdfd),
        elevation: 4.0,
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item["icon"],
              size: 25,
              color: Colors.orange,
            ),
          ),
          title: Text(
            item["title"],
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            item["subtitle"],
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  EvaIcons.heart,
                  size: 20,
                  color: likes[index] == 1 ? Colors.red : Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    likes[index] = (likes[index] ?? 0) == 1 ? 0 : 1;
                  });
                },
              ),
              const SizedBox(width: 5),
              Text(
                '${likes[index] ?? 0}',
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButtonRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildButton('Hot', Icons.local_fire_department),
        _buildButton('Mới', Iconsax.clock5),
        _buildButton('Đứng đầu hôm nay', Iconsax.chart_15),
      ],
    );
  }

  Widget _buildButton(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(4.0), // Padding 4 xung quanh button
      child: ElevatedButton.icon(
        onPressed: () {
          setState(() {
            selectedButton = label;
          });
        },
        icon: Icon(
          icon,
          color: selectedButton == label
              ? const Color(0xFF010101)
              : const Color(0xFF898989),
        ),
        label: Text(
          label,
          style: TextStyle(
            color: selectedButton == label
                ? const Color(0xFF010101)
                : const Color(0xFF898989),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: selectedButton == label
              ? const Color(0xFFFDFDFD)
              : const Color(0xFFE8E8E8),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3), // Đổi màu nền của Scaffold
      body: Column(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.13,
            decoration: const BoxDecoration(
              color: Color(0xfff3f3f3), // Đổi màu nền của container
              border: Border(
                bottom: BorderSide(
                  color: Color(0xffe0e0e0),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _onTabTapped(0),
                  style: TextButton.styleFrom(
                    foregroundColor: _selectedIndex == 0
                        ? const Color(0XFF070707)
                        : Colors.grey,
                  ),
                  child: const Text(
                    'Cộng đồng',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () => _onTabTapped(1),
                  style: TextButton.styleFrom(
                    foregroundColor: _selectedIndex == 1
                        ? const Color(0XFF070707)
                        : Colors.grey,
                  ),
                  child: const Text(
                    'Chủ đề',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: _buildButtonRow(),
                        ),
                      ),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16.0),
                        itemCount:
                            selectedButton == 'Hot' ? notifications.length : 0,
                        itemBuilder: (context, index) {
                          return _buildCard(notifications[index], index);
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  color: const Color(0XFFfdfdfd),
                  child: const Center(child: Text("Content of Tab 2")),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
