import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:my_project/Desktop/SignInScreenWeb.dart';
import 'package:my_project/Desktop/widgets/social_login_button.dart';

import 'SignUpEmail.dart';

class SignUpChromeScreen extends StatefulWidget {
  const SignUpChromeScreen({super.key});

  @override
  State<SignUpChromeScreen> createState() => _SignUpChromeScreenState();
}

class _SignUpChromeScreenState extends State<SignUpChromeScreen> {
  String _currentScreen = 'signup';

  Future<void> saveFCMToken() async {
    String? token;
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      token = await messaging.getToken();

      User? currentUser = FirebaseAuth.instance.currentUser;
      
      if (currentUser != null) {
        DatabaseReference userRef = FirebaseDatabase.instance.ref("users/${currentUser.uid}");

        await userRef.update({
          "fcmToken": token,
        });
        if (kDebugMode) {
          print("FCM Token saved: $token");
        }
      }
    } catch (e) {
      if (token != null) {
        User? currentUser = FirebaseAuth.instance.currentUser;
        
        if (currentUser != null) {
          DatabaseReference userRef = FirebaseDatabase.instance.ref("users/${currentUser.uid}");

          await userRef.update({
            "fcmToken": token,
          });
          if (kDebugMode) {
            print("FCM Token saved: $token");
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 800;
    final double textFieldWidth =
        isSmallScreen ? screenWidth * 0.7 : screenWidth * 0.4;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: isSmallScreen
                  ? _buildSingleColumnLayout(textFieldWidth)
                  : Row(
                      children: [
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 1,
                          child: _currentScreen == 'signup'
                              ? _buildSignUpScreen(textFieldWidth)
                              : SignUpEmailScreen(
                                  onBack: () =>
                                      setState(() => _currentScreen = 'signup'),
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleColumnLayout(double textFieldWidth) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          _currentScreen == 'signup'
              ? _buildSignUpScreen(textFieldWidth)
              : SignUpEmailScreen(
                  onBack: () => setState(() => _currentScreen = 'signup'),
                ),
        ],
      ),
    );
  }

  Widget _buildSignUpScreen(double buttonWidth) {
    const double buttonHeight = 45;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Create an account to get started',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: buttonWidth,
          height: buttonHeight,
          child: ElevatedButton(
            onPressed: () => setState(() => _currentScreen = 'email'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1c49ff),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(EvaIcons.emailOutline, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'Continue with email',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const _OrDivider(),
        const SizedBox(height: 20),
        SocialLoginButton(
          icon: EvaIcons.facebook,
          label: 'Continue with Facebook',
          buttonWidth: buttonWidth,
          iconColor: Color(0xFF1c49ff),
        ),
        SocialLoginButton(
          icon: EvaIcons.google,
          label: 'Continue with Google',
          buttonWidth: buttonWidth,
          iconColor: Colors.red,
        ),
        const SizedBox(height: 20),
        _buildSignInLink(context),
      ],
    );
  }

  Widget _buildSignInLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Already have an account? ",
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
        GestureDetector(
          onTap: () => _navigateToSignIn(context),
          child: const Text(
            ' Sign in',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF1c49ff),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  void _navigateToSignIn(BuildContext context) {
    if (context.mounted) {
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const LogInChromeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0); // Slide từ phải sang trái
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        ),
      );
    }
  }

}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Divider(
            color: Color(0xffcfcfcf),
            thickness: 2,
            indent: 100,
          ),
        ),
        Text(
          ' Or ',
          style: TextStyle(color: Color(0xff595959)),
        ),
        Expanded(
          child: Divider(
            color: Color(0xffcfcfcf),
            thickness: 2,
            endIndent: 100,
          ),
        ),
      ],
    );
  }
}