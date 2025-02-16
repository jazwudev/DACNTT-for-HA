import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PaymentService {
  static late String baseUrl;

  static Future<void> initialize() async {
    // if (kIsWeb) {
    //   baseUrl = 'http://localhost:3000/premium';
    // } else if (Platform.isAndroid) {
    //   bool emulator = await DeviceUtils.isEmulator();
    //   baseUrl = emulator
    //       ? 'http://10.0.2.2:3000/premium'
    //       : 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/premium';
    // } else if (Platform.isIOS) {
    //   baseUrl = 'http://localhost:3000/premium';
    // } else {
      baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/premium';
    // }
  }

  Future<List<Map<String, dynamic>>> getCompletedTransactions() async {
    try {
      final response =
          await http.get(Uri.parse("$baseUrl/completedTransaction"));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      } else {
        throw Exception("Failed to load completed transactions");
      }
    } catch (e) {
      throw Exception("Error: ${e.toString()}");
    }
  }

  Future<List<Map<String, dynamic>>> getPendingTransactions() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/pendingTransaction"));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      } else {
        throw Exception("Failed to load pending transactions");
      }
    } catch (e) {
      throw Exception("Error: ${e.toString()}");
    }
  }

  Future<Map<String, dynamic>> createPayment({
    required int amount,
    required String orderInfo,
    required String userId,
    required String type,
    String? itemId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/create-payment'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'amount': amount,
          'orderInfo': orderInfo,
          'userId': userId,
          'type': type,
          'itemId': itemId,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Tạo thanh toán thất bại: ${response.body}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Lỗi trong quá trình tạo thanh toán: $e');
      }
      rethrow;
    }
  }
}
