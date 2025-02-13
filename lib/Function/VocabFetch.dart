// ignore_for_file: avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:zap/Api/VocabService.dart';

class CategoryHelper {
  final BuildContext context;
  final Function setState;
  final String category;
  final int limit;
  final bool isMounted;
  List<Map<String, dynamic>> vocabList = [];
  String? lastKey;
  bool isEnd = false;
  bool isLoading = false;

  CategoryHelper({
    required this.context,
    required this.setState,
    required this.category,
    required this.limit,
    required this.isMounted,
  });

  static Future<Map<String, dynamic>> fetchCategories(BuildContext context,
      int currentPage, int limit, Function(String) showErrorSnackBar) async {
    try {
      final result = await VocabService().getVocabulary(currentPage, limit);
      return result;
    } catch (error) {
      showErrorSnackBar('Error loading categories: $error');
      rethrow;
    }
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    if (ScaffoldMessenger.of(context).mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  Future<void> fetchInitialData() async {
    setState(() => isLoading = true);
    try {
      final result = await VocabService.getVocabularyByCategory(
        category,
        limit: limit,
      );
      if (isMounted) {
        setState(() {
          vocabList =
              (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
          lastKey = result['lastKey'];
          isEnd = vocabList.isEmpty;
        });
      }
    } catch (error) {
      if (isMounted) {
        if (ScaffoldMessenger.of(context).mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading vocab: $error')),
          );
        }
      }
    } finally {
      if (isMounted) {
        setState(() => isLoading = false);
      }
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
      final newData =
          (result['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (isMounted) {
        setState(() {
          vocabList.addAll(newData);
          lastKey = result['lastKey'];
          isEnd = newData.isEmpty;
        });
      }
    } catch (error) {
      if (isMounted) {
        if (ScaffoldMessenger.of(context).mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading more vocab: $error')),
          );
        }
      }
    } finally {
      if (isMounted) {
        setState(() => isLoading = false);
      }
    }
  }
}
