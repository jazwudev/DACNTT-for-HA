class Course {
  final String id;
  final int createdAt;
  final String description;
  final String duration;
  final List<Lesson> lessons;
  final String level;
  final String price;
  final String title;
  final int updatedAt;
  final String? language;
  final String? status;
  final String? instructor;
  final int? enrolledStudents;
  final String? category;

  Course({
    required this.id,
    required this.createdAt,
    required this.description,
    required this.duration,
    required this.lessons,
    required this.level,
    required this.price,
    required this.title,
    required this.updatedAt,
    this.language,
    this.status,
    this.instructor,
    this.enrolledStudents,
    this.category,
  });

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] ?? '',
      createdAt: int.tryParse(map['createdAt'].toString()) ?? DateTime.now().millisecondsSinceEpoch,
      description: map['description'] ?? 'Không có mô tả',
      duration: map['duration'] ?? 'Không có thời lượng',
      lessons: (map['lessons'] as List<dynamic>?)?.map((lesson) {
            return Lesson.fromMap(lesson);
          }).toList() ??
          [],
      level: map['level'] ?? 'Không có cấp độ',
      price: map['price'] ?? 'Không có giá',
      title: map['title'] ?? 'Không có tiêu đề',
      updatedAt: int.tryParse(map['updatedAt'].toString()) ?? DateTime.now().millisecondsSinceEpoch,
      language: map['language'],
      status: map['status'],
      instructor: map['instructor'],
      enrolledStudents: map['enrolledStudents'],
      category: map['category'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'createdAt': createdAt,
      'description': description,
      'duration': duration,
      'lessons': lessons.map((lesson) => lesson.toMap()).toList(),
      'level': level,
      'price': price,
      'title': title,
      'updatedAt': updatedAt,
      'language': language,
      'status': status,
      'instructor': instructor,
      'enrolledStudents': enrolledStudents,
      'category': category,
    };
  }
}

class Lesson {
  final String lessonId;
  final String title;

  Lesson({
    required this.lessonId,
    required this.title,
  });

  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      lessonId: map['lessonId'] ?? '',
      title: map['title'] ?? 'Không có tiêu đề',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lessonId': lessonId,
      'title': title,
    };
  }
}