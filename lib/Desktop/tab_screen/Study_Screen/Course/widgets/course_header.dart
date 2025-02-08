import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CourseHeader extends StatelessWidget {
  final Map<String, dynamic> courseData;

  const CourseHeader({super.key, required this.courseData});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 250.0,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          courseData['title'],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: _buildCourseHeaderImage(courseData),
      ),
      backgroundColor: Colors.deepPurple[400],
    );
  }

  Widget _buildCourseHeaderImage(Map<String, dynamic> courseData) {
    return CachedNetworkImage(
      imageUrl: courseData['imageUrl'] ??
          'https://via.placeholder.com/600x250.png?text=Course+Image',
      fit: BoxFit.cover,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[300],
        child: const Icon(Icons.school, size: 100, color: Colors.white),
      ),
    );
  }
}
