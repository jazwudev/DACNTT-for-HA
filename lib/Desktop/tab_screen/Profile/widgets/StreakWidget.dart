import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:my_project/Api/PaymentService.dart';

class StreakWidget extends StatefulWidget {
  final int streak;
  final String? userId;
  final Future<Map<String, dynamic>> userData;
  const StreakWidget({
    super.key,
    required this.streak,
    this.userId,
    required this.userData,
  });

  @override
  State<StreakWidget> createState() => _StreakWidgetState();
}

class _StreakWidgetState extends State<StreakWidget> {
  final PaymentService _paymentService = PaymentService();

  // Định nghĩa custom ElevatedButton style
  final ButtonStyle customElevatedButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF1c49ff),
    shadowColor: null,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(50),
    ),
    textStyle: const TextStyle(
      color: Color(0xFFFFFFFF),
      fontSize: 14.0,
      fontWeight: FontWeight.bold,
    ),
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
  );

  void _upgradePremium() async {
    if (widget.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lỗi: Không tìm thấy userId"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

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

      final paymentResult = await _paymentService.createPayment(
        amount: int.parse(amountStr),
        orderInfo: orderInfo,
        userId: userId,
        type: type,
        itemId: itemId,
      );

      Navigator.of(context, rootNavigator: true).pop();

      if (paymentResult['payUrl'] != null) {
        final payUrl = paymentResult['payUrl'];
        if (await canLaunch(payUrl)) {
          await launch(payUrl);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  "Đã chuyển đến trang thanh toán, vui lòng hoàn tất thanh toán!"),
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
        // Phần hiển thị streak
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

        FutureBuilder<Map<String, dynamic>>(
          future: widget.userData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasError) {
              return Text('Lỗi: ${snapshot.error}');
            }
            if (!snapshot.hasData || snapshot.data == null) {
              return const Text('Không có dữ liệu người dùng.');
            }

            final userData = snapshot.data!;
            final premium = userData['premium'];
            final isPremium = premium?['isPremium'] ?? false;
            final premiumStart =
                premium?['premiumStart'] ?? 'Chưa có thông tin';
            final premiumExpiry =
                premium?['premiumExpiry'] ?? 'Chưa có thông tin';

            String formattedPremiumStart =
                (premiumStart != null && premiumStart is int)
                    ? _formatDateTime(
                        DateTime.fromMillisecondsSinceEpoch(premiumStart))
                    : 'Chưa có thông tin';

            String formattedPremiumExpiry =
                (premiumExpiry != null && premiumExpiry is int)
                    ? _formatDateTime(
                        DateTime.fromMillisecondsSinceEpoch(premiumExpiry))
                    : 'Chưa có thông tin';

            return isPremium
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade400, Colors.green.shade700],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withAlpha((0.5 * 255).toInt()),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'Bạn đã là Premium!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ngày kích hoạt: $formattedPremiumStart',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Hạn sử dụng: $formattedPremiumExpiry',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ElevatedButton(
                    onPressed: _upgradePremium,
                    style: customElevatedButtonStyle,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(FontAwesomeIcons.solidWebAwesome, color: Colors.amber),
                          SizedBox(width: 16),
                          Text(
                            'Mua gói Zap Premium',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
          },
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
