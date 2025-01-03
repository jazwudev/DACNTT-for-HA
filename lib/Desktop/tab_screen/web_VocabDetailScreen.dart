import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/VocabService.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:my_project/Desktop/widgets/loading_overlay.dart';
import 'package:my_project/reuseable_items.dart';

class VocabDetailDialog extends StatefulWidget {
  final String word;

  const VocabDetailDialog({super.key, required this.word});

  @override
  State<VocabDetailDialog> createState() => _VocabDetailDialogState();
}

class _VocabDetailDialogState extends State<VocabDetailDialog> {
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
    final url =
        'https://api.dictionaryapi.dev/api/v2/entries/en/${widget.word}';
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
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        width: MediaQuery.of(context).size.width * 0.6,
        child: _isLoading
            ? const Center(
                child: LoadingOverlay(isLoading: true),
              )
            : _isError
                ? const Center(child: Text('Unable to load word details.'))
                : SingleChildScrollView(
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
                        const SizedBox(height: 10),
                        Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              style: customElevatedButtonStyle,
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                'Close',
                                style: TextStyle(
                                  color: Color(0xFFFFFFFF),
                                  fontSize: 14.0,
                                ),
                              ),
                            )),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeader() {
    final String? audioUrl = _wordDetail?['phonetics']?.firstWhere(
      (phonetic) => phonetic['audio'] != null && phonetic['audio'].isNotEmpty,
      orElse: () => null,
    )?['audio'];

    return Text(
      widget.word,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildPhonetics() {
    if (_wordDetail?['phonetics'] == null ||
        _wordDetail!['phonetics'].isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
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
              Text(phonetic['text'] ?? 'N/A'),
              if (phonetic['audio'] != null && phonetic['audio'].isNotEmpty)
                IconButton(
                  icon: const Icon(Iconsax.volume_high5),
                  onPressed: () => _playAudio(phonetic['audio']),
                ),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildMeanings() {
    if (_wordDetail?['meanings'] == null) {
      return const SizedBox.shrink();
    }
    return Column(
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
              Text('Part of Speech: ${meaning['partOfSpeech'] ?? 'N/A'}'),
              if (meaning['definitions'] != null)
                ...meaning['definitions'].map<Widget>((definition) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Text('- ${definition['definition'] ?? 'N/A'}'),
                  );
                }).toList(),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSource() {
    if (_wordDetail?['sourceUrls'] == null ||
        _wordDetail!['sourceUrls'].isEmpty) {
      return const SizedBox.shrink();
    }
    return InkWell(
      onTap: () {
        // Implement source URL handling
      },
      child: Text(
        _wordDetail!['sourceUrls'][0],
        style: const TextStyle(fontSize: 16, color: Color(0xFF1c49ff)),
      ),
    );
  }
}
