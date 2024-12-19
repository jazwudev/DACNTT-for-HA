import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key});

  @override
  _ChallengePageState createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  int _selectedIndex = 0;
  String selectedButton = 'Đang diễn ra';

  // Hàm để thay đổi tab khi nhấn nút
  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Hàm để xây dựng các nút (button) ở hàng
  Widget _buildButtonRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildButton('Đang diễn ra', Icons.local_fire_department),
        _buildButton('Sắp tới', Icons.access_time),
        _buildButton('Đã kết thúc', Icons.check_circle),
      ],
    );
  }

  // Hàm xây dựng từng nút
  Widget _buildButton(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, left: 8, right: 8),
      child: ElevatedButton.icon(
        onPressed: () {
          setState(() {
            selectedButton = label;
          });
        },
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

  Widget _buildChallengeCard(final IconData icon, String timeRemaining,
      String challengeTitle, String challengeDescription, String member) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        alignment: Alignment.center,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          width: MediaQuery.of(context).size.width * 0.9,
          child: Card(
            color: const Color(0xFFE8E8E8), // Màu nền cho Card
            child: Container(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon, // Dùng icon từ tham số
                      size: 80,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Text(
                      timeRemaining, // Hiển thị thời gian còn lại
                      style: const TextStyle(
                          color: Color(0XFF070707),
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(
                      challengeTitle, // Hiển thị tiêu đề thử thách
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0XFF070707),
                          fontSize: 28,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(
                      challengeDescription, // Hiển thị mô tả thử thách
                      style: const TextStyle(
                        color: Color(0XFF070707),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(
                      member, // Hiển thị số người tham gia
                      style: const TextStyle(
                        color: Color(0XFF070707),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1c49ff),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {},
                      child: const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'Tham gia thử thách',
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        toolbarHeight: MediaQuery.of(context).size.height * 0.005,
        backgroundColor: const Color(0XFFfdfdfd),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Nút cho tab 'Giải đấu'
              TextButton(
                onPressed: () => _onTabTapped(0),
                style: TextButton.styleFrom(
                  foregroundColor:
                      _selectedIndex == 0 ? const Color(0XFF070707) : Colors.grey,
                ),
                child: const Text(
                  'Giải đấu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => _onTabTapped(1),
                style: TextButton.styleFrom(
                  foregroundColor:
                      _selectedIndex == 1 ? const Color(0XFF070707) : Colors.grey,
                ),
                child: const Text(
                  'Thử thách',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Nội dung của 'Giải đấu'
          Container(
            color: const Color(0XFFfdfdfd),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Container(
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        "Mở khoá Giải đấu để tham gia",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const Text(
                        "Cạnh tranh với những người học khác bằng cách kiếm điểm luyện nói",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1c49ff),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        onPressed: () {},
                        child: const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'Mở khoá giải đấu',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  )),
                ),
              ],
            ),
          ),
          // Nội dung của 'Thử thách'
          Container(
            color: const Color(0XFFfdfdfd),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _buildButtonRow(),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0),
                  child: Container(
                    alignment: Alignment.center,
                    child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        width: MediaQuery.of(context).size.width * 0.9,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: selectedButton == 'Đang diễn ra'
                                ? [
                                    _buildChallengeCard(
                                        Icons.local_fire_department,
                                        '1 day remaining',
                                        'Challenge 1',
                                        'This is the description of the challenge',
                                        '100 members'),
                                    _buildChallengeCard(
                                        Icons.access_time,
                                        '3 days remaining',
                                        'Challenge 2',
                                        'This is another challenge description',
                                        '50 members'),
                                    _buildChallengeCard(
                                        Icons.access_time,
                                        '3 days remaining',
                                        'Challenge 3',
                                        'This is another challenge description',
                                        '50 members'),
                                  ]
                                : [],
                          ),
                        )),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
