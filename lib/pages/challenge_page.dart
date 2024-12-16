import 'package:flutter/material.dart';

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
          preferredSize: Size.fromHeight(50.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Nút cho tab 'Giải đấu'
              TextButton(
                onPressed: () => _onTabTapped(0),
                style: TextButton.styleFrom(
                  foregroundColor:
                      _selectedIndex == 0 ? Color(0XFF070707) : Colors.grey,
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
                      _selectedIndex == 1 ? Color(0XFF070707) : Colors.grey,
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
                const Center(child: Text("Content of Tab 1")),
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
                const Center(child: Text("Content of Tab 2")),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
