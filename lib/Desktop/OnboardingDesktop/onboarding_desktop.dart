import 'package:flutter/material.dart';
import 'package:my_project/Desktop/OnboardingDesktop/widgets/navigation_bar.dart';
import 'package:my_project/Desktop/OnboardingDesktop/widgets/section_four.dart';
import 'widgets/section_one.dart';
import 'widgets/section_two.dart';
import 'widgets/section_three.dart';
import 'widgets/footer.dart';

class OnboardingDesktop extends StatelessWidget {
  const OnboardingDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  SectionOne(),
                  SectionTwo(),
                  SectionThree(),
                  SectionFour(),
                  Padding(
                    padding: EdgeInsets.only(top:40.0),
                    child: Footer(),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 20,
              left: 40,
              right: 40,
              child: NavigationBarWidgets(),
            ),
          ],
        ),
      ),
    );
  }
}
