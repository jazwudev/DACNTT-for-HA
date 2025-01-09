// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:my_project/Api/VocabService.dart';

class CategoryHelper {
  final BuildContext context;
  final Function setState;
  final String category;
  final int limit;
  List<Map<String, dynamic>> vocabList = [];
  String? lastKey;
  bool isEnd = false;
  bool isLoading = false;

  CategoryHelper({
    required this.context,
    required this.setState,
    required this.category,
    required this.limit,
  });

  // Hàm fetchCategories không phụ thuộc vào setState, nên vẫn để static
  static Future<Map<String, dynamic>> fetchCategories(
      BuildContext context, int currentPage, int limit, Function(String) showErrorSnackBar) async {
    try {
      final result = await VocabService().getVocabulary(currentPage, limit);
      return result;
    } catch (error) {
      showErrorSnackBar('Error loading categories: $error');
      rethrow;
    }
  }

  // Hàm hiển thị Snackbar thông qua context
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> fetchInitialData() async {
    setState(() => isLoading = true);
    try {
      final result = await VocabService.getVocabularyByCategory(
        category,
        limit: limit,
      );
      print('API Response: $result'); // Log dữ liệu từ API
      setState(() {
        vocabList = (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        lastKey = result['lastKey'];
        isEnd = vocabList.isEmpty;
      });
    } catch (error) {
      print('Error fetching initial data: $error'); // Log lỗi
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading vocab: $error')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchMoreData() async {
    if (isLoading || isEnd) return;

    setState(() => isLoading = true);
    try {
      final result = await VocabService.getVocabularyByCategory(
        category,
        limit: limit,
        startAfter: lastKey,
      );
      print('API Response (More Data): $result'); // Log dữ liệu từ API
      final newData = (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      setState(() {
        vocabList.addAll(newData);
        lastKey = result['lastKey'];
        isEnd = newData.isEmpty;
      });
    } catch (error) {
      print('Error fetching more data: $error'); // Log lỗi
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading more vocab: $error')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }
}