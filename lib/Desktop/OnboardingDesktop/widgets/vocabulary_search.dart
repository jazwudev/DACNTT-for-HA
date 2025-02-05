import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class VocabularySearch extends StatefulWidget {
  const VocabularySearch({super.key});

  @override
  State<VocabularySearch> createState() => _VocabularySearchState();
}

class _VocabularySearchState extends State<VocabularySearch> {
  String _word = '';
  Map<String, dynamic>? _definition;
  final String _selectedLanguage = 'en';
  bool _isLoading = false;

  Future<void> _fetchDefinition(String word) async {
    if (word.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _definition = null;
    });
    try {
      final response = await http.get(Uri.parse(
          'https://api.dictionaryapi.dev/api/v2/entries/$_selectedLanguage/$word'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        setState(() {
          _definition = jsonResponse.isNotEmpty ? jsonResponse[0] : null;
        });
      } else {
        setState(() => _definition = null);
        _showErrorSnackBar('No definition found for "$word"');
      }
    } catch (e) {
      _showErrorSnackBar('Error fetching definition: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorSnackBar(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error, style: const TextStyle(fontSize: 14)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  Widget _buildDefinitionView() {
    if (_definition == null) {
      return const Text(
        'No definition available.',
        style: TextStyle(color: Colors.blueGrey, fontSize: 14),
      );
    }

    final meanings = _definition!['meanings'] as List<dynamic>?;

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: meanings?.length ?? 0,
      itemBuilder: (context, index) {
        final meaning = meanings![index];
        final partOfSpeech = meaning['partOfSpeech'];
        final definitions = meaning['definitions'] as List<dynamic>;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Part of Speech: $partOfSpeech',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
                fontSize: 14,
              ),
            ),
            ...definitions.map((def) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Text(
                  '- ${def['definition']}',
                  style: const TextStyle(fontSize: 12),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white, // Nền trắng
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.transparent), // Viền tối giản
      ),
      title: const Text(
        'Search Vocabulary',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                cursorColor: Color(0xFF1c49ff),
                onChanged: (value) => _word = value,
                decoration: InputDecoration(
                  hintText: 'Enter a word...',
                  hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                  prefixIcon: const Icon(Icons.search,
                      color: Colors.blueGrey, size: 24),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 40, minHeight: 40),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.blueGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF1c49ff)),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              if (_isLoading)
                const CircularProgressIndicator()
              else if (_definition != null)
                _buildDefinitionView(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(
            'Close',
            style: TextStyle(color: Colors.blueGrey, fontSize: 14),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            _fetchDefinition(_word);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF1c49ff),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          ),
          child: const Text(
            'Search',
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
