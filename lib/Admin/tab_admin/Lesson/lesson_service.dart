import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'lesson_utils.dart';

class LessonService {
  // Phương thức để lấy tất cả các bài học
  Future<List<Lesson>> fetchAllLessons() async {
    final List<Lesson> lessons = [];
    
    final readingData = await ExerciseService.getReadingExercises();
    lessons.addAll(createLessonsFromReading(readingData));

    final speakingData = await ExerciseService().getSpeakingExercises();
    lessons.addAll(createLessonsFromSpeaking(speakingData));

    final writingData = await ExerciseService().getWritingTopics();
    lessons.addAll(createLessonsFromWriting(writingData));

    final listeningData = await ExerciseService().getListeningExercises();
    lessons.addAll(createLessonsFromListening(listeningData));

    final grammarData = await ExerciseService().getGrammarExercises();
    lessons.addAll(createLessonsFromGrammar(grammarData));

    return lessons;
  }

}