import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/Sign_up_chrome_screen.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';

class LogInChromeScreen extends StatefulWidget {
  const LogInChromeScreen({super.key});

  @override
  State<LogInChromeScreen> createState() => LogInChromeScreenState();
}

class LogInChromeScreenState extends State<LogInChromeScreen> {
  String _currentScreen = 'login';
  bool _obscurePassword = true;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double commonWidth = screenWidth < 800
        ? MediaQuery.of(context).size.width * 0.7
        : MediaQuery.of(context).size.width * 0.4;

    final ButtonStyle outlineButtonStyle = OutlinedButton.styleFrom(
      foregroundColor: const Color(0xff191919),
      side: const BorderSide(color: Color(0xffcfcfcf), width: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(50),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xffffffff),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: screenWidth > 600
            ? _buildLargeScreenLayout(commonWidth, outlineButtonStyle)
            : _buildSmallScreenLayout(commonWidth, outlineButtonStyle),
      ),
    );
  }

  Widget _buildLargeScreenLayout(
      double commonWidth, ButtonStyle outlineButtonStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: _currentScreen == 'login'
                    ? _buildLoginScreen(commonWidth, outlineButtonStyle)
                    : _buildEmailScreen(commonWidth),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSmallScreenLayout(
      double commonWidth, ButtonStyle outlineButtonStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: _currentScreen == 'login'
              ? _buildLoginScreen(commonWidth, outlineButtonStyle)
              : _buildEmailScreen(commonWidth),
        ),
      ],
    );
  }

  Widget _buildLoginScreen(double commonWidth, ButtonStyle outlineButtonStyle) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Sign in to continue',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: commonWidth,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _currentScreen = 'email';
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1c49ff),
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
        SizedBox(
          width: commonWidth,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HomePageDesktop(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1c49ff),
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
                  'Home Page',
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
        const Row(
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
        ),
        const SizedBox(height: 20),
        _buildSizedOutlinedButton(
          EvaIcons.facebook,
          'Continue with Facebook',
          outlineButtonStyle,
          commonWidth,
          iconColor: const Color(0xFF1c49ff),
        ),
        SizedBox(
          height: 20,
        ),
        _buildSizedOutlinedButton(
          EvaIcons.google,
          'Continue with Google',
          outlineButtonStyle,
          commonWidth,
          iconColor: Colors.red,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account?",
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const SignUpChromeScreen()));
              },
              child: const Text(
                ' Sign up',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF1c49ff),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmailScreen(double commonWidth) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Sign in to continue',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: commonWidth,
          child: TextField(
            controller: emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Colors.grey.shade500,
                  width: 1.5,
                ),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: commonWidth,
          child: TextField(
            controller: passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Colors.grey.shade500,
                  width: 1.5,
                ),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Iconsax.eye_slash5 : Iconsax.eye4,
                  color: Colors.grey,
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: commonWidth,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              // Handle sign-in using emailController.text and passwordController.text
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1c49ff),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sign in',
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Don't have an account?",
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const SignUpChromeScreen()));
              },
              child: const Text(
                ' Sign up',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF1c49ff),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSizedOutlinedButton(
      IconData icon, String label, ButtonStyle outlineButtonStyle, double width,
      {Color iconColor = Colors.black}) {
    return SizedBox(
      width: width,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: Icon(icon, color: iconColor, size: 25),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xff191919),
          ),
        ),
        style: outlineButtonStyle,
      ),
    );
  }
}
