import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  _CommunityPageState createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  String selectedButton = 'Hot';
  Map<int, int> likes = {};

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

  final List<Map<String, dynamic>> recentNotifications = [
    {
      "title": "Tham gia học nhóm",
      "subtitle": "Học với bạn bè",
      "icon": Iconsax.book,
    },
    {
      "title": "Chuyến đi thiện nguyện",
      "subtitle": "Tham gia từ thiện",
      "icon": Iconsax.heart,
    },
    {
      "title": "Cuộc thi ảnh",
      "subtitle": "Thử tài nhiếp ảnh",
      "icon": Iconsax.camera,
    },
  ];

  List<Map<String, dynamic>> getCurrentNotifications() {
    if (selectedButton == 'Hot') {
      return notifications;
    } else if (selectedButton == 'Mới') {
      return recentNotifications;
    } else {
      return [];
    }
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
      padding: const EdgeInsets.all(4.0),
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
    return SingleChildScrollView(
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
            itemCount: getCurrentNotifications().length,
            itemBuilder: (context, index) {
              return _buildCard(getCurrentNotifications()[index], index);
            },
          ),
        ],
      ),
    );
  }
}
