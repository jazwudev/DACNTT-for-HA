import 'dart:async';
import 'package:flutter/material.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/reuseable_items.dart';

class EmailVerificationSheet extends StatefulWidget {
  final String email;
  final VoidCallback onVerificationSuccess;

  const EmailVerificationSheet({
    super.key, 
    required this.email, 
    required this.onVerificationSuccess
  });

  @override
  _EmailVerificationSheetState createState() => _EmailVerificationSheetState();
}

class _EmailVerificationSheetState extends State<EmailVerificationSheet> {
  final _codeController = TextEditingController();
  bool _isLoading = false;
  int _remainingTime = 300; // 5 phút
  Timer? _countdownTimer;
  int _resendAttempts = 0;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _remainingTime--;
        });
        
        if (_remainingTime <= 0) {
          timer.cancel();
          _handleVerificationTimeout();
        }
      } else {
        timer.cancel();
      }
    });
  }

  void _handleVerificationTimeout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hết Thời Gian'),
        content: const Text('Mã xác thực đã hết hạn. Vui lòng yêu cầu mã mới.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resendVerificationCode();
            },
            child: const Text('Gửi Lại Mã'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _resendVerificationCode() async {
    // Giới hạn số lần gửi lại mã
    if (_resendAttempts >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn đã vượt quá số lần gửi lại mã. Vui lòng thử lại sau.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _resendAttempts++;
    });

    try {
      // await UserService().resendVerificationCode(widget.email);
      
      // Đặt lại thời gian đếm ngược
      setState(() {
        _remainingTime = 300;
      });
      _startCountdown();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã xác thực mới đã được gửi'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gửi lại mã thất bại: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _verifyCode() async {
    // Kiểm tra độ dài mã xác thực
    if (_codeController.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã xác thực phải có 6 chữ số'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await UserService().verifyCode(
        widget.email, 
        _codeController.text.trim()
      );
      
      // Hủy timer khi xác thực thành công
      _countdownTimer?.cancel();
      widget.onVerificationSuccess();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Xác Thực Email',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Mã xác thực 6 chữ số đã được gửi đến ${widget.email}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          TextField(
            autofillHints: null,
            controller: _codeController,
            decoration: InputDecoration(
              hintText: 'Nhập mã xác thực 6 chữ số',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            keyboardType: TextInputType.number,
            maxLength: 6, // Giới hạn 6 ký tự
            textAlign: TextAlign.center, // Canh giữa
            style: const TextStyle(letterSpacing: 10), // Khoảng cách giữa các số
          ),
          const SizedBox(height: 10),
          Text(
            'Mã xác thực sẽ hết hạn sau: ${_remainingTime ~/ 60}:${(_remainingTime % 60).toString().padLeft(2, '0')}',
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isLoading ? null : _verifyCode,
            style: customElevatedButtonStyle,
            child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text(
                  'Xác Thực',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
          ),
          TextButton(
            onPressed: _resendVerificationCode,
            child: Text('Gửi lại mã (${3 - _resendAttempts} lần)'),
          ),
        ],
      ),
    );
  }
}
