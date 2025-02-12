import 'package:flutter/material.dart';
import 'package:my_project/Desktop/Sign_up_chrome_screen.dart';
import 'package:my_project/Desktop/widgets/email_sign_in_screen.dart';
import 'package:my_project/Desktop/widgets/login_screen.dart';
import 'package:my_project/Function/email_login_service.dart';
import 'package:my_project/Function/facebook_login_service.dart';
import 'package:my_project/Function/google_login_service.dart';
import 'package:my_project/Mobile_Screen/ResetPasswordScreen.dart';

class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  String _currentScreen = 'login';
  bool _obscurePassword = true;
  bool _isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _handleSignIn() async {
    setState(() {
      _isLoading = true;
    });

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    await EmailLoginService().handleSignIn(context, email, password);

    setState(() {
      _isLoading = false;
    });
  }

  void _handleFacebookLogin() async {
    FacebookLoginService(context).handleFacebookLogin();
  }

  void _handleGoogleLogin() {
    GoogleLoginService(context).handleGoogleLogin();
  }

  void _handleForgotPassword() {
    if (context.mounted) {
      Navigator.of(context).push(_buildSlideTransition(const ResetPasswordBottomSheet()));
    }
  }

  void _switchToEmailLogin() {
    setState(() {
      _currentScreen = 'email';
    });
  }

  void _switchToLogin() {
    setState(() {
      _currentScreen = 'login';
    });
  }

  void _onSignUpTap() {
    if (context.mounted) {
      Navigator.of(context).push(_buildSlideTransition(const SignUpChromeScreen()));
    }
  }

  PageRouteBuilder _buildSlideTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double commonWidth =
        screenWidth < 800 ? screenWidth * 0.7 : screenWidth * 0.4;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: screenWidth > 600
            ? _buildLargeScreenLayout(commonWidth)
            : _buildSmallScreenLayout(commonWidth),
      ),
    );
  }

  Widget _buildLargeScreenLayout(double commonWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: _currentScreen == 'login'
                    ? LoginScreen(
                        commonWidth: commonWidth,
                        onContinueWithEmail: _switchToEmailLogin,
                        onFacebookLogin: _handleFacebookLogin,
                        onGoogleLogin: _handleGoogleLogin,
                        onSignUpTap: _onSignUpTap,
                      )
                    : EmailSignInScreen(
                        commonWidth: commonWidth,
                        emailController: emailController,
                        passwordController: passwordController,
                        obscurePassword: _obscurePassword,
                        onTogglePasswordVisibility: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        onForgotPassword: _handleForgotPassword,
                        onSignIn: _handleSignIn,
                        isLoading: _isLoading,
                        onSignUpTap: _onSignUpTap,
                        onBack: _switchToLogin,
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSmallScreenLayout(double commonWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: _currentScreen == 'login'
              ? LoginScreen(
                  commonWidth: commonWidth,
                  onContinueWithEmail: _switchToEmailLogin,
                  onFacebookLogin: _handleFacebookLogin,
                  onGoogleLogin: _handleGoogleLogin,
                  onSignUpTap: _onSignUpTap,
                )
              : EmailSignInScreen(
                  commonWidth: commonWidth,
                  emailController: emailController,
                  passwordController: passwordController,
                  obscurePassword: _obscurePassword,
                  onTogglePasswordVisibility: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  onForgotPassword: _handleForgotPassword,
                  onSignIn: _handleSignIn,
                  isLoading: _isLoading,
                  onSignUpTap: _onSignUpTap,
                  onBack: _switchToLogin,
                ),
        ),
      ],
    );
  }
}
