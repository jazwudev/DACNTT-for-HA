import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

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
  MusicPlayerScreen({super.key});

  @override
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

  final Music music = Music(
    title: "Undefeated",
    artist: "XG",
    audioUrl:
    "https://res.cloudinary.com/dppcpvsf7/video/upload/v1736508586/hihi_n6zurm.mp3",
    lyrics: """
Undefeated, uh-huh
That's why they call me undisputed, uh-huh
I'm rankin' up another ______, uh-huh
I been about my ______, now, would you look at ______?
Uh, undefeated, locked and loaded, we about to ______
Caught 'em with that left-right, leave 'em tapped out on the ______
Saw me itchy, sticky swishy, watch me bank a ______
Up in the board (yeah), I'm up in the ______, yeah, yeah
Gojira, fire the ______ (ha)
King of the jungle, I'm beating my ______
They say I'm posing a ______ (threat big)
Just took a ______, and I'm cutting the ______
Ring on my finger, baguettes ('guettes)
Like playing ______, and I don't even ______
That's what I call a finesse
That's what I call a finesse
Ain't no ______, ain't no ______
They can try, but they're never ever slowing me ______
On arrival this is my ______
Crossing my heart, they know we ______
Undefeated, uh-huh
That's why they call me undisputed, uh-huh
I'm rankin' up another ______, uh-huh
I been about my ______, now, would you look at ______?
I pop one with a jumper, then I adios, gotta ______
I'm that prima donna, make 'em do the ______
Not enough, I'm just warmin' up, we up in the ______, oh
I'm ready to hunt, time to eat it ______, oh
One-two step, look who's scared? Now you on the ______
You gon' hear my soundtrack go, "Dun-dun-dun-dun"
I be starting ______ when I pull the ______
I got 'em shook, I'm on a roll, check on my ______
Ain't no ______, ain't no ______
They can try, but they're never ever slowing me ______
On arrival this is my ______
Crossing my heart, they know we ______
Undefeated, uh-huh
That's why they call me undisputed, uh-huh
I'm rankin' up another ______, uh-huh
I been about my ______, now, would you look at ______?
Hey, even though it's been a long ______
Even at the top, I'm wide ______
(Yeah, you know it's XG) and we'd do it all ______
(We the ones they can't beat) oh
Just remember the ______, remember the ______
Now the glitter and ______, oh
We on top of the ______
Need I remind you? They know we ______
Undefeated (oh), uh-huh
That's why they call me undisputed, uh-huh
I'm rankin' up another ______, uh-huh
I been about my ______, now, would you look at ______?
""",
    missingWords: [
      "season", "stats", "that", "blow", "floor", "score", "zone", "breath", "chest", "threat",
      "dub", "net", "chess", "sweat", "rivals", "down", "show", "we", "season", "stats",
      "that", "go", "most", "cut", "up", "run", "riots", "stunt", "stats", "rivals", "down",
      "show", "we", "season", "stats", "that", "way", "awake", "again", "time", "climb",
      "shine", "world", "we", "season", "stats", "that"
    ],
  );
  @override
  void initState() {
    super.initState();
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
    _controllers.forEach((controller) => controller.dispose());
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
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Now Playing: ${music.title} - ${music.artist}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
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
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      _formatDuration(_duration),
                      style: TextStyle(fontSize: 14),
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
                      icon: Icon(Icons.stop),
                      onPressed: () async {
                        await _audioPlayer.stop();
                        setState(() {
                          _isPlaying = false;
                        });
                      },
                    ),
                    Icon(Icons.volume_up),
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
                    padding: EdgeInsets.all(16),
                    child: Text(
                      music.lyrics,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                Container(
                  width: 700,
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Fill in the blanks:',
                        style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 2,
                          ),
                          itemCount: music.missingWords.length,
                          itemBuilder: (context, index) {
                            return TextField(
                              controller: _controllers[index],
                              decoration: InputDecoration(
                                labelText: '${index + 1}',
                                border: OutlineInputBorder(),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _checkAnswers,
                        child: Text('Check Answers'),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Score: $_score/${music.missingWords.length}',
                        style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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