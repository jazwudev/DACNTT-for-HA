import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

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
  List<dynamic>? conversationHistory,
  dynamic learningContext,
  Function(String) onResponse,
  Function(dynamic) onError, {
  Function()? onComplete,
}) async {
  conversationHistory ??= [];
  try {
    final url = '$baseUrl/';
    print('Sending request to: $url');

    final request = http.Request('POST', Uri.parse(url))
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'text/event-stream'
      ..body = jsonEncode({
        'message': message,
        'conversationHistory': conversationHistory,
        'learningContext': learningContext,
      });

    final response = await request.send();
    print('Response status code: ${response.statusCode}');

    if (response.statusCode == 200) {
      String accumulatedData = '';
      response.stream.listen(
        (data) {
          final chunk = String.fromCharCodes(data);
          accumulatedData += chunk;

          final events = accumulatedData.split('\n\n');
          for (var event in events) {
            if (event.isNotEmpty) {
              _handleEventData(event, onResponse, onError);
            }
          }

          accumulatedData = events.last;
        },
        onDone: () {
          _handleDone();
          onComplete?.call();
        },
        onError: (error) => _handleError(error, onError),
        cancelOnError: true,
      );
    } else {
      onError('Stream error: ${response.statusCode}');
    }
  } catch (e) {
    onError(e);
  }
}

static void _handleEventData(
  String data,
  Function(String) onData,
  Function(dynamic) onError,
) {
  try {
    if (data.startsWith('data: ')) {
      data = data.substring(6).trim();
    }

    if (data.isEmpty || !data.startsWith('{')) {
      return;
    }

    final decodedData = jsonDecode(data);

    if (decodedData is Map) {
      if (decodedData.containsKey('word')) {
        final word = decodedData['word'] ?? '';
        final isLast = decodedData['isLast'] ?? false;

        onData(word);

        if (isLast) {
          _unsubscribeFromSSE();
        }
      } 
      else {
        final message = decodedData['generated_text'] ??
            decodedData['text'] ??
            decodedData['message'] ??
            '';

        if (message.isNotEmpty) {
          onData(message);
        }
      }
    } else if (decodedData is String) {
      onData(decodedData);
    }
  } catch (e) {
    try {
      final jsonMatch = RegExp(r'\{.*\}').firstMatch(data);
      if (jsonMatch != null) {
        final partialJson = jsonMatch.group(0);
        if (partialJson != null) {
          final partialData = jsonDecode(partialJson);
          if (partialData is Map && partialData.containsKey('word')) {
            onData(partialData['word'] ?? '');
          }
        }
      }
    } catch (parseError) {
      print("Failed to parse partial data: $parseError");
      onError('Invalid response format');
    }
  }
}

  static void _handleError(dynamic error, Function(dynamic) onError) {
    print("SSE Error: $error");
    onError(error);
    _unsubscribeFromSSE();
  }

  static void _handleDone() {
    print("SSE Done");
    _unsubscribeFromSSE();
  }

  static void _unsubscribeFromSSE() {
  }
}