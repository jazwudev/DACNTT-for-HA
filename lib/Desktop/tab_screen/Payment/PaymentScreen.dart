// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:my_project/Api/PremiumService.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {

  @override
  void initState() {
    super.initState();
    PremiumService.initialize();
  }

  void _startPayment() async {
    final response = await PremiumService().processMomoPayment();
    if (response["resultCode"] == 0 && response["payUrl"] != null) {
      _showPaymentDialog(response["payUrl"], response["shortLink"]);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lỗi khi tạo thanh toán')),
      );
    }
  }

  void _showPaymentDialog(String payUrl, String shortLink) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Thanh toán MoMo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Vui lòng thanh toán qua MoMo bằng cách nhấn vào nút bên dưới.'),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  // ignore: deprecated_member_use
                  if (await canLaunch(payUrl)) {
                    // ignore: deprecated_member_use
                    await launch(payUrl);
                  } else {
                    throw 'Could not launch $payUrl';
                  }
                },
                child: const Text('Thanh toán ngay'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán Premium')),
      body: Center(
        child: ElevatedButton(
          onPressed: _startPayment,
          child: const Text('Thanh toán với MoMo'),
        ),
      ),
    );
  }
}
