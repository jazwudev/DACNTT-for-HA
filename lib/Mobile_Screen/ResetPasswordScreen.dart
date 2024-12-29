import 'package:flutter/material.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Mobile_Screen/mobile_onboarding.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ResetPasswordScreenState createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _resetCodeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _currentStage = 'email';
  String _userId = '';
  bool _isLoading = false;

  final UserService _userService = UserService();

  void _requestResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await _userService.requestResetPassword(_emailController.text);
      
      setState(() => _isLoading = false);
      
      if (result['success']) {
        setState(() {
          _currentStage = 'verify';
        });
        _showSuccessDialog(result['message']);
      } else {
        _showErrorDialog(result['message'] ?? 'Có lỗi xảy ra');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Không thể gửi mã reset');
    }
  }

  void _verifyResetCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await _userService.verifyResetPasswordCode(
        email: _emailController.text, 
        resetCode: _resetCodeController.text
      );
      
      setState(() => _isLoading = false);
      
      if (result['success']) {
        setState(() {
          _currentStage = 'reset';
          _userId = result['userId'];
        });
      } else {
        _showErrorDialog(result['message'] ?? 'Mã xác nhận không đúng');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Không thể xác nhận mã');
    }
  }

  void _resetPassword() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isLoading = true);

  try {
    final result = await _userService.resetPassword(
      userId: _userId,
      newPassword: _newPasswordController.text,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      _showSuccessDialog(result['message']);
      // ignore: use_build_context_synchronously
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MobileOnboarding()),
      );

    } else {
      _showErrorDialog(result['message'] ?? 'Không thể đặt lại mật khẩu');
    }
  } catch (e) {
    setState(() => _isLoading = false);
    _showErrorDialog('Đã xảy ra lỗi: $e');
  }
}


  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lỗi'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.of(ctx).pop(),
          )
        ],
      )
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thành công'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.of(ctx).pop(),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt lại mật khẩu')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: _buildCurrentStageWidget(),
        ),
      ),
    );
  }

  Widget _buildCurrentStageWidget() {
    switch (_currentStage) {
      case 'email':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'Email không hợp lệ';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _isLoading 
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _requestResetPassword,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Gửi mã xác nhận'),
                )
          ],
        );
      case 'verify':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextFormField(
              controller: _resetCodeController,
              decoration: const InputDecoration(
                labelText: 'Mã xác nhận',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.security),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập mã xác nhận';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _isLoading 
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _verifyResetCode,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Xác nhận mã'),
                )
          ],
        );
      case 'reset':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextFormField(
              controller: _newPasswordController,
              decoration: const InputDecoration(
                labelText: 'Mật khẩu mới',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập mật khẩu mới';
                }
                if (value.length < 6) {
                  return 'Mật khẩu phải có ít nhất 6 ký tự';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _confirmPasswordController,
              decoration: const InputDecoration(
                labelText: 'Xác nhận mật khẩu',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
              validator: (value) {
                if (value != _newPasswordController.text) {
                  return 'Mật khẩu không khớp';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _isLoading 
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _resetPassword,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Đặt lại mật khẩu'),
                )
          ],
        );
      default:
        return Container();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _resetCodeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
