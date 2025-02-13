import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Desktop/widgets/custom_text_field.dart';
import 'email_verification_sheet.dart';

class SignUpEmailScreen extends StatefulWidget {
  final VoidCallback onBack;

  const SignUpEmailScreen({super.key, required this.onBack});

  @override
  SignUpEmailScreenState createState() => SignUpEmailScreenState();
}

class SignUpEmailScreenState extends State<SignUpEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 800;
    final double textFieldWidth =
        isSmallScreen ? screenWidth * 0.7 : screenWidth * 0.4;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Create an account to get started',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _fullNameController,
                label: 'Full Name',
                validator: (value) =>
                    value!.isEmpty ? 'Full Name is required' : null,
                width: textFieldWidth,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _usernameController,
                label: 'Username',
                validator: (value) =>
                    value!.isEmpty ? 'Username is required' : null,
                width: textFieldWidth,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
                width: textFieldWidth,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _passwordController,
                label: 'Password',
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Iconsax.eye_slash5 : Iconsax.eye4,
                    color: Colors.grey,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator: _validatePassword,
                width: textFieldWidth,
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: textFieldWidth,
          height: 50,
          child: ElevatedButton(
            onPressed: _register,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1c49ff),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'Sign up',
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
          ),
        ),
      ],
    );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return !emailRegex.hasMatch(value) ? 'Invalid email format' : null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await UserService().register(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _usernameController.text.trim(),
        _fullNameController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context);
      _showVerificationBottomSheet(_emailController.text.trim());
    } catch (error) {
      if (!mounted) return;
      _showErrorDialog(_getErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showVerificationBottomSheet(String email) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) {
        return EmailVerificationSheet(
          email: email,
          onVerificationSuccess: () {
            if (mounted) {
              Navigator.of(context).pop();
              _showSuccessDialog();
            }
          },
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registration Successful'),
        content:
            const Text('Your account has been created. You can log in now.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _getErrorMessage(dynamic error) {
    if (error is String) return error;
    if (error is Exception) return error.toString();
    return 'An unexpected error occurred. Please try again.';
  }
}
