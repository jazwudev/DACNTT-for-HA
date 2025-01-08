import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../Api/VideoService.dart';

class VideoPlayerScreen extends StatefulWidget {
  final Map<String, dynamic> video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  final ScrollController _scrollController = ScrollController();
  int _currentTranscriptIndex = 0;
  List<Map<String, dynamic>> _transcript = [];
  bool _isLoading = true;
  String _errorMessage = '';

  Future<void> _fetchTranscript() async {
    try {
      final transcript = await VideoService.getTranscript(
          widget.video['transcript_id']);
      setState(() {
        _transcript = transcript;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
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
        )
          ..initialize().then((_) {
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
    // Kiểm tra nếu video đã kết thúc
    if (_controller.value.position >= _controller.value.duration) {
      setState(() {
        // Reset vị trí transcript khi video kết thúc
        _currentTranscriptIndex = 0;
      });
    }
  }


  void _startTranscriptSync() {
    // Hủy timer cũ nếu có
    _transcriptSyncTimer?.cancel();

    _transcriptSyncTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) {
          if (_controller.value.isInitialized && _transcript.isNotEmpty) {
            int currentPositionInSeconds = _controller.value.position.inSeconds;

            int newIndex = _transcript.lastIndexWhere(
                  (item) => item['time'] <= currentPositionInSeconds,
            );

            if (newIndex != -1 && newIndex != _currentTranscriptIndex &&
                _scrollController.hasClients) {
              setState(() {
                _currentTranscriptIndex = newIndex;
              });

              // Tính toán vị trí cuộn chính xác
              double viewportHeight = _scrollController.position
                  .viewportDimension;
              double itemHeight = 45.0; // Chiều cao ước tính của mỗi item

              // Tính toán vị trí để item hiện tại ở giữa viewport
              double targetPosition = (_currentTranscriptIndex * itemHeight) -
                  (viewportHeight / 2) + (itemHeight / 2);

              // Đảm bảo không cuộn quá giới hạn
              targetPosition = targetPosition.clamp(
                0.0,
                _scrollController.position.maxScrollExtent,
              );

              // Cuộn mượt mà đến vị trí
              _scrollController.animateTo(
                targetPosition,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          }
        });
  }

// Thêm biến để lưu timer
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
      appBar: AppBar(
        title: const Text('Video Player with Transcript'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : LayoutBuilder(
        builder: (context, constraints) {
          // Calculate dimensions
          final availableHeight = constraints.maxHeight;
          final videoHeight = availableHeight * 0.5; // 50% for video section
          final transcriptHeight = availableHeight - videoHeight -
              80; // Remaining space minus padding/divider

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Video Section
                SizedBox(
                  height: videoHeight,
                  child: Column(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: VideoPlayer(_controller),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _controller.value.isPlaying
                                    ? _controller.pause()
                                    : _controller.play();
                              });
                            },
                            child: Icon(
                              _controller.value.isPlaying ? Icons.pause : Icons
                                  .play_arrow,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(height: 24),

                // Transcript Section with fixed height
                Container(
                  height: transcriptHeight,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _transcript.length,
                    itemBuilder: (context, index) {
                      final item = _transcript[index];
                      final isCurrentTranscript = index ==
                          _currentTranscriptIndex;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isCurrentTranscript
                              ? Colors.blue.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Timestamp
                            SizedBox(
                              width: 50,
                              child: Text(
                                '${(item['time'] ~/ 60).toString().padLeft(
                                    2, '0')}:${(item['time'] % 60)
                                    .toString()
                                    .padLeft(2, '0')}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Transcript text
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
              ],
            ),
          );
        },
      ),
    );
  }
}
