import 'package:flutter/material.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Mobile_Screen/mobile_onboarding.dart';
import 'package:my_project/reuseable_items.dart';

class ResetPasswordBottomSheet extends StatefulWidget {
  const ResetPasswordBottomSheet({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ResetPasswordBottomSheetState createState() =>
      _ResetPasswordBottomSheetState();
}

class _ResetPasswordBottomSheetState extends State<ResetPasswordBottomSheet> {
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
      final result =
          await _userService.requestResetPassword(_emailController.text);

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
          email: _emailController.text, resetCode: _resetCodeController.text);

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
            ));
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
            ));
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20.0),
        topRight: Radius.circular(20.0),
      ),
      child: Material(
        child: Container(
          color: Colors.white,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.9,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: _buildCurrentStageWidget(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStageWidget() {
    switch (_currentStage) {
      case 'email':
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Đặt lại mật khẩu của bạn',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            TextFormField(
              controller: _emailController,
              decoration: customTextFieldDecoration.copyWith(
                hintText: 'Email',
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                    .hasMatch(value)) {
                  return 'Email không hợp lệ';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _requestResetPassword,
                      style: customElevatedButtonStyle,
                      child: const Text(
                        'Gửi mã xác nhận',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
          ],
        );
      case 'verify':
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Đặt lại mật khẩu của bạn',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _resetCodeController,
              decoration: customTextFieldDecoration.copyWith(
                hintText: 'Mã xác nhận',
                prefixIcon: const Icon(Icons.security),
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
                    style: customElevatedButtonStyle,
                    child: const Text('Xác nhận mã'),
                  )
          ],
        );
      case 'reset':
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Đặt lại mật khẩu của bạn',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _newPasswordController,
              decoration: customTextFieldDecoration.copyWith(
                hintText: 'Mật khẩu mới',
                prefixIcon: const Icon(Icons.lock),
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
              decoration: customTextFieldDecoration.copyWith(
                hintText: 'Xác nhận mật khẩu',
                prefixIcon: const Icon(Icons.lock),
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
                    style: customElevatedButtonStyle,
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
