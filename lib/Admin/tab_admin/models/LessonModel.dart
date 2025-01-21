class Lesson {
  final String id; // Thêm trường id
  final String title;
  final String? skill;
  final String status;
  final LessonContent content;
  final Map<String, dynamic>? listeningExercise;
  final Map<String, dynamic>? readingExercise;
  final Map<String, dynamic>? speakingExercise;
  final Map<String, dynamic>? writingExercise;
  final Map<String, dynamic>? grammarExercise;

  Lesson({
    required this.id,
    required this.title,
    this.skill,
    required this.status,
    required this.content,
    this.listeningExercise,
    this.readingExercise,
    this.speakingExercise,
    this.writingExercise,
    this.grammarExercise,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'skill': skill,
      'status': status,
      'content': content.toMap(),
      'listeningExercise': listeningExercise,
      'readingExercise': readingExercise,
      'speakingExercise': speakingExercise,
      'writingExercise': writingExercise,
      'grammarExercise': grammarExercise,
    };
  }

  Lesson copyWith({
    String? id,
    String? title,
    String? skill,
    String? status,
    LessonContent? content,
    Map<String, dynamic>? listeningExercise,
    Map<String, dynamic>? readingExercise,
    Map<String, dynamic>? speakingExercise,
    Map<String, dynamic>? writingExercise,
    Map<String, dynamic>? grammarExercise,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      skill: skill ?? this.skill,
      status: status ?? this.status,
      content: content ?? this.content,
      listeningExercise: listeningExercise ?? this.listeningExercise,
      readingExercise: readingExercise ?? this.readingExercise,
      speakingExercise: speakingExercise ?? this.speakingExercise,
      writingExercise: writingExercise ?? this.writingExercise,
      grammarExercise: grammarExercise ?? this.grammarExercise,
    );
  }

  // Thêm phương thức fromMap nếu cần
  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      id: map['id'], // Đọc id từ map
      title: map['title'],
      skill: map['skill'],
      status: map['status'],
      content: LessonContent.fromMap(map['content']),
      listeningExercise: map['listeningExercise'],
      readingExercise: map['readingExercise'],
      speakingExercise: map['speakingExercise'],
      writingExercise: map['writingExercise'],
      grammarExercise: map['grammarExercise'],
    );
  }
}

class LessonContent {
  final String video;
  final List<String> exercises;
  final List<String> images;
  final List<String> errors;

  LessonContent({
    required this.video,
    required this.exercises,
    required this.images,
    required this.errors,
  });

  Map<String, dynamic> toMap() {
    return {
      'video': video,
      'exercises': exercises,
      'images': images,
      'errors': errors,
    };
  }

  factory LessonContent.fromMap(Map<String, dynamic> map) {
    return LessonContent(
      video: map['video'],
      exercises: List<String>.from(map['exercises']),
      images: List<String>.from(map['images']),
      errors: List<String>.from(map['errors']),
    );
  }
}