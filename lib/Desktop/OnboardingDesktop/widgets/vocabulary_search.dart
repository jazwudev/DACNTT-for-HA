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
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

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

  Future<void> _playAudio(String url) async {
    try {
      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      _showErrorSnackBar('Error playing audio: $e');
    }
  }

  void _showErrorSnackBar(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error, style: const TextStyle(fontSize: 14)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red.shade700,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildPhoneticCard(Map<String, dynamic> phonetic) {
    final text = phonetic['text'];
    final audio = phonetic['audio'];
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (text != null)
              Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontFamily: 'RobotoMono',
                ),
              ),
            if (audio != null && audio.toString().isNotEmpty) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.volume_up, color: Colors.blue),
                onPressed: () => _playAudio(audio),
                tooltip: 'Play pronunciation',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDefinitionCard(Map<String, dynamic> definition) {
    final definitionText = definition['definition'];
    final example = definition['example'];

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              definitionText,
              style: const TextStyle(fontSize: 16),
            ),
            if (example != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote, color: Colors.grey, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        example,
                        style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDefinitionView() {
    if (_definition == null) {
      return const Text(
        'No definition available.',
        style: TextStyle(color: Colors.blueGrey, fontSize: 18),
      );
    }

    final String? word = _definition!['word'];
    final List<dynamic>? phonetics = _definition!['phonetics'];
    final List<dynamic>? meanings = _definition!['meanings'];
    final license = _definition!['license'];
    final List<dynamic>? sourceUrls = _definition!['sourceUrls'];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Part of Speech: $partOfSpeech',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
                fontSize: 18,
              ),
            ),
            ...definitions.map((def) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Text(
                  '- ${def['definition']}',
                  style: const TextStyle(fontSize: 16),
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Search Vocabulary',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) => _word = value,
                decoration: InputDecoration(
                  hintText: 'Enter a word...',
                  hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
                  prefixIcon: const Icon(Icons.search, color: Colors.blueGrey, size: 28),
                  prefixIconConstraints: const BoxConstraints(minWidth: 50, minHeight: 50),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.blueGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.blueAccent),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                ),
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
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
            style: TextStyle(color: Colors.blueGrey, fontSize: 18),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            _fetchDefinition(_word);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          ),
          child: const Text(
            'Search',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      ],
    );
  }
}