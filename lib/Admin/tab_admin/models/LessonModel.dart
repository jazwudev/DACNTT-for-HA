class Lesson {
  final String id;
  final String title;
  final String? subtitle;
  final String? category;
  final String? skill;
  final String status;
  final String? topic;
  final LessonContent content;
  final Map<String, dynamic>? listeningExercise;
  final Map<String, dynamic>? readingExercise;
  final Map<String, dynamic>? speakingExercise;
  final Map<String, dynamic>? writingExercise;
  final Map<String, dynamic>? grammarExercise;
  final String level;
  final String transcript;

  Lesson({
    required this.id,
    required this.title,
    this.subtitle,
    this.category,
    this.skill,
    required this.status,
    this.topic,
    required this.content,
    this.listeningExercise,
    this.readingExercise,
    this.speakingExercise,
    this.writingExercise,
    this.grammarExercise,
    required this.level,
    required this.transcript,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'category': category,
      'skill': skill,
      'status': status,
      'topic': topic,
      'content': content.toMap(),
      'listeningExercise': listeningExercise,
      'readingExercise': readingExercise,
      'speakingExercise': speakingExercise,
      'writingExercise': writingExercise,
      'grammarExercise': grammarExercise,
      'level': level,
      'transcript': transcript,
    };
  }

  Lesson copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? category,
    String? skill,
    String? status,
    String? topic,
    LessonContent? content,
    Map<String, dynamic>? listeningExercise,
    Map<String, dynamic>? readingExercise,
    Map<String, dynamic>? speakingExercise,
    Map<String, dynamic>? writingExercise,
    Map<String, dynamic>? grammarExercise,
    String? level,
    String? transcript,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      skill: skill ?? this.skill,
      status: status ?? this.status,
      topic: topic ?? this.topic,
      content: content ?? this.content,
      listeningExercise: listeningExercise ?? this.listeningExercise,
      readingExercise: readingExercise ?? this.readingExercise,
      speakingExercise: speakingExercise ?? this.speakingExercise,
      writingExercise: writingExercise ?? this.writingExercise,
      grammarExercise: grammarExercise ?? this.grammarExercise,
      level: level ?? this.level,
      transcript: transcript ?? this.transcript,
    );
  }

  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'],
      category: map['category'],
      skill: map['skill'],
      status: map['status'] ?? '',
      topic: map['topic'],
      content: map['content'] is Map 
          ? LessonContent.fromMap(map['content']) 
          : LessonContent.empty(),
      listeningExercise: map['listeningExercise'],
      readingExercise: map['readingExercise'],
      speakingExercise: map['speakingExercise'],
      writingExercise: map['writingExercise'],
      grammarExercise: map['grammarExercise'],
      level: map['level'] ?? '',
      transcript: map['transcript'] ?? '',
    );
  }

  factory Lesson.empty() {
    return Lesson(
      id: '',
      title: '',
      status: 'draft',
      content: LessonContent.empty(),
      level: '',
      transcript: '',
    );
  }
}

class LessonContent {
  final String video;
  final Map<String, dynamic> exercises;
  final List<String> images;
  final List<String> errors;
  final String? type;

  LessonContent({
    this.video = '',
    this.exercises = const {},
    this.images = const [],
    this.errors = const [],
    this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'video': video,
      'exercises': exercises,
      'images': images,
      'errors': errors,
      'type': type,
    };
  }

  factory LessonContent.fromMap(Map<String, dynamic> map) {
    return LessonContent(
      video: map['video'] ?? '',
      exercises: map['exercises'] is Map 
          ? Map<String, dynamic>.from(map['exercises']) 
          : {},
      images: map['images'] is List 
          ? List<String>.from(map['images']) 
          : [],
      errors: map['errors'] is List 
          ? List<String>.from(map['errors']) 
          : [],
      type: map['type'],
    );
  }

  factory LessonContent.empty() {
    return LessonContent(
      video: '',
      exercises: {},
      images: [],
      errors: [],
    );
  }

  LessonContent addExercise(String key, dynamic value) {
    return LessonContent(
      video: video,
      exercises: {...exercises, key: value},
      images: images,
      errors: errors,
      type: type,
    );
  }

  LessonContent updateExercises(Map<String, dynamic> newExercises) {
    return LessonContent(
      video: video,
      exercises: newExercises,
      images: images,
      errors: errors,
      type: type,
    );
  }
}