class Question {
  final String question;
  final List<String> options;
  final String answer;

  Question({
    required this.question,
    required this.options,
    required this.answer,
  });

  static List<Question> parseQuestions(dynamic rawQuestions) {
    if (rawQuestions is! List) return [];
    
    return rawQuestions.map<Question>((item) => Question(
      question: item["question"] ?? "No question available",
      options: _parseOptions(item["options"]),
      answer: item["answer"] ?? "",
    )).toList();
  }

  static List<String> _parseOptions(dynamic rawOptions) {
    if (rawOptions is List) {
      return rawOptions.map((option) => option.toString()).toList();
    }
    return [];
  }
}