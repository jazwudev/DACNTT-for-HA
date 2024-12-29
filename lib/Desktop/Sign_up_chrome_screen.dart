import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/log_in_chrome_screen.dart';
import 'package:my_project/Services/authService.dart';

class SignUpChromeScreen extends StatefulWidget {
  const SignUpChromeScreen({super.key});

  @override
  State<SignUpChromeScreen> createState() => SignUpChromeScreenState();
}

class SignUpChromeScreenState extends State<SignUpChromeScreen> {
  String _currentScreen = 'signup';
  bool _obscurePassword = true;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Biến để lưu thông báo lỗi
  String? nameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;

  @override
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    final bool isSmallScreen = screenWidth < 800;

    final double textFieldWidth =
        isSmallScreen ? screenWidth * 0.7 : screenWidth * 0.4;

    return Scaffold(
      backgroundColor: const Color(0xffffffff),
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
                              : _buildEmailScreen(textFieldWidth),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

// Layout cho màn hình nhỏ
  Widget _buildSingleColumnLayout(double textFieldWidth) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          _currentScreen == 'signup'
              ? _buildSignUpScreen(textFieldWidth)
              : _buildEmailScreen(textFieldWidth),
        ],
      ),
    );
  }

  Widget _buildSignUpScreen(double buttonWidth) {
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(EvaIcons.emailOutline,
                    color: Colors.white, size: 20),
                SizedBox(
                  width: 10,
                ),
                const Text(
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
          buttonWidth,
          Color(0xFF1c49ff),
        ),
        _buildSizedOutlinedButton(
          EvaIcons.google,
          'Continue with Google',
          buttonWidth,
          Colors.red,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Already have an account? ",
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            GestureDetector(
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const LogInChromeScreen()));
              },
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
        ),
      ],
    );
  }

  Widget _buildSizedOutlinedButton(
      IconData icon, String label, double width, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SizedBox(
        width: width,
        height: 50,
        child: OutlinedButton.icon(
          onPressed: () {
            // Xử lý sự kiện đăng nhập qua mạng xã hội
          },
          icon: Icon(icon, size: 25, color: iconColor),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff191919),
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xffcfcfcf), width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailScreen(double textFieldWidth) {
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
        const SizedBox(height: 30),
        _buildTextField('Name', false, nameController, (value) {
          setState(() {
            nameError = value;
          });
        }, nameError, textFieldWidth),
        const SizedBox(height: 10),
        _buildTextField('Email', false, emailController, (value) {
          setState(() {
            emailError = value;
          });
        }, emailError, textFieldWidth),
        const SizedBox(height: 10),
        _buildTextField('Password', true, passwordController, (value) {
          setState(() {
            passwordError = value;
          });
        }, passwordError, textFieldWidth),
        const SizedBox(height: 10),
        _buildTextField('Confirm Password', true, confirmPasswordController,
            (value) {
          setState(() {
            confirmPasswordError = value;
          });
        }, confirmPasswordError, textFieldWidth),
        const SizedBox(height: 30),
        SizedBox(
          width: textFieldWidth,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              // Kiểm tra các trường nhập liệu
              String name = nameController.text.trim();
              String email = emailController.text.trim();
              String password = passwordController.text.trim();
              String confirmPassword = confirmPasswordController.text.trim();

              setState(() {
                nameError = name.isEmpty ? "Name is required" : null;
                emailError = email.isEmpty ? "Email is required" : null;
                passwordError =
                    password.isEmpty ? "Password is required" : null;
                confirmPasswordError = confirmPassword.isEmpty
                    ? "Confirm Password is required"
                    : (password != confirmPassword
                        ? "Passwords do not match"
                        : null);
              });

              // if (nameError == null &&
              //     emailError == null &&
              //     passwordError == null &&
              //     confirmPasswordError == null) {
              //   // Gọi phương thức đăng ký
              //   AuthService.signUpWithEmail(
              //     context: context,
              //     name: name,
              //     email: email,
              //     password: password,
              //     confirmPassword: confirmPassword,
              //   ).then((_) {
              //     // Đăng ký thành công
              //     Navigator.pop(context);
              //     _showDialog(context,
              //         'Đăng ký thành công! Hãy xác thực email và đăng nhập ngay nhé!');
              //   }).catchError((error) {
              //     // Xử lý lỗi
              //     _showDialog(context, 'Đã xảy ra lỗi: ${error.toString()}');
              //   });
              // }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1c49ff),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: const Text(
              'Sign up',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    bool isPassword,
    TextEditingController controller,
    Function(String?)? onChanged,
    String? errorText,
    double textFieldWidth,
  ) {
    return SizedBox(
      width: textFieldWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            obscureText: isPassword && _obscurePassword,
            decoration: InputDecoration(
              labelText: label,
              labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
              errorText: errorText,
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
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 12,
              ),
              suffixIcon: isPassword
                  ? IconButton(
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
                    )
                  : null,
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // Đoạn mã này sẽ được sử dụng cho dialog thông báo
  void _showDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Text(message),
        );
      },
    );
  }
}
