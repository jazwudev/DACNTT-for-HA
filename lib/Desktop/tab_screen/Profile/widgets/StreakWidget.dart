import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:my_project/Api/PaymentService.dart'; // Đảm bảo file PaymentService.dart đã được thiết lập đúng

class StreakWidget extends StatefulWidget {
  final int streak;
   final String? userId;
  const StreakWidget({
    super.key,
    required this.streak, 
    this.userId,
  });

  @override
  State<StreakWidget> createState() => _StreakWidgetState();
}

class _StreakWidgetState extends State<StreakWidget> {
  final PaymentService _paymentService = PaymentService();

  void _upgradePremium() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      const String amountStr = "150000";
      const String orderInfo = "Mua Premium";
      String userId = widget.userId!;
      const String type = "premium";
      const String itemId = "";

      // Gọi API tạo thanh toán
      final paymentResult = await _paymentService.createPayment(
        amount: int.parse(amountStr),
        orderInfo: orderInfo,
        userId: userId,
        type: type,
        itemId: itemId,
      );

      // Đóng dialog loading
      Navigator.of(context, rootNavigator: true).pop();

      if (paymentResult['payUrl'] != null) {
        final payUrl = paymentResult['payUrl'];
        if (await canLaunch(payUrl)) {
          await launch(payUrl);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Đã chuyển đến trang thanh toán, vui lòng hoàn tất thanh toán!"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Không thể mở liên kết thanh toán"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Không thể tạo liên kết thanh toán"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Thanh toán thất bại: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFireActive = widget.streak >= 3;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Column(
          children: [
            Icon(
              FontAwesomeIcons.fire,
              color: isFireActive ? Colors.orange : Colors.grey,
              size: 60,
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.streak} ngày',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isFireActive ? Colors.orange : Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFireActive ? 'Ngọn lửa đang cháy!' : 'Hãy tiếp tục điểm danh!',
              style: TextStyle(
                fontSize: 12,
                color: isFireActive ? Colors.orange : Colors.black54,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: _upgradePremium,
          child: const Text('Nâng cấp premium'),
        ),
      ],
    );
  }
}
