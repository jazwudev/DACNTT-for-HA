import 'package:flutter/material.dart';

class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key});

  @override
  _ChallengePageState createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  int _selectedIndex = 0; // Để theo dõi tab hiện tại

  // Hàm để thay đổi tab khi nhấn nút
  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight:
            MediaQuery.of(context).size.height * 0.005, // Chiều cao của AppBar
        backgroundColor: const Color(0XFF191c23),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Nút cho tab 'Giải đấu'
              TextButton(
                onPressed: () => _onTabTapped(0),
                style: TextButton.styleFrom(
                  foregroundColor: _selectedIndex == 0
                      ? Colors.white // Màu chữ khi tab được chọn
                      : Colors.grey, // Màu chữ khi tab không được chọn
                ),
                child: const Text(
                  'Giải đấu',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 20), // Khoảng cách giữa các nút
              // Nút cho tab 'Thử thách'
              TextButton(
                onPressed: () => _onTabTapped(1),
                style: TextButton.styleFrom(
                  foregroundColor: _selectedIndex == 1
                      ? Colors.white // Màu chữ khi tab được chọn
                      : Colors.grey, // Màu chữ khi tab không được chọn
                ),
                child: const Text(
                  'Thử thách',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex, // Chuyển đổi giữa các tab dựa trên index
        children: [
          // Nội dung của 'Thử thách' (di chuyển từ tab 'Giải đấu' sang đây)
          const Center(child: Text("Content of Tab 1")),
          // Nội dung của 'Giải đấu' (di chuyển từ tab 'Thử thách' sang đây)
          Column(
            children: [
              Row(
                children: [
                  // Horizontal Scroll View cho các nút
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Đang diễn ra',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Sắp tới',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Đã kết thúc',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Center(child: Text("Content of Tab 2")),
            ],
          ),
        ],
      ),
    );
  }
}
