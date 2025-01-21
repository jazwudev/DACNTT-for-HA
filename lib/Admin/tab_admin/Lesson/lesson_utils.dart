import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';

List<Lesson> createLessonsFromReading(Map<String, dynamic> readingData) {
  final List<Lesson> lessons = [];
  for (var entry in readingData.entries) {
    final lesson = Lesson(
      id: entry.key.toString(),
      title: (entry.value['content'].split("\n")[0].trim() ?? 'Bài đọc ${entry.key}').toString(),
      skill: 'Reading',
      status: 'Chưa kiểm tra',
      content: LessonContent(
        video: entry.value['id']?.toString() ?? '',
        exercises: _extractExercises(entry.value),  
        images: [],
        errors: [],
      ),
      readingExercise: {
        'id': entry.key.toString(),
        'content': entry.value['content'] ?? '',
        'questions': entry.value['questions'] ?? [],
        'source': entry.value['source'] ?? 'Không rõ nguồn',
      },
    );
    lessons.add(lesson);
  }
  return lessons;
}

List<Lesson> createLessonsFromSpeaking(List<Map<String, dynamic>> speakingData) {
  return speakingData.map((data) {
    return Lesson(
      id: data['id']?.toString() ?? data['title']?.toString() ?? 'No ID',
      title: data['title'] ?? 'No Title',
      skill: 'Speaking',
      status: 'Chưa kiểm tra',
      content: LessonContent(
        video: '',
        exercises: List<String>.from(data['sample_sentences'] ?? []),
        images: [],
        errors: [],
      ),
      speakingExercise: data,
    );
  }).toList();
}

List<Lesson> createLessonsFromWriting(Map<String, dynamic> writingData) {
  final List<Lesson> lessons = [];
  if (writingData['academic_writing'] != null) {
    for (var data in writingData['academic_writing']) {
      lessons.add(_createLessonFromWriting(data, 'academic'));
    }
  }
  if (writingData['creative_writing'] != null) {
    for (var data in writingData['creative_writing']) {
      lessons.add(_createLessonFromWriting(data, 'creative'));
    }
  }
  if (writingData['personal_writing'] != null) {
    for (var data in writingData['personal_writing']) {
      lessons.add(_createLessonFromWriting(data, 'personal'));
    }
  }
  return lessons;
}

Lesson _createLessonFromWriting(Map<String, dynamic> writingData, String type) {
  return Lesson(
    id: writingData['id']?.toString() ?? writingData['topic']?.toString() ?? 'No ID', // Chuyển đổi id thành String
    title: writingData['topic'] ?? 'No Topic',
    skill: 'Writing',
    status: 'Chưa kiểm tra',
    content: LessonContent(
      video: '',
      exercises: [writingData['topic']],
      images: [],
      errors: [],
    ),
    writingExercise: {
      ...writingData,
      'type': type,
    },
  );
}

List<Lesson> createLessonsFromListening(List<Map<String, dynamic>> listeningData) {
  return listeningData.map((data) {
    return Lesson(
      id: data['id']?.toString() ?? data['audio_url']?.toString() ?? 'No ID', // Chuyển đổi id thành String
      title: data['id']?.toString() ?? 'No Title',
      skill: 'Listening',
      status: 'Chưa kiểm tra',
      content: LessonContent(
        video: data['audio_url'] ?? '',
        exercises: [],
        images: [],
        errors: [],
      ),
      listeningExercise: {
        'id': data['id']?.toString(), // Chuyển đổi id thành String
        'audio_url': data['audio_url'],
      },
    );
  }).toList();
}

List<Lesson> createLessonsFromGrammar(List<Map<String, dynamic>> grammarData) {
  return grammarData.map((data) {
    return Lesson(
      id: data['id']?.toString() ?? data['instructions']?.toString() ?? 'No ID',
      title: data['instructions'] ?? 'Grammar Exercise',
      skill: 'Grammar',
      status: 'Chưa kiểm tra',
      content: LessonContent(
        video: '',
        exercises: _extractGrammarExercises(data),
        images: [],
        errors: [],
      ),
      grammarExercise: data,
    );
  }).toList();
}

List<String> _extractExercises(Map<dynamic, dynamic> readingData) {
  try {
    if (readingData.containsKey('questions')) {
      List<dynamic> questions = readingData['questions'];
      return questions
          .map((q) => q is Map ? q['question']?.toString() ?? '' : '')
          .where((q) => q.isNotEmpty)
          .toList();
    }
  } catch (e) {
    print("Lỗi khi trích xuất câu hỏi: $e");
  }
  return [];
}

List<String> _extractGrammarExercises(Map<String, dynamic> grammarData) {
  try {
    if (grammarData.containsKey('questions')) {
      List<dynamic> questions = grammarData['questions'];
      return questions
          .map((q) => q is Map ? q['sentence']?.toString() ?? q['part1']?.toString() ?? '' : '')
          .where((q) => q.isNotEmpty)
          .toList();
    }
  } catch (e) {
    print("Lỗi khi trích xuất câu hỏi grammar: $e");
  }
  return [];
}