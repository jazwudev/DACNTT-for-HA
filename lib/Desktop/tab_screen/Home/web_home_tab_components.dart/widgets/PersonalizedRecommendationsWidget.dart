import 'package:flutter/material.dart';
<<<<<<< Updated upstream
<<<<<<< Updated upstream
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
=======
import 'package:my_project/Api/PersonalizedService.dart';
>>>>>>> Stashed changes
=======
import 'package:my_project/Api/PersonalizedService.dart';
>>>>>>> Stashed changes

class PersonalizedRecommendationsWidget extends StatelessWidget {
  final List<dynamic> recommendations;
  final String userId;
  final Map<String, dynamic>? userData;

  const PersonalizedRecommendationsWidget({
    super.key,
    required this.recommendations,
    required this.userId,
    required this.userData
  });

  Widget _buildRecommendationCard(Map<String, dynamic> lesson) {
    final lessonType = lesson['type'] as String?;

    return Card(
<<<<<<< Updated upstream
<<<<<<< Updated upstream
      color: Colors.white,
=======
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
<<<<<<< Updated upstream
        borderRadius: BorderRadius.circular(20),
        onTap: () {},
        splashColor: Colors.blue.withOpacity(0.1),
        highlightColor: Colors.blue.withOpacity(0.05),
=======
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          debugPrint('Tapped on: ${lesson['title']}');
        },
>>>>>>> Stashed changes
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1c49ff),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
<<<<<<< Updated upstream
<<<<<<< Updated upstream
                      _getIconForLessonType(lesson['type']),
                      size: 25,
                      color: Colors.white,
=======
=======
>>>>>>> Stashed changes
                      _getIconForLessonType(lessonType),
                      size: 32,
                      color: Colors.blue[700],
>>>>>>> Stashed changes
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Phần Tiêu đề và Mô tả
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson['title'] ?? 'Chưa có tiêu đề',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          lesson['description'] ?? 'Không có mô tả.',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
<<<<<<< Updated upstream
<<<<<<< Updated upstream
              const SizedBox(height: 16),
              // Badge hiển thị loại bài học (nếu có)
              if (lesson['type'] != null) ...[
=======
=======
>>>>>>> Stashed changes
              if (lessonType != null) ...[
                const SizedBox(height: 12),
>>>>>>> Stashed changes
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.blue[100]!,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getIconForLessonType(lessonType),
                        size: 16,
                        color: Colors.blue[700],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lessonType,
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForLessonType(String? type) {
<<<<<<< Updated upstream
    if (type == null) return FontAwesomeIcons.graduationCap;
=======
    if (type == null) return Icons.school;
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes

    switch (type.toLowerCase()) {
      case 'reading':
        return Icons.menu_book;
      case 'listening':
        return Icons.headphones;
      case 'writing':
        return Icons.edit;
      case 'speaking':
        return Icons.mic;
      case 'grammar':
        return Icons.format_quote;
      case 'vocabulary':
        return Icons.translate;
      default:
        return Icons.school;
    }
  }

  Future<void> _updateUserProfile(BuildContext context) async {
    try {
      final updatedProfile = await PersonalizedService().updateUserProfile(
        userId: userId,
        displayName: userData?['displayName'],
        level: 'Intermediate',
        learningGoals: ['Improve Speaking', 'Learn New Vocabulary'],
        preferredTopics: ['Technology', 'Science'],
        preferredLearningStyle: 'Visual',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile updated successfully: $updatedProfile'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              color: Colors.grey[400],
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'Chưa có gợi ý nào',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hãy hoàn thành thêm bài học để nhận gợi ý',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _updateUserProfile(context),
              child: const Text('Cập nhật hồ sơ'),
            ),
          ],
        ),
      );
    }

<<<<<<< Updated upstream
    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 250,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: recommendations.length,
          itemBuilder: (context, index) {
            return _buildRecommendationCard(
              recommendations[index],
            );
          },
        );
=======
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recommendations.length,
      itemBuilder: (context, index) {
        final recommendation = recommendations[index] as Map<String, dynamic>?;
        if (recommendation == null) {
          return const SizedBox.shrink();
        }
        return _buildRecommendationCard(recommendation);
<<<<<<< Updated upstream
>>>>>>> Stashed changes
=======
>>>>>>> Stashed changes
      },
    );
  }
}
