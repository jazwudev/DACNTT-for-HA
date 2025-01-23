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
        exercises: {'questions': _extractExercises(entry.value)},  
        images: [],
        errors: [],
      ),
      readingExercise: {
        'id': entry.key.toString(),
        'content': entry.value['content'] ?? '',
        'questions': entry.value['questions'] ?? [],
        'source': entry.value['source'] ?? 'Không rõ nguồn',
      }, level: '', transcript: '',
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
        exercises: {'sample_sentences': List<String>.from(data['sample_sentences'] ?? [])},
        images: [],
        errors: [],
      ),
      speakingExercise: data, level: '', transcript: '',
    );
  }).toList();
}

List<Lesson> createLessonsFromWriting(Map<String, dynamic> writingData) {
  final List<Lesson> lessons = [];

  final writingTypes = {
    'academic_writing': 'academic_writing',
    'creative_writing': 'creative_writing',
    'personal_writing': 'personal_writing',
  };

  writingTypes.forEach((key, type) {
    if (writingData[key] != null) {
      for (var data in writingData[key]) {
        lessons.add(_createLessonFromWriting(data, type));
      }
    }
  });

  return lessons;
}

Lesson _createLessonFromWriting(Map<String, dynamic> writingData, String type) {
  return Lesson(
    id: writingData['id']?.toString() ?? writingData['topic']?.toString() ?? 'No ID',
    title: writingData['topic'] ?? 'No Topic',
    category: type,
    skill: 'Writing',
    status: 'Chưa kiểm tra',
    content: LessonContent(
      video: '',
      exercises: {'topic': writingData['topic'] ?? 'No Topic'},
      images: [],
      errors: [],
    ),
    writingExercise: {
      ...writingData,
      'type': type,
    }, level: '', transcript: '',
  );
}

List<Lesson> createLessonsFromListening(List<Map<String, dynamic>> listeningData) {
  return listeningData.map((data) {
    Map<String, dynamic> exercises = {};
    Map<String, dynamic> answers = {};

    // Kiểm tra và gán exercises
    if (data['exercises'] is Map) {
      exercises = Map<String, dynamic>.from(data['exercises']);
    }

    // Kiểm tra và gán answers
    if (data['answers'] is Map) {
      answers = Map<String, dynamic>.from(data['answers']);
    }

    return Lesson(
      id: data['id']?.toString() ?? 'No ID',
      title: data['title']?.toString() ?? 'No Title',
      level: data['level']?.toString() ?? 'No Level',
      transcript: data['transcript']?.toString() ?? 'No Transcript',
      skill: 'Listening',
      status: 'Chưa kiểm tra',
      content: LessonContent(
        video: data['audio_url'] ?? '',
        exercises: exercises,
        images: [],
        errors: [],
      ),
      listeningExercise: {
        'id': data['id']?.toString(),
        'audio_url': data['audio_url'],
        'answers': answers,
        'exercises': exercises,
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
        exercises: {'questions': _extractGrammarExercises(data)},
        images: [],
        errors: [],
      ),
      grammarExercise: data, level: '', transcript: '',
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