import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PremiumService {
  static late String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3014/api/premium';
    } else if (Platform.isAndroid) {
      // baseUrl = 'http://10.0.2.2:3006/api/tests';
      baseUrl = 'http://192.168.1.9:3014/api/premium';
    } else if (Platform.isIOS) {
      baseUrl = 'http://192.168.1.5:3014/api/premium';
    } else {
      baseUrl = 'http://192.168.1.13:3014/api/premium';
    }
  }

  Future<Map<String, dynamic>> processMomoPayment() async {
    final url = Uri.parse('$baseUrl/payment/momoPayment');
    
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to process payment');
      }
    } catch (e) {
      print('Error calling MoMo API: $e');
      return {'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>?> activatePremium({
    required String userId,
    required String transactionId,
    required int durationDays,
  }) async {
    final url = Uri.parse('$baseUrl/activate');
    try {
      final response = await http.post(
        url,
        headers: {HttpHeaders.contentTypeHeader: 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'transactionId': transactionId,
          'durationDays': durationDays,
        }),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print(
            'Lỗi kích hoạt premium: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Lỗi gọi activatePremium: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> checkPremiumStatus(String userId) async {
    final url = Uri.parse('$baseUrl/status/$userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print(
            'Lỗi kiểm tra premium: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Lỗi gọi checkPremiumStatus: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> cancelPremium(String userId) async {
    final url = Uri.parse('$baseUrl/cancel');
    try {
      final response = await http.post(
        url,
        headers: {HttpHeaders.contentTypeHeader: 'application/json'},
        body: jsonEncode({'userId': userId}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print(
            'Lỗi hủy premium: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Lỗi gọi cancelPremium: $e');
      return null;
    }
  }
}
