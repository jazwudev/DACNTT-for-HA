import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class VocabularyApi {
  static late String _baseUrl;

  static void initialize() {
    if (kIsWeb) {
      _baseUrl = 'http://localhost:8080/api/vocabulary';
    } else {
      _baseUrl = 'http://10.0.2.2:8080/api/vocabulary';
    }
  }

static Future<List<Map<String, String>>> getAllVocab() async {
  try {
    final response = await http.get(Uri.parse('$_baseUrl/'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((vocab) {
        return {
          'word': vocab['word'] as String,
          'definition': vocab['definition'] as String,
          'category': vocab['category'] as String,
        };
      }).toList();
    } else {
      throw Exception('Failed to load vocabularies');
    }
  } catch (error) {
    throw Exception('Error getting vocabularies: $error');
  }
}


  static Future<void> addVocabulary(String word, String meaning, String category) async {
    final url = '$_baseUrl/add';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'word': word,
          'meaning': meaning,
          'category': category,
        }),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to add vocabulary');
      }
    } catch (error) {
      throw Exception('Error adding vocabulary: $error');
    }
  }

  static Future<void> addAutoVocabulary(List<Map<String, String>> vocabularies) async {
    final url = '$_baseUrl/add-auto';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'vocabulary': vocabularies}),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to add auto vocabularies');
      }
    } catch (error) {
      throw Exception('Error adding auto vocabularies: $error');
    }
  }
}
