import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: NavigationBarWidgets(),
            ),
            SliverLayoutBuilder(
              builder: (BuildContext context, SliverConstraints constraints) {
                return SliverList(
                  delegate: SliverChildListDelegate([
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.crossAxisExtent,
                      ),
                      child: const SectionOne(),
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.crossAxisExtent,
                      ),
                      child: const SectionTwo(),
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.crossAxisExtent,
                      ),
                      child: const SectionThree(),
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.crossAxisExtent,
                      ),
                      child: const SectionFour(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 40.0),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.crossAxisExtent,
                        ),
                        child: const Footer(),
                      ),
                    ),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}