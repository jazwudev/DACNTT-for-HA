import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:my_project/Api/SimulatedConversationService.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/SimulatedConversationDetail.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<Map<String, dynamic>>? _dialogues;
  String _word = '';
  Map<String, dynamic>? _definition;
  String _selectedLanguage = 'en';
  String? _currentlyPlayingUrl;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchDialogues();
  }

  Future<void> _playAudio(String audioUrl) async {
    try {
      if (_currentlyPlayingUrl == audioUrl) {
        await _audioPlayer.stop();
        setState(() => _currentlyPlayingUrl = null);
      } else {
        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(audioUrl));
        setState(() => _currentlyPlayingUrl = audioUrl);
      }
    } catch (e) {
      _showErrorSnackBar('Error playing audio: $e');
    }
  }

  Future<void> _fetchDialogues() async {
    try {
      _isLoadingNotifier.value = true;
      final dialogues = await SimulatedConversationService.getAllDialogues();
      if (mounted) {
        setState(() => _dialogues = dialogues);
      }
    } catch (e) {
      _showErrorSnackBar(e);
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  Future<void> _fetchDefinition(String word) async {
    if (word.trim().isEmpty) return;

    try {
      _isLoadingNotifier.value = true;
      final response = await http.get(Uri.parse(
          'https://api.dictionaryapi.dev/api/v2/entries/$_selectedLanguage/$word'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        setState(() =>
            _definition = jsonResponse.isNotEmpty ? jsonResponse[0] : null);
      } else {
        setState(() => _definition = null);
        _showErrorSnackBar('No definition found for "$word"');
      }
    } catch (e) {
      _showErrorSnackBar('Error fetching definition: $e');
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  void _showErrorSnackBar(dynamic error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$error'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  void _navigateToDetail(Map<String, dynamic> dialogue) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DialoguePage(dialogue: dialogue)),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) => _word = value,
              onSubmitted: _fetchDefinition,
              decoration: InputDecoration(
                hintText: 'Search for a word...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButton<String>(
              value: _selectedLanguage,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() => _selectedLanguage = newValue);
                  if (_word.isNotEmpty) _fetchDefinition(_word);
                }
              },
              items: const [
                DropdownMenuItem(value: 'en', child: Text('🇬🇧 EN')),
                DropdownMenuItem(value: 'es', child: Text('🇪🇸 ES')),
                DropdownMenuItem(value: 'fr', child: Text('🇫🇷 FR')),
                DropdownMenuItem(value: 'de', child: Text('🇩🇪 DE')),
                DropdownMenuItem(value: 'it', child: Text('🇮🇹 IT')),
              ],
              underline: const SizedBox.shrink(),
              icon: const Icon(Icons.language),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefinitionView() {
    if (_definition == null) return const SizedBox.shrink();

    final List<dynamic> phonetics = _definition!['phonetics'] ?? [];
    final List<Widget> audioButtons = phonetics.where((phonetic) {
      return phonetic['audio'] != null &&
          phonetic['audio'].toString().isNotEmpty;
    }).map<Widget>((phonetic) {
      final bool isPlaying = _currentlyPlayingUrl == phonetic['audio'];
      final String source = phonetic['sourceUrl'] != null
          ? Uri.parse(phonetic['sourceUrl']).host
          : 'pronunciation';
      final String? licenseInfo =
          phonetic['license'] != null ? '${phonetic['license']['name']}' : null;

      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
          children: [
            IconButton(
              icon: Icon(
                isPlaying ? Icons.stop_circle : Icons.play_circle,
                color: Colors.blue,
                size: 32,
              ),
              onPressed: () => _playAudio(phonetic['audio']),
              tooltip: 'Play $source',
            ),
            if (licenseInfo != null)
              Text(
                licenseInfo,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                ),
              ),
          ],
        ),
      );
    }).toList();

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _definition!['word'],
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...phonetics.where((p) => p['text'] != null).map(
                            (p) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                p['text'],
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey.shade600,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
                if (audioButtons.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Column(children: audioButtons),
                ],
              ],
            ),
            const Divider(height: 32),
            Expanded(
              child: ListView.builder(
                itemCount: _definition!['meanings'].length,
                itemBuilder: (context, index) {
                  final meaning = _definition!['meanings'][index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            meaning['partOfSpeech'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...meaning['definitions'].map<Widget>((definition) {
                          return Padding(
                            padding:
                                const EdgeInsets.only(left: 16, bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '• ${definition['definition']}',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                if (definition['example'] != null)
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 8, left: 16),
                                    child: Text(
                                      '"${definition['example']}"',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                        if (meaning['synonyms'].isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 16, bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Synonyms:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  children: meaning['synonyms']
                                      .map<Widget>((synonym) {
                                    return Chip(
                                      label: Text(synonym),
                                      backgroundColor: Colors.green.shade50,
                                      labelStyle: TextStyle(
                                          color: Colors.green.shade700),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        if (meaning['antonyms'].isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 16, bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Antonyms:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  children: meaning['antonyms']
                                      .map<Widget>((antonym) {
                                    return Chip(
                                      label: Text(antonym),
                                      backgroundColor: Colors.red.shade50,
                                      labelStyle:
                                          TextStyle(color: Colors.red.shade700),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (_definition!['license'] != null ||
                _definition!['sourceUrls'] != null)
              Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_definition!['license'] != null) ...[
                      Text(
                        'License: ${_definition!['license']['name']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (_definition!['license']['url'] != null)
                        Text(
                          _definition!['license']['url'],
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade600,
                          ),
                        ),
                    ],
                    if (_definition!['sourceUrls'] != null &&
                        (_definition!['sourceUrls'] as List).isNotEmpty)
                      Text(
                        'Source: ${_definition!['sourceUrls'][0]}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialoguesList() {
    if (_dialogues == null || _dialogues!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline,
                size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No dialogues available',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _dialogues!.length,
      itemBuilder: (context, index) {
        final currentDialogue = _dialogues![index];
        return Column(
          children: currentDialogue.entries.map((entry) {
            final dialogue = entry.value as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: InforContainer(
                title: dialogue['title'] ?? 'No Title',
                buttonText: 'Xem thêm',
                imagePath: 'assets/images/cardcourseimage/CC001.png',
                description:
                    'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này.',
                onButtonPressed: () => _navigateToDetail({entry.key: dialogue}),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _isLoadingNotifier,
              builder: (context, isLoading, child) {
                if (isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                return _definition != null
                    ? _buildDefinitionView()
                    : _buildDialoguesList();
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}
