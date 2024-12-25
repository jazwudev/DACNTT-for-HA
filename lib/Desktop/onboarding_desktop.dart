import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/log_in_chrome_screen.dart';

class OnboardingDesktop extends StatefulWidget {
  const OnboardingDesktop({super.key});

  @override
  State<OnboardingDesktop> createState() => _OnboardingDesktopState();
}

class _OnboardingDesktopState extends State<OnboardingDesktop> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Stack(
          children: [
            // Nội dung chính
            SingleChildScrollView(
              child: Column(
                children: [
                  //Container 1
                  Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.8,
                    color: Colors.white,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Phần bên trái
                        Expanded(
                          flex: 6, // Chiếm 60% chiều rộng
                          child: Padding(
                            padding: const EdgeInsets.all(60.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "The language learning app that gets you talking",
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff12205a),
                                  ),
                                  textAlign: TextAlign.left,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  "Talk out loud, get instant feedback, and become fluent with the world’s most advanced AI language tutor.",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xff666666),
                                  ),
                                ),
                                const SizedBox(height: 30),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.2,
                                  child: ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xff1c49ff),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Get started for free',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.only(
                                top: 60.0, bottom: 20, left: 40),
                            child: Image.asset(
                              'assets/images/pic1.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  //Container 2
                  Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.8,
                    color: const Color(0xfff5f5f5),
                    child: Column(
                      children: [
                        const Expanded(
                          flex: 6, // Chiếm 60% chiều rộng
                          child: Padding(
                            padding: EdgeInsets.all(60.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "You need to speak a language out loud to learn it.",
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff12205a),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 20),
                                Text(
                                  "Speak’s core philosophy is centered around getting you speaking out loud, as much as possible.",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xff666666),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4, // Chiếm 40% chiều rộng
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 16.0, right: 16.0, bottom: 60),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Card(
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  elevation: 0, // Xóa shadow
                                  child: SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.4, // Chiều rộng 40%
                                    height: MediaQuery.of(context).size.height *
                                        0.6, // Điều chỉnh chiều cao
                                    child: const Center(
                                      child: Text(
                                        "Card 1",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 8,
                                ),
                                Card(
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  elevation: 0, // Xóa shadow
                                  child: SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.4, // Chiều rộng 40%
                                    height: MediaQuery.of(context).size.height *
                                        0.6, // Điều chỉnh chiều cao
                                    child: const Center(
                                      child: Text(
                                        "Card 2",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  //Container 3
                  Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.8,
                    color: Colors.white,
                    child: Column(
                      children: [
                        const Expanded(
                          flex: 6, // Chiếm 60% chiều cao
                          child: Padding(
                            padding: EdgeInsets.all(60.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Introducing Speak Tutor. The world’s best English teacher.",
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff12205a),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 20),
                                Text(
                                  "Speak Tutor is your very own language tutor, dedicated to helping you improve 24/7. It may surprise you with all of its unique abilities.",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xff666666),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4, // Chiếm 40% chiều cao
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                // Phần mô tả giới thiệu
                                Container(
                                  width: double.infinity,
                                  color: Colors.white,
                                  // padding: EdgeInsets.all(20.0),
                                  child: const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(height: 20),
                                    ],
                                  ),
                                ),

                                SizedBox(
                                  height: 200,
                                  width:
                                      MediaQuery.of(context).size.width * 0.8,
                                  child: PageView.builder(
                                    scrollDirection: Axis.vertical,
                                    itemCount: 3,
                                    itemBuilder: (context, index) {
                                      return Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          if (index == 2)
                                            _buildCard(
                                                "Stay motivated and reach your goals",
                                                Colors.orange),
                                          if (index == 1)
                                            _buildCard("Card 2", Colors.green),
                                          if (index == 0)
                                            _buildCard("Card 1", Colors.blue),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  for (int i = 0; i < 5; i++)
                    Container(
                      height: MediaQuery.of(context).size.height * 0.8,
                      color: i % 2 == 0 ? const Color(0xfff5f5f5) : Colors.white,
                    ),
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      decoration: BoxDecoration(
                        color: const Color(0xff1c49ff),
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Nov25',
                                style: TextStyle(
                                  fontSize: 100,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Column 2',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            // Navigation Bar
            Positioned(
              top: 20,
              left: 40,
              right: 40,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _buildButton(
                      label: "Explore",
                      color: Colors.white,
                      textColor: Colors.black,
                      icon: Iconsax.arrow_down_14,
                      onPressed: () {},
                    ),
                    const SizedBox(width: 10),
                    _buildButton(
                      label: "English",
                      color: const Color(0xfff5f5f5),
                      textColor: Colors.black,
                      icon: Iconsax.arrow_down_14,
                      onPressed: () {},
                    ),
                    const SizedBox(width: 10),
                    _buildButton(
                      label: "Get Started",
                      color: const Color(0xff1c49ff),
                      textColor: Colors.white,
                      icon: Iconsax.arrow_right_1,
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => const LogInChromeScreen()));
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required Color color,
    required Color textColor,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Icon(icon, color: textColor, size: 12),
        ],
      ),
    );
  }
}

// Hàm tạo Card widget
Widget _buildCard(String text, Color color) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 10.0),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.5),
          spreadRadius: 2,
          blurRadius: 5,
          offset: const Offset(0, 3), // Bóng
        ),
      ],
    ),
    child: Center(
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ),
  );
}
