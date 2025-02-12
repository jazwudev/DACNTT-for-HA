import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class VocabularySearch extends StatefulWidget {
  const VocabularySearch({super.key});

  @override
  State<VocabularySearch> createState() => _VocabularySearchState();
}

class _VocabularySearchState extends State<VocabularySearch> {
  // ignore: unused_field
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
        content: Text(error, style: const TextStyle(fontSize: 16)),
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
                    const Icon(Icons.format_quote,
                        color: Colors.grey, size: 20),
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
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No definition available.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
            ),
          ],
        ),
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
        if (word != null) ...[
          Text(
            word,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (phonetics != null && phonetics.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            children: phonetics
                .map((phonetic) => _buildPhoneticCard(phonetic))
                .toList(),
          ),
          const SizedBox(height: 24),
        ],
        if (meanings != null && meanings.isNotEmpty) ...[
          ...meanings.map((meaning) {
            final partOfSpeech = meaning['partOfSpeech'];
            final List<dynamic>? definitions = meaning['definitions'];
            final List<dynamic>? synonyms = meaning['synonyms'];
            final List<dynamic>? antonyms = meaning['antonyms'];

            return Container(
              margin: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      partOfSpeech,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (definitions != null && definitions.isNotEmpty)
                    ...definitions
                        .map((def) => _buildDefinitionCard(def))
                        ,
                  if (synonyms != null && synonyms.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildChipSection('Synonyms', synonyms),
                  ],
                  if (antonyms != null && antonyms.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildChipSection('Antonyms', antonyms),
                  ],
                ],
              ),
            );
          }),
        ],
        if (license != null ||
            (sourceUrls != null && sourceUrls.isNotEmpty)) ...[
          const Divider(height: 32),
          if (license != null)
            ListTile(
              leading: const Icon(Icons.copyright, color: Colors.grey),
              title: const Text('License'),
              subtitle: Text('${license['name']} - ${license['url']}'),
              dense: true,
            ),
          if (sourceUrls != null && sourceUrls.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.link, color: Colors.grey),
              title: const Text('Sources'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: sourceUrls
                    .map((url) =>
                        Text(url, style: const TextStyle(color: Colors.blue)))
                    .toList(),
              ),
              dense: true,
            ),
        ],
      ],
    );
  }

  Widget _buildChipSection(String title, List<dynamic> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .map((item) => Chip(
                    label: Text(item),
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: const TextStyle(color: Colors.black87),
                  ))
              .toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 700,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Dictionary',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
  autofillHints: null,
                    controller: _searchController,
                    onChanged: (value) => _word = value,
                    onSubmitted: (value) => _fetchDefinition(value),
                    decoration: InputDecoration(
                      hintText: 'Search for a word...',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      prefixIcon: const Icon(Icons.search, color: Colors.blue),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _word = '';
                                  _definition = null;
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: Colors.blue, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : SingleChildScrollView(
                        child: _buildDefinitionView(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
