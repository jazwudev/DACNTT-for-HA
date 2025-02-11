import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class Music {
  final String title;
  final String artist;
  final String audioUrl;
  final String lyrics;
  final List<String> missingWords;

  Music({
    required this.title,
    required this.artist,
    required this.audioUrl,
    required this.lyrics,
    required this.missingWords,
  });
}

class MusicPlayerScreen extends StatefulWidget {
  final Map<String, dynamic> audio;

  const MusicPlayerScreen({super.key, required this.audio});

  @override
  // ignore: library_private_types_in_public_api
  _MusicPlayerScreenState createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  List<TextEditingController> _controllers = [];
  int _score = 0;
  double _volume = 1.0;

  late Music music;

  @override
  void initState() {
    super.initState();
    music = Music(
      title: widget.audio['title'],
      artist: widget.audio['artist'],
      audioUrl: widget.audio['audioUrl'],
      lyrics: widget.audio['lyrics'],
      missingWords: (widget.audio['missingWords'] as List? ?? []).cast<String>(),
    );
    _controllers = List.generate(
      music.missingWords.length,
      (index) => TextEditingController(),
    );
    _initAudio();
  }

  void _initAudio() async {
    _audioPlayer.onDurationChanged.listen((duration) {
      setState(() {
        _duration = duration;
      });
    });

    _audioPlayer.onPositionChanged.listen((position) {
      setState(() {
        _position = position;
      });
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        _isPlaying = false;
      });
    });
  }

  void _checkAnswers() {
    int correctAnswers = 0;
    for (int i = 0; i < music.missingWords.length; i++) {
      if (_controllers[i].text.trim().toLowerCase() ==
          music.missingWords[i].toLowerCase()) {
        correctAnswers++;
      }
    }
    setState(() {
      _score = correctAnswers;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('You got $_score out of ${music.missingWords.length} correct!'),
        backgroundColor:
            _score == music.missingWords.length ? Colors.green : Colors.orange,
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes);
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Music Player: ${music.title}'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Now Playing: ${music.title} - ${music.artist}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Slider(
                  value: _position.inSeconds.toDouble(),
                  max: _duration.inSeconds.toDouble(),
                  onChanged: (value) async {
                    await _audioPlayer.seek(Duration(seconds: value.toInt()));
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_position),
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      _formatDuration(_duration),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                      onPressed: () async {
                        if (_isPlaying) {
                          await _audioPlayer.pause();
                        } else {
                          await _audioPlayer.play(UrlSource(music.audioUrl));
                        }
                        setState(() {
                          _isPlaying = !_isPlaying;
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.stop),
                      onPressed: () async {
                        await _audioPlayer.stop();
                        setState(() {
                          _isPlaying = false;
                        });
                      },
                    ),
                    const Icon(Icons.volume_up),
                    SizedBox(
                      width: 8 * 24,
                      child: Slider(
                        value: _volume,
                        min: 0.0,
                        max: 1.0,
                        onChanged: (value) async {
                          setState(() {
                            _volume = value;
                          });
                          await _audioPlayer.setVolume(_volume);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: Row(
              children: [
                // Phần lời bài hát
                Expanded(
                  flex: 3,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      music.lyrics,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                Container(
                  width: 700,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Fill in the blanks:',
                        style:
                            TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 2,
                          ),
                          itemCount: music.missingWords.length,
                          itemBuilder: (context, index) {
                            return TextField(
  autofillHints: null,
                              controller: _controllers[index],
                              decoration: InputDecoration(
                                labelText: '${index + 1}',
                                border: const OutlineInputBorder(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _checkAnswers,
                        child: const Text('Check Answers'),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Score: $_score/${music.missingWords.length}',
                        style:
                            const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}