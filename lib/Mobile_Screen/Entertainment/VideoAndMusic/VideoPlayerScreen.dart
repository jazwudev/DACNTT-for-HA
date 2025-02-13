import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:video_player/video_player.dart';

import '../../../../Api/VideoService.dart';

class VideoPlayerScreen extends StatefulWidget {
  final Map<String, dynamic> video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  // ignore: library_private_types_in_public_api
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  final ScrollController _scrollController = ScrollController();
  int _currentTranscriptIndex = 0;
  List<Map<String, dynamic>> _transcript = [];
  bool _isLoading = true;

  Future<void> _fetchTranscript() async {
    try {
      final transcript =
          await VideoService.getTranscript(widget.video['transcript_id']);
      setState(() {
        _transcript = transcript;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchTranscript().then((_) {
      try {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.video['video_url']),
        )..initialize().then((_) {
            setState(() {});
            _controller.setLooping(false);
            _startTranscriptSync();
            _controller.addListener(_videoListener);
          }).catchError((error) {
            if (kDebugMode) {
              print('Video initialization error: $error');
            }
          });
      } catch (e) {
        if (kDebugMode) {
          print('Error loading video: $e');
        }
      }
    });
  }

  void _videoListener() {
    if (_controller.value.position >= _controller.value.duration) {
      setState(() {
        _currentTranscriptIndex = 0;
      });
    }
  }

  void _startTranscriptSync() {
    _transcriptSyncTimer?.cancel();
    _transcriptSyncTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_controller.value.isInitialized && _transcript.isNotEmpty) {
        int currentPositionInSeconds = _controller.value.position.inSeconds;
        int newIndex = _transcript.lastIndexWhere(
          (item) => item['time'] <= currentPositionInSeconds,
        );

        if (newIndex != -1 &&
            newIndex != _currentTranscriptIndex &&
            _scrollController.hasClients) {
          setState(() {
            _currentTranscriptIndex = newIndex;
          });

          double viewportHeight = _scrollController.position.viewportDimension;
          double itemHeight = 45.0;
          double targetPosition = (_currentTranscriptIndex * itemHeight) -
              (viewportHeight / 2) +
              (itemHeight / 2);
          targetPosition = targetPosition.clamp(
            0.0,
            _scrollController.position.maxScrollExtent,
          );

          _scrollController.animateTo(
            targetPosition,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  Timer? _transcriptSyncTimer;

  @override
  void dispose() {
    _transcriptSyncTimer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Video Section (Left Side)
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey
                                      .withAlpha((0.2 * 255).toInt()),
                                  spreadRadius: 2,
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: VideoPlayer(_controller),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _controller.seekTo(
                                              _controller.value.position -
                                                  const Duration(seconds: 10));
                                        });
                                      },
                                      icon: const Icon(
                                          FontAwesomeIcons.rotateLeft),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _controller.value.isPlaying
                                              ? _controller.pause()
                                              : _controller.play();
                                        });
                                      },
                                      icon: Icon(
                                        _controller.value.isPlaying
                                            ? FontAwesomeIcons.pause
                                            : FontAwesomeIcons.play,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _controller.seekTo(
                                              _controller.value.position +
                                                  const Duration(seconds: 10));
                                        });
                                      },
                                      icon: const Icon(
                                          FontAwesomeIcons.rotateRight),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Transcript Section (Right Side)
                        Expanded(
                          flex: 1,
                          child: Container(
                            height: MediaQuery.of(context).size.height *
                                0.7, // Giới hạn chiều cao
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey
                                      .withAlpha((0.2 * 255).toInt()),
                                  spreadRadius: 2,
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(8),
                              itemCount: _transcript.length,
                              shrinkWrap: true,
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final item = _transcript[index];
                                final isCurrentTranscript =
                                    index == _currentTranscriptIndex;

                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 12,
                                  ),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: isCurrentTranscript
                                        ? Colors.blue
                                            .withAlpha((0.1 * 255).toInt())
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 50,
                                        child: Text(
                                          '${(item['time'] ~/ 60).toString().padLeft(2, '0')}:${(item['time'] % 60).toString().padLeft(2, '0')}',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item['text'],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: isCurrentTranscript
                                                ? Colors.blue[800]
                                                : Colors.black87,
                                            fontWeight: isCurrentTranscript
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
