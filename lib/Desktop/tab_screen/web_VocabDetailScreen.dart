import 'package:flutter/material.dart';
import 'package:my_project/Api/VocabService.dart';
import 'package:audioplayers/audioplayers.dart';

class VocabDetailScreen extends StatefulWidget {
  final String word;

  const VocabDetailScreen({super.key, required this.word});

  @override
  // ignore: library_private_types_in_public_api
  _VocabDetailScreenState createState() => _VocabDetailScreenState();
}

class _VocabDetailScreenState extends State<VocabDetailScreen> {
  Map<String, dynamic>? _wordDetail;
  bool _isLoading = true;
  bool _isError = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadWordDetail();
  }

  void _loadWordDetail() {
    final url = 'https://api.dictionaryapi.dev/api/v2/entries/en/${widget.word}';
    VocabService.fetchWordDetail(url).then((data) {
      setState(() {
        _wordDetail = data.isNotEmpty ? data[0] : null;
        _isLoading = false;
      });
    }).catchError((error) {
      setState(() {
        _isLoading = false;
        _isError = true;
      });
      print("Error loading word detail: $error");
    });
  }

  void _playAudio(String? audioUrl) {
    if (audioUrl != null && audioUrl.isNotEmpty) {
      _audioPlayer.play(UrlSource(audioUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.word} - Details'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isError
              ? const Center(child: Text('Unable to load word details.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      if (_wordDetail != null) ...[
                        _buildPhonetics(),
                        const SizedBox(height: 20),
                        _buildMeanings(),
                        const SizedBox(height: 20),
                        _buildSource(),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader() {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.word,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Phonetic: ${_wordDetail?['phonetic'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhonetics() {
    if (_wordDetail?['phonetics'] == null || _wordDetail!['phonetics'].isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Phonetics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ..._wordDetail!['phonetics'].map<Widget>((phonetic) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    phonetic['text'] ?? 'N/A',
                    style: const TextStyle(fontSize: 18),
                  ),
                  if (phonetic['audio'] != null && phonetic['audio'].isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.volume_up),
                      onPressed: () => _playAudio(phonetic['audio']),
                    ),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMeanings() {
    if (_wordDetail?['meanings'] == null) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Meanings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ..._wordDetail!['meanings'].map<Widget>((meaning) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Part of Speech: ${meaning['partOfSpeech'] ?? 'N/A'}',
                    style: const TextStyle(fontSize: 18),
                  ),
                  if (meaning['definitions'] != null)
                    ...meaning['definitions'].map<Widget>((definition) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Text(
                          '- ${definition['definition'] ?? 'N/A'}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }).toList(),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSource() {
    if (_wordDetail?['sourceUrls'] == null || _wordDetail!['sourceUrls'].isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Source',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                
              },
              child: Text(
                _wordDetail!['sourceUrls'][0],
                style: const TextStyle(fontSize: 16, color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
