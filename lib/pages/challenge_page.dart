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
  final PageController _pageController = PageController();
  int _currentPage = 0;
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
          preferredSize: const Size.fromHeight(50.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Nút cho tab 'Giải đấu'
              TextButton(
                onPressed: () => _onTabTapped(0),
                style: TextButton.styleFrom(
                  foregroundColor: _selectedIndex == 0
                      ? const Color(0XFF070707)
                      : Colors.grey,
                ),
                child: const Text(
                  'Giải đấu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      Text(
                        "Mở khoá Giải đấu để tham gia",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Cạnh tranh với những người học khác bằng cách kiếm điểm luyện nói",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32.0, vertical: 16.0),
                  child: ElevatedButton(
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
                const SizedBox(height: 16),
                Expanded(
                  child: selectedButton == 'Đang diễn ra'
                      ? PageView(
                          controller: _pageController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                            });
                          },
                          children: [
                            _buildCard(
                              remain: "Bắt đầu sau 12 ngày",
                              title:
                                  'Thử thách "Nói như người bản ngữ" trong tháng',
                              subtitle: "Phát âm đúng 20 từ",
                              note: "",
                            ),
                            _buildCard(
                              remain: "Bắt đầu sau 12 ngày",
                              title: "Thử thách 20 bài học trong tháng",
                              subtitle: "Hoàn thành 20 bài học tháng này",
                              note: "",
                            ),
                            _buildCard(
                              remain: "Bắt đầu sau 12 ngày",
                              title: 'Thử thách duy trì trong tháng ',
                              subtitle: "Học tiếng anh liên tục trong 30 ngày",
                              note: "",
                            ),
                            _buildCard(
                              remain: "Bắt đầu sau 12 ngày",
                              title: 'Thử thách 1,000 trong tháng',
                              subtitle: "Nói tiếng anh càng nhiều càn tốt!",
                              note: "",
                            ),
                          ],
                        )
                      : Center(
                          child: Text(
                            'Không có nội dung cho trạng thái hiện tại',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                ),

                const SizedBox(height: 16),
                // Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    4,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? Color(0xFF1c49ff)
                            : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String remain,
    required String title,
    required String subtitle,
    required String note,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        color: const Color(0xFFE8E8E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Text(
                remain,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  subtitle,
                  style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                      fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                note,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.1,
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
    );
  }
}
