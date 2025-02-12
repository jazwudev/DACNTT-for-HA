import 'package:flutter/material.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Mobile_Screen/EmailVerificationSheet.dart';
import 'package:my_project/reuseable_items.dart';

class EmailSignUpBottomSheet extends StatefulWidget {
  const EmailSignUpBottomSheet({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _EmailSignUpBottomSheetState createState() => _EmailSignUpBottomSheetState();
}

class _EmailSignUpBottomSheetState extends State<EmailSignUpBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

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
            // Xử lý khi xác thực thành công
            Navigator.of(context).pop();
            _showSuccessDialog();
          },
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng Ký Thành Công'),
        content: const Text(
            'Tài khoản của bạn đã được tạo. Bạn có thể đăng nhập ngay bây giờ.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await UserService().register(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _usernameController.text.trim(),
          _fullNameController.text.trim(),
        );

        if (mounted) {
          Navigator.pop(context);
          _showVerificationBottomSheet(_emailController.text.trim());
        }
      } catch (error) {
        _showErrorDialog(error.toString());
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }


  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lỗi'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Đăng Ký Tài Khoản',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),

              // Tên người dùng
              TextFormField(
                controller: _usernameController,
                decoration: customTextFieldDecoration.copyWith(
                  hintText: 'Tên người dùng',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên người dùng';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              // Tên đầy đủ
              TextFormField(
                controller: _fullNameController,
                decoration: customTextFieldDecoration.copyWith(
                  hintText: 'Tên đầy đủ',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên đầy đủ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              // Email
              TextFormField(
                controller: _emailController,
                decoration: customTextFieldDecoration.copyWith(
                  hintText: 'Địa chỉ Email',
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  // Kiểm tra định dạng email
                  final emailRegex =
                      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(value)) {
                    return 'Email không đúng định dạng';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // Mật khẩu
              TextFormField(
                controller: _passwordController,
                decoration: customTextFieldDecoration.copyWith(
                  hintText: 'Mật khẩu',
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                obscureText: _obscurePassword,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập mật khẩu';
                  }
                  if (value.length < 6) {
                    return 'Mật khẩu phải có ít nhất 6 ký tự';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Nút đăng ký
              ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: customElevatedButtonStyle,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Đăng Ký',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
