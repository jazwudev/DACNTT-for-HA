import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/SignInScreenWeb.dart';

class OnboardingDesktopSmall extends StatefulWidget {
  const OnboardingDesktopSmall({super.key});

  @override
  State<OnboardingDesktopSmall> createState() => _OnboardingDesktopSmallState();
}

class _OnboardingDesktopSmallState extends State<OnboardingDesktopSmall> {
  @override
  Widget build(BuildContext context) {
    bool isSmallScreen = MediaQuery.of(context).size.width <= 1000;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Stack(
          children: [
            isSmallScreen
                ? _buildSmallScreenScrollView()
                : _buildLargeScreenScrollView(),
            // Navigation Bar
            Positioned(
              top: 20,
              left: 40,
              right: 40,
              child: _buildNavigationBar(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallScreenScrollView() {
    return SingleChildScrollView(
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
                Expanded(
                  flex: 6,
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
                          width: MediaQuery.of(context).size.width * 0.2,
                          child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xff1c49ff),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Icon(
                                Iconsax.play,
                                color: Colors.white,
                              )),
                        ),
                      ],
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
            color: Color(0xfff5f5f5),
            child: const Column(
              children: [
                Expanded(
                  flex: 6,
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
                // Expanded(
                //   flex: 4,
                //   child: Padding(
                //     padding: const EdgeInsets.only(
                //         left: 16.0, right: 16.0, bottom: 60),
                //     child: Column(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Card(
                //           color: Colors.white,
                //           shape: RoundedRectangleBorder(
                //             borderRadius: BorderRadius.circular(15),
                //           ),
                //           elevation: 2,
                //           child: SizedBox(
                //             width: MediaQuery.of(context).size.width * 0.4,
                //             height: MediaQuery.of(context).size.height * 0.6,
                //             child: Column(
                //               children: [
                //                 Expanded(
                //                   child: Image.asset(
                //                     'assets/images/onboardpic1.png', // URL của hình ảnh thứ nhất
                //                     fit: BoxFit.cover,
                //                     width: double.infinity,
                //                     errorBuilder: (context, error, stackTrace) {
                //                       return const Icon(Icons.broken_image,
                //                           size: 50);
                //                     },
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           ),
                //         ),
                //         const SizedBox(width: 8),
                //         Card(
                //           color: Colors.white,
                //           shape: RoundedRectangleBorder(
                //             borderRadius: BorderRadius.circular(15),
                //           ),
                //           elevation: 2,
                //           child: SizedBox(
                //             width: MediaQuery.of(context).size.width * 0.4,
                //             height: MediaQuery.of(context).size.height * 0.6,
                //             child: Column(
                //               children: [
                //                 Expanded(
                //                   child: Image.asset(
                //                     'assets/images/onboardpic2.png',
                //                     fit: BoxFit.cover,
                //                     width: double.infinity,
                //                     errorBuilder: (context, error, stackTrace) {
                //                       return const Icon(Icons.broken_image,
                //                           size: 50);
                //                     },
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           ),
                //         )
                //       ],
                //     ),
                //   ),
                // ),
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
                  flex: 6,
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
                  flex: 4,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          color: Colors.white,
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: 20),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 200,
                          width: MediaQuery.of(context).size.width * 0.8,
                          child: PageView.builder(
                            scrollDirection: Axis.vertical,
                            itemCount: 3,
                            itemBuilder: (context, index) {
                              return const Stack(
                                alignment: Alignment.center,
                                children: [],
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
              color: i % 2 == 0 ? Color(0xfff5f5f5) : Colors.white,
            ),
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.5,
              decoration: BoxDecoration(
                color: Color(0xff1c49ff),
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
    );
  }

  Widget _buildLargeScreenScrollView() {
    return const SingleChildScrollView();
  }

  Widget _buildNavigationBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.2 * 255).toInt()),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            'assets/images/logo.png',
            width: 40,
            height: 40,
          ),
          Container(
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
                  color: Color(0xfff5f5f5),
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
                    if (context.mounted) {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) =>
                              const LogInChromeScreen(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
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
