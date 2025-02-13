// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:zap/Api/PaymentService.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zap/pages/Study/Courses/widgets/confirmation_dialog.dart';


class CourseRegisterButton extends StatefulWidget {
  final String? currentUserId;
  const CourseRegisterButton({
    super.key,
    this.currentUserId,
  });

  @override
  // ignore: library_private_types_in_public_api
  _CourseRegisterButtonState createState() => _CourseRegisterButtonState();
}

class _CourseRegisterButtonState extends State<CourseRegisterButton> {
  final PaymentService _paymentService = PaymentService();

  void _handleRegisterCourse() {
    showDialog(
      context: context,
      builder: (dialogContext) => ConfirmationDialog(
        title: 'Xác nhận đăng ký',
        message: 'Bạn có chắc chắn muốn đăng ký khóa học này không?',
        onConfirm: () {
          Navigator.pop(dialogContext);
          _registerCourse();
        },
      ),
    );
  }

  Future<void> _registerCourse() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      if (widget.currentUserId == null) {
        throw Exception('Vui lòng đăng nhập để đăng ký khóa học');
      }

      const String priceString = "100000";
      final amount = int.parse(priceString.replaceAll(RegExp(r'[^0-9]'), ''));

      final paymentResult = await _paymentService.createPayment(
        amount: amount,
        orderInfo: 'Đăng ký khóa học',
        userId: widget.currentUserId!,
        type: 'course',
        itemId: 'courseId',
      );

      Navigator.of(context, rootNavigator: true).pop();

      if (paymentResult['payUrl'] != null) {
        final payUrl = paymentResult['payUrl'];
        if (await canLaunch(payUrl)) {
          await launch(payUrl);
          _showSuccessSnackBar(
              'Đã chuyển đến trang thanh toán, vui lòng hoàn tất thanh toán!');
        } else {
          _showErrorSnackBar('Không thể mở liên kết thanh toán');
        }
      } else {
        _showErrorSnackBar('Không thể tạo liên kết thanh toán');
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();
      _showErrorSnackBar('Đăng ký khóa học thất bại: ${e.toString()}');
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _handleRegisterCourse,
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Color(0xFF1c49ff),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 8,
          shadowColor: Colors.black45,
        ),
        child: const Text('Đăng ký khóa học'),
      ),
    );
  }
}
