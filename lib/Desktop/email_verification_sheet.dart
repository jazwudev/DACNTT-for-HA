import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/Api/UserService.dart';

class EmailVerificationSheet extends StatefulWidget {
  final String email;
  final VoidCallback onVerificationSuccess;

  const EmailVerificationSheet({
    super.key,
    required this.email,
    required this.onVerificationSuccess,
  });

  @override
  EmailVerificationSheetState createState() => EmailVerificationSheetState();
}

class EmailVerificationSheetState extends State<EmailVerificationSheet> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isVerifying = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _verifyCode() async {
    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final verificationCode = _controllers.map((c) => c.text).join();
      await UserService().verifyCode(widget.email, verificationCode);
      widget.onVerificationSuccess();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Verify Your Email',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Enter the 6-digit code sent to ${widget.email}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) {
              return Container(
                width: 50,
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                child: TextField(
                  autofillHints: null,
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      if (index < 5) {
                        _focusNodes[index].unfocus();
                        _focusNodes[index + 1].requestFocus();
                      }
                    }
                  },
                ),
              );
            }),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isVerifying ? null : _verifyCode,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            child: _isVerifying
                ? const CircularProgressIndicator()
                : const Text('Verify'),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () {
              // Implement resend code logic
            },
            child: const Text('Resend Code'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
