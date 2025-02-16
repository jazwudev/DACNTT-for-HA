import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LearningHistoryWidget extends StatefulWidget {
  final List<Map<String, dynamic>> learningHistory;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  const LearningHistoryWidget({
    super.key,
    required this.learningHistory,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  LearningHistoryWidgetState createState() => LearningHistoryWidgetState();
}

class LearningHistoryWidgetState extends State<LearningHistoryWidget> {
  bool _isNewestFirst = true;

  DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is int) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else if (timestamp is String) {
      return DateTime.parse(timestamp);
    } else {
      return DateTime.now();
    }
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    final dt = _parseTimestamp(item['timestamp']);
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _getIconForLessonType(item['lessonType']),
                      size: 18,
                      color: const Color(0xFF1c49ff),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Kĩ năng: ${item['lessonType']}",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Bài học: ${item['lessonId']}",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      FontAwesomeIcons.solidStar,
                      '${item['score']}',
                      'Điểm số',
                      Colors.yellow,
                    ),
                    _buildStatItem(
                      FontAwesomeIcons.solidClock,
                      '${item['duration']}s',
                      'Thời gian',
                      const Color(0xFF1c49ff),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        FontAwesomeIcons.solidCalendar,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${dt.day}/${dt.month}/${dt.year}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(
                        FontAwesomeIcons.solidClock,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  IconData _getIconForLessonType(String type) {
    switch (type.toLowerCase()) {
      case 'reading':
        return FontAwesomeIcons.book;
      case 'listening':
        return FontAwesomeIcons.headphones;
      case 'writing':
        return FontAwesomeIcons.pen;
      case 'speaking':
        return FontAwesomeIcons.microphone;
      default:
        return FontAwesomeIcons.graduationCap;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                FontAwesomeIcons.handSparkles,
                size: 48,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 12),
              Text(
                'Chưa có lịch sử học tập',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hãy hoàn thành thêm bài học để tạo lịch sử',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortingControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Text(
            "Sắp xếp: ",
            style: TextStyle(fontSize: 12),
          ),
          DropdownButton<bool>(
            dropdownColor: Colors.white,
            value: _isNewestFirst,
            items: const [
              DropdownMenuItem(
                value: true,
                child: Text(
                  "Mới nhất trước",
                  style: TextStyle(fontSize: 12),
                ),
              ),
              DropdownMenuItem(
                value: false,
                child: Text(
                  "Cũ nhất trước",
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _isNewestFirst = value!;
              });
            },
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getSortedHistory() {
    List<Map<String, dynamic>> sortedHistory = List.from(widget.learningHistory);
    sortedHistory.sort((a, b) {
      DateTime dateA = _parseTimestamp(a['timestamp']);
      DateTime dateB = _parseTimestamp(b['timestamp']);
      return _isNewestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });
    return sortedHistory;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.learningHistory.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (widget.learningHistory.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSortingControls(),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              itemCount: widget.learningHistory.length,
              itemBuilder: (context, index) {
                final items = _getSortedHistory();
                return _buildHistoryCard(items[index]);
              },
            ),
          ],
        ),
      ),
    );
  }
}