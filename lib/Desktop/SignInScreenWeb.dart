import 'package:flutter/material.dart';
import 'package:my_project/Desktop/SignInForm.dart';
import 'package:my_project/Desktop/widgets/AdvertisementWidget.dart';

class LogInChromeScreen extends StatelessWidget {
  const LogInChromeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.only(left: 100.0, right: 100),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (screenWidth > 600)
                const Expanded(
                  flex: 1,
                  child: Center(
                    child: AdvertisementWidget(),
                  ),
                ),
              const Expanded(
                flex: 1,
                child: Center(
                  child: SignInForm(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
