import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
          // Container 1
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
                            onPressed: () {
                              if (!context.mounted) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const LogInChromeScreen()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff1c49ff),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Icon(
                              FontAwesomeIcons.play,
                              color: Colors.white,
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
          // Container 2
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.8,
            color: const Color(0xfff5f5f5),
            child: const Padding(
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
          // Container 3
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
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: Color(0xfff5f5f5),
            child: Padding(
              padding: EdgeInsets.all(60.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  // Phần nội dung văn bản
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Start your journey towards mastering the English language today!",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xff12205a),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: EdgeInsets.only(left: 100.0, right: 100),
                          child: Text(
                            "Our comprehensive English courses are tailored for all levels, from beginners to advanced learners. Enjoy interactive lessons, expert guidance, and a supportive community to help you achieve fluency.",
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xff666666),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  Wrap(
                    spacing: 30,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildFeatureContainer(
                        icon: FontAwesomeIcons.globe,
                        title: "Interactive Lessons",
                        description:
                            "Engage in interactive lessons designed to improve your speaking, listening, and writing skills.",
                      ),
                      _buildFeatureContainer(
                        icon: FontAwesomeIcons.userGraduate,
                        title: "Expert Guidance",
                        description:
                            "Learn from experienced instructors who provide personalized feedback and support.",
                      ),
                      _buildFeatureContainer(
                        icon: FontAwesomeIcons.peopleGroup,
                        title: "Supportive Community",
                        description:
                            "Join a community of learners to practice and improve your English together.",
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.3,
              width: MediaQuery.of(context).size.width * 0.9,
              decoration: BoxDecoration(
                color: Color(0xff1c49ff),
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/logo2.png',
                          height: 150,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '© 2024. All Rights Reserved.',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.facebook,
                              color: Colors.white,
                              size: 30,
                            ),
                            SizedBox(width: 10),
                            Icon(
                              FontAwesomeIcons.twitter,
                              color: Colors.white,
                              size: 30,
                            ),
                            SizedBox(width: 10),
                            Icon(
                              FontAwesomeIcons.instagram,
                              color: Colors.white,
                              size: 30,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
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
            'assets/images/Logo.png',
            width: 40,
            height: 40,
          ),
          Row(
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
                  if (context.mounted) {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const LogInChromeScreen(),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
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

  Widget _buildFeatureContainer({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).toInt()),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 50, color: const Color(0xff12205a)),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xff12205a),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff666666),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
