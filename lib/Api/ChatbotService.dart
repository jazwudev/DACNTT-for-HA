import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_client_sse/flutter_client_sse.dart';
import 'package:flutter_client_sse/constants/sse_request_type_enum.dart';

class ChatbotService {
  static late final String baseUrl;

  static void initialize() {
    if (kIsWeb) {
      baseUrl = 'http://localhost:3011/api/chatbot';
    } else if (Platform.isAndroid) {
      baseUrl = 'http://192.168.1.9:3011/api/chatbot';
    } else if (Platform.isIOS) {
      baseUrl = 'http://localhost:3011/api/chatbot';
    } else {
      baseUrl = 'http://localhost:3011/api/chatbot';
    }
  }

static void streamMessage(
  String message,
  String? sessionId,
  List<Map<String, dynamic>>? contextHistory,
  Function(String) onData,
  Function(dynamic) onError,
) {
  try {
    final sse = SSEClient.subscribeToSSE(
      url: baseUrl,
      header: {
        "Content-Type": "application/json",
        "Accept": "text/event-stream",
        "Cache-Control": "no-cache",
      },
      method: SSERequestType.POST,
      body: {
        "message": message,
        "sessionId": sessionId,
        "contextHistory": contextHistory,
      },
    );

    sse.listen(
      (event) {
        if (event.data != null) {
          _handleEventData(event.data!, onData, onError);
        }
      },
      onError: (error) {
        _handleError(error, onError);
      },
      onDone: () {
        _handleDone();
      },
    );
  } catch (e) {
    _handleError(e, onError);
  }
}

static void _handleEventData(
  String data,
  Function(String) onData,
  Function(dynamic) onError,
) {
  try {
    final decodedData = jsonDecode(data);
    
    if (decodedData is Map) {
      String message = '';
      if (decodedData['generated_text'] != null) {
        message = decodedData['generated_text'];
      } else if (decodedData['text'] != null) {
        message = decodedData['text'];
      } else if (decodedData['message'] != null) {
        message = decodedData['message'];
      } else if (decodedData['word'] != null) {
        message = decodedData['word'];
      }

      // Split the message into words
      List<String> words = message.split(' ');

      // Send each word with a delay
      for (int i = 0; i < words.length; i++) {
        Future.delayed(Duration(milliseconds: 100 * i), () {
          onData('${words[i]} ');
        });
      }

      if (decodedData['isLast'] == true || decodedData['is_last'] == true) {
        SSEClient.unsubscribeFromSSE();
      }
    } else if (decodedData is String) {
      onData(decodedData);
    }
  } catch (e) {
    print("Error decoding data: $e");
    onError('Invalid response format');
    SSEClient.unsubscribeFromSSE();
  }
}


  static void _handleError(dynamic error, Function(dynamic) onError) {
  print("SSE Error: $error");
  onError(error);
  SSEClient.unsubscribeFromSSE();
}

static void _handleDone() {
  print("SSE Done");
  SSEClient.unsubscribeFromSSE();
}
}