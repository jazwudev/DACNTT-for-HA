import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

class PDFGenerator {
  static Future<void> generateExercisePDF({
    required BuildContext context,
    required Map<String, dynamic> exercise,
    required Map<int, dynamic> userAnswers,
    required Function(String) onError, // Callback for error handling
  }) async {
    final pdf = pw.Document();

    pw.Font? ttf;
    try {
      final fontData = await rootBundle.load('assets/fonts/FZ Poppins-Bold.ttf');
      ttf = pw.Font.ttf(fontData);
    } catch (e) {
      if (kDebugMode) {
        print('Font loading error: $e');
      }
    }

    try {
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => [
            _generatePDFHeader(exercise, ttf),
            _generatePDFContent(exercise, userAnswers, ttf),
            _generatePDFSummary(exercise, userAnswers, ttf),
          ],
        ),
      );

      await _savePDF(pdf, onError: onError); // Pass the error callback
    } catch (e) {
      onError('Failed to generate PDF: $e'); // Use the callback to handle errors
    }
  }


  static pw.Widget _generatePDFHeader(
    Map<String, dynamic> exercise, 
    pw.Font? ttf
  ) {
    return pw.Header(
      level: 0,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            exercise['instructions'] ?? 'Grammar Exercise',
            style: pw.TextStyle(
              font: ttf,
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            'Exercise Type: ${_capitalizeFirstLetter(exercise['type'].toString())}',
            style: pw.TextStyle(
              font: ttf,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

static pw.Widget _generateOrderingPDFContent(
    Map<String, dynamic> exercise,
    Map<int, dynamic> userAnswers,
    pw.Font? ttf) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'Sentence Ordering Exercise',
        style: pw.TextStyle(
          font: ttf,
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),
      ...exercise['questions'].map((question) {
        final userAnswer = userAnswers[question['id']];
        final correctOrder = question['correct_order'] as List<dynamic>?;
        final sentences = question['sentences'] as List<dynamic>?;

        List<dynamic>? userOrder = userAnswer?['order'] as List<dynamic>?;

        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Original Sentences:',
              style: pw.TextStyle(
                font: ttf,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 5),
            if (sentences != null && sentences.isNotEmpty)
              ...sentences.asMap().entries.map((entry) {
                return pw.Text(
                  '${entry.key + 1}. ${entry.value}',
                  style: pw.TextStyle(font: ttf),
                );
              })
            else
              pw.Text('Sentences data missing or invalid.',
                  style: pw.TextStyle(font: ttf, color: PdfColors.red)),
            pw.SizedBox(height: 10),
            pw.Text(
              'Your Order:',
              style: pw.TextStyle(
                font: ttf,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 5),
            if (userOrder != null && userOrder.isNotEmpty && sentences != null && sentences.isNotEmpty)
              ...userOrder.asMap().entries.map((entry) {
                final isCorrect = entry.value is int && correctOrder != null && entry.key < correctOrder.length && entry.value == correctOrder[entry.key]; // Check if correctOrder exists and index is valid
                return pw.Row(
                  children: [
                    pw.Text('${entry.key + 1}. ', style: pw.TextStyle(font: ttf)),
                    pw.Text(
                      entry.value is int && entry.value > 0 && entry.value <= sentences.length
                          ? sentences[entry.value - 1]
                          : 'Invalid Order',
                      style: pw.TextStyle(
                        font: ttf,
                        color: isCorrect ? PdfColors.green : PdfColors.red,
                      ),
                    ),
                  ],
                );
              })
            else
              pw.Text('Not answered or invalid user order.',
                  style: pw.TextStyle(font: ttf, color: PdfColors.grey)),
            pw.SizedBox(height: 10),
            pw.Text(
              'Correct Order:',
              style: pw.TextStyle(
                font: ttf,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 5),
            if (correctOrder != null && correctOrder.isNotEmpty && sentences != null && sentences.isNotEmpty)
              ...correctOrder.asMap().entries.map((entry) {
                final sentenceIndex = entry.value is int && entry.value > 0 && entry.value <= sentences.length ? entry.value - 1 : null;
                final sentenceToShow = sentenceIndex != null ? sentences[sentenceIndex] : 'Invalid Order';
                return pw.Text(
                  '${entry.key + 1}. $sentenceToShow',
                  style: pw.TextStyle(
                    font: ttf,
                    color: PdfColors.green,
                  ),
                );
              })
            else
              pw.Text('Correct order data missing or invalid.',
                  style: pw.TextStyle(font: ttf, color: PdfColors.red)),
            pw.SizedBox(height: 20),
          ],
        );
      }).toList(),
    ],
  );
}

  static pw.Widget _generatePDFContent(
    Map<String, dynamic> exercise, 
    Map<int, dynamic> userAnswers,
    pw.Font? ttf
  ) {
    try {
      switch (exercise['type']) {
        case 'matching':
          return _generateMatchingPDFContent(exercise, ttf);
        case 'multiple_choice':
          return _generateMultipleChoicePDFContent(exercise, userAnswers, ttf);
        case 'true_false':
          return _generateTrueFalsePDFContent(exercise, userAnswers, ttf);
        case 'gap_fill':
          return _generateGapFillPDFContent(exercise, userAnswers, ttf);
        case 'error_correction':
          return _generateErrorCorrectionPDFContent(exercise, userAnswers, ttf);
         case 'ordering':  // thêm case cho dạng bài tập ordering
        return _generateOrderingPDFContent(exercise, userAnswers, ttf);
        default:
          return pw.Text('Unsupported exercise type', 
            style: pw.TextStyle(font: ttf)
          );
      }
    } catch (e) {
      return pw.Text('Error generating content: $e', 
        style: pw.TextStyle(font: ttf, color: PdfColors.red)
      );
    }
  }

  static String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

static pw.Widget _generateMatchingPDFContent(
  Map<String, dynamic> exercise, 
  pw.Font? ttf
) {
  final questions = exercise['questions'];
  if (questions == null || questions.isEmpty) {
    return pw.Text(
      'No matching questions available',
      style: pw.TextStyle(font: ttf, color: PdfColors.red),
    );
  }

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'Matching Exercise',
        style: pw.TextStyle(
          font: ttf,
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),
      pw.Table(
        border: pw.TableBorder.all(),
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: PdfColors.grey300),
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  'Part 1',
                  style: pw.TextStyle(
                    font: ttf,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  'Part 2',
                  style: pw.TextStyle(
                    font: ttf,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          ...questions.map<pw.TableRow>((question) {
            return pw.TableRow(
              children: [
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text(question['part1'] ?? 'N/A'),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text(question['part2'] ?? 'N/A'),
                ),
              ],
            );
          }).toList(),
        ],
      ),
    ],
  );
}
static pw.Widget _generateMultipleChoicePDFContent(
    Map<String, dynamic> exercise,
    Map<int, dynamic> userAnswers,
    pw.Font? ttf) {

  final questions = exercise['questions'] as List<dynamic>?;

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'Multiple Choice Exercise',
        style: pw.TextStyle(
          font: ttf,
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),
      if (questions != null)
        ...questions.map((question) {
          final questionData = question as Map<String, dynamic>?;
          if (questionData == null) {
            return pw.Text("Invalid question data", style: pw.TextStyle(font: ttf, color: PdfColors.red));
          }

          final questionId = questionData['id'];
          final userAnswer = userAnswers[questionId];
          final sentence = questionData['sentence'] as String?;
          final answer = questionData['answer'] as String?;

          List<String> options = [];
          if (sentence != null) {
            options = sentence.split(' / ').map((option) => option.trim()).toList();
          }
          int? correctAnswerIndex;
          if (answer != null && options.isNotEmpty) {
            correctAnswerIndex = options.indexOf(answer);
            if (correctAnswerIndex == -1) {
              if (kDebugMode) {
                print("Warning: Correct answer '$answer' not found in options: $options");
              }
              correctAnswerIndex = null;
            }
          }

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                sentence ?? "No question text",
                style: pw.TextStyle(font: ttf, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 5),

              if (options.isNotEmpty)
                ...options.asMap().entries.map((entry) {
                  final isSelected = userAnswer == entry.key + 1;
                  final isCorrect = correctAnswerIndex != null && correctAnswerIndex == entry.key;
                  return pw.Row(
                    children: [
                      pw.Text('${entry.key + 1}. ', style: pw.TextStyle(font: ttf)),
                      pw.Text(
                        entry.value,
                        style: pw.TextStyle(
                          font: ttf,
                          color: isSelected ? (isCorrect ? PdfColors.green : PdfColors.red) : PdfColors.black,
                        ),
                      ),
                    ],
                  );
                })
              else
                pw.Text('Options data missing or invalid.', style: pw.TextStyle(font: ttf, color: PdfColors.red)),
              pw.SizedBox(height: 10),
            ],
          );
        })
      else
        pw.Text("No questions found", style: pw.TextStyle(font: ttf, color: PdfColors.red)),
    ],
  );
}
  static pw.Widget _generateTrueFalsePDFContent(
  Map<String, dynamic> exercise, 
  Map<int, dynamic> userAnswers,
  pw.Font? ttf
) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'True/False Exercise',
        style: pw.TextStyle(
          font: ttf,
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),
      ...exercise['questions'].map((question) {
        final userAnswer = userAnswers[question['id']];
        final isCorrect = userAnswer == question['correct_answer'];

        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              question['statement'] ?? 'N/A',
              style: pw.TextStyle(
                font: ttf,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Row(
              children: [
                pw.Text(
                  'Your Answer: ${userAnswer != null ? (userAnswer ? 'True' : 'False') : 'Not answered'}',
                  style: pw.TextStyle(
                    color: isCorrect ? PdfColors.green : PdfColors.red,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 10),
          ],
        );
      }).toList(),
    ],
  );
}
  static pw.Widget _generateGapFillPDFContent(
  Map<String, dynamic> exercise, 
  Map<int, dynamic> userAnswers,
  pw.Font? ttf
) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'Gap Fill Exercise',
        style: pw.TextStyle(
          font: ttf,
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),
      ...exercise['questions'].map((question) {
        final userAnswer = userAnswers[question['id']];
        final isCorrect = userAnswer == question['correct_answer'];

        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              question['sentence'] ?? 'N/A',
              style: pw.TextStyle(
                font: ttf,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'Your Answer: ${userAnswer ?? 'Not answered'}',
              style: pw.TextStyle(
                color: isCorrect ? PdfColors.green : PdfColors.red,
              ),
            ),
            pw.SizedBox(height: 10),
          ],
        );
      }).toList(),
    ],
  );
}
  static pw.Widget _generateErrorCorrectionPDFContent(
  Map<String, dynamic> exercise, 
  Map<int, dynamic> userAnswers,
  pw.Font? ttf
) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'Error Correction Exercise',
        style: pw.TextStyle(
          font: ttf,
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 10),
      ...exercise['questions'].map((question) {
        final userAnswer = userAnswers[question['id']];
        final originalSentence = question['sentence'] ?? 'N/A';
        final userCorrection = userAnswer?['correction'] ?? 'No correction';

        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Original: $originalSentence',
              style: pw.TextStyle(
                font: ttf,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'Your Correction: $userCorrection',
              style: const pw.TextStyle(
                color: PdfColors.blue,
              ),
            ),
            pw.SizedBox(height: 10),
          ],
        );
      }).toList(),
    ],
  );
}
  static pw.Widget _generatePDFSummary(
    Map<String, dynamic> exercise, 
    Map<int, dynamic> userAnswers,
    pw.Font? ttf
  ) {
    try {
      final totalQuestions = exercise['questions']?.length ?? 0;
      final correctAnswers = _calculateCorrectAnswers(exercise, userAnswers);
      final percentage = totalQuestions > 0 
        ? (correctAnswers / totalQuestions * 100).toStringAsFixed(1) 
        : '0';

      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Exercise Summary',
            style: pw.TextStyle(
              font: ttf,
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Total Questions: $totalQuestions',
            style: pw.TextStyle(font: ttf),
          ),
          pw.Text(
            'Correct Answers: $correctAnswers',
            style: pw.TextStyle(font: ttf),
          ),
          pw.Text(
            'Percentage: $percentage%',
            style: pw.TextStyle(
              font: ttf,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      );
    } catch (e) {
      return pw.Text('Error generating summary: $e', 
        style: pw.TextStyle(font: ttf, color: PdfColors.red)
      );
    }
  }

  static int _calculateCorrectAnswers(
    Map<String, dynamic> exercise, 
    Map<int, dynamic> userAnswers
  ) {
    try {
      int correctCount = 0;
      final questions = exercise['questions'] ?? [];

      for (var question in questions) {
        final userAnswer = userAnswers[question['id']];
        bool isCorrect = _checkAnswerCorrectness(exercise['type'], question, userAnswer);
        if (isCorrect) correctCount++;
      }

      return correctCount;
    } catch (e) {
      if (kDebugMode) {
        print('Error calculating correct answers: $e');
      }
      return 0;
    }
  }

static bool _checkAnswerCorrectness(
  String exerciseType, 
  dynamic question, 
  dynamic userAnswer
) {
  switch (exerciseType) {
    case 'multiple_choice':
    case 'true_false':
    case 'gap_fill':
      // Ensure userAnswer and correct_answer are valid strings
      final correctAnswer = question['correct_answer']?.toString().toLowerCase().trim();
      final userAnswerStr = userAnswer?.toString().toLowerCase().trim();
      return userAnswerStr == correctAnswer;
    
    case 'matching':
      if (userAnswer == null || question['correct_matches'] == null) return false;
      try {
        final userMatches = Map<String, String>.from(userAnswer);
        final correctMatches = Map<String, String>.from(question['correct_matches']);
        return userMatches.toString() == correctMatches.toString();
      } catch (e) {
        if (kDebugMode) {
          print('Error checking matching answer: $e');
        }
        return false;
      }
    
    case 'error_correction':
      if (userAnswer == null || question['correct_form'] == null) return false;
      try {
        final userCorrection = userAnswer['correction']?.toString().toLowerCase().trim();
        final correctForm = question['correct_form']?.toString().toLowerCase().trim();
        return userCorrection == correctForm;
      } catch (e) {
        if (kDebugMode) {
          print('Error checking error correction answer: $e');
        }
        return false;
      }
    
    case 'ordering':
      if (userAnswer == null || 
          !userAnswer.containsKey('order') || 
          question['correct_order'] == null) {
        return false;
      }
      try {
        final List<dynamic> userOrder = userAnswer['order'];
        final List<dynamic> correctOrder = question['correct_order'];
        
        if (userOrder.length != correctOrder.length) return false;
        
        for (int i = 0; i < userOrder.length; i++) {
          if (userOrder[i] != correctOrder[i]) return false;
        }
        return true;
      } catch (e) {
        if (kDebugMode) {
          print('Error checking ordering answer: $e');
        }
        return false;
      }
    
    default:
      return false;
  }
}

  static Future<void> _savePDF(
    pw.Document pdf, {
    required Function(String) onError,
  }) async {
    try {
      final bytes = await pdf.save();

      if (kIsWeb) {
        await Printing.sharePdf(
          bytes: bytes,
          filename: 'exercise_result.pdf',
        );
      } else {
        final output = Platform.isIOS
            ? await getApplicationDocumentsDirectory()
            : await getDownloadsDirectory();

        final file = File("${output?.path}/exercise_result.pdf");
        await file.writeAsBytes(bytes);
        await OpenFile.open(file.path);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving PDF: $e');
      }
      onError('Failed to save PDF: $e');
    }
  }
}