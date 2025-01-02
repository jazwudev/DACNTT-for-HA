import 'package:flutter/material.dart';
import 'package:my_project/Api/VocabService.dart';
import 'package:audioplayers/audioplayers.dart';

class VocabDetailScreen extends StatefulWidget {
  final String word;

  const VocabDetailScreen({super.key, required this.word});

  @override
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
        title: Text('${widget.word} - Chi tiết'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isError
              ? const Center(child: Text('Không thể tải chi tiết từ vựng.'))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _wordDetail == null
                      ? const Center(child: Text('Không có dữ liệu'))
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Word: ${widget.word}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              Text('Phonetic: ${_wordDetail!['phonetic'] ?? 'N/A'}', style: const TextStyle(fontSize: 18)),
                              const SizedBox(height: 10),

                              if (_wordDetail!['phonetics'] != null && _wordDetail!['phonetics'].isNotEmpty)
                                ..._wordDetail!['phonetics'].map<Widget>((phonetic) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Phonetic: ${phonetic['text'] ?? 'N/A'}', style: const TextStyle(fontSize: 18)),

                                      if (phonetic['audio'] != null && phonetic['audio'].isNotEmpty)
                                        IconButton(
                                          icon: const Icon(Icons.volume_up),
                                          onPressed: () => _playAudio(phonetic['audio']),
                                        ),
                                    ],
                                  );
                                }).toList(),
                              
                              const SizedBox(height: 10),

                              if (_wordDetail!['meanings'] != null)
                                ..._wordDetail!['meanings'].map<Widget>((meaning) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Part of Speech: ${meaning['partOfSpeech'] ?? 'N/A'}', style: const TextStyle(fontSize: 18)),
                                      const SizedBox(height: 10),
                                      if (meaning['definitions'] != null)
                                        ...meaning['definitions'].map<Widget>((definition) {
                                          return Text('Definition: ${definition['definition'] ?? 'N/A'}', style: const TextStyle(fontSize: 18));
                                        }).toList(),
                                      const SizedBox(height: 10),
                                      if (meaning['synonyms'] != null && meaning['synonyms'].isNotEmpty)
                                        Text('Synonyms: ${meaning['synonyms'].join(', ')}', style: const TextStyle(fontSize: 18)),
                                      if (meaning['antonyms'] != null && meaning['antonyms'].isNotEmpty)
                                        Text('Antonyms: ${meaning['antonyms'].join(', ')}', style: const TextStyle(fontSize: 18)),
                                      const SizedBox(height: 20),
                                    ],
                                  );
                                }).toList(),
                              
                              const SizedBox(height: 10),
                              if (_wordDetail!['sourceUrls'] != null && _wordDetail!['sourceUrls'].isNotEmpty)
                                Text('Source: ${_wordDetail!['sourceUrls'][0]}', style: const TextStyle(fontSize: 18)),
                            ],
                          ),
                        ),
                ),
    );
  }
}
