import 'package:flutter/material.dart';

class Republic extends StatefulWidget {
  const Republic({super.key});

  @override
  State<Republic> createState() => _RepublicState();
}

class _RepublicState extends State<Republic> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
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
                    // _buildButton(
                    //   label: "Explore",
                    //   color: Colors.white,
                    //   textColor: Colors.black,
                    //   icon: Iconsax.arrow_down_14,
                    //   onPressed: () {},
                    // ),
                    // const SizedBox(width: 10),
                    // _buildButton(
                    //   label: "English",
                    //   color: const Color(0xfff5f5f5),
                    //   textColor: Colors.black,
                    //   icon: Iconsax.arrow_down_14,
                    //   onPressed: () {},
                    // ),
                    // const SizedBox(width: 10),
                    // _buildButton(
                    //   label: "Get Started",
                    //   color: const Color(0xff1c49ff),
                    //   textColor: Colors.white,
                    //   icon: Iconsax.arrow_right_1,
                    //   onPressed: () {
                    //     Navigator.of(context).push(MaterialPageRoute(
                    //         builder: (context) => const LogInChromeScreen()));
                    //   },
                    // ),
                  ],
                ),
              ),
            ),
      ],),
    );
  }
}