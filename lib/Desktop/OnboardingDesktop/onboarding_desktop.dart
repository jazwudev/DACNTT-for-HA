import 'package:flutter/material.dart';
import 'package:my_project/Desktop/OnboardingDesktop/widgets/navigation_bar.dart';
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
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  SectionOne(),
                  SectionTwo(),
                  SectionThree(),
                  Footer(),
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
