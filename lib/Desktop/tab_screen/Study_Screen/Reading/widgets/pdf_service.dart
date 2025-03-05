import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Reading/widgets/reading_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:universal_io/io.dart';
import 'package:printing/printing.dart';

class PdfService {
  Future<void> generateAndDownloadPdf(
    Map<String, dynamic> reading,
    List<Question> questions,
    List<String?> selectedAnswers,
    List<bool> isCorrect,
    int correctCount,
    int incorrectCount,
  ) async {
    final pdf = pw.Document();
    final fontData = await rootBundle.load('assets/fonts/FZ Poppins-Bold.ttf');
    final ttf = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader(reading["title"], ttf),
          _buildContent(reading["content"], ttf),
          _buildQuestionsHeader(ttf),
          ..._buildQuestions(questions, selectedAnswers, isCorrect, ttf),
          _buildResults(questions.length, correctCount, incorrectCount, ttf),
        ],
      ),
    );

    await _downloadPdf(pdf);
  }

  pw.Widget _buildHeader(String? title, pw.Font ttf) {
    return pw.Header(
      level: 0,
      child: pw.Text(
        title ?? "Reading Passage",
        style: pw.TextStyle(
          font: ttf,
          fontSize: 24,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _buildContent(String? content, pw.Font ttf) {
    return pw.Paragraph(
      text: content ?? "No content available",
      style: pw.TextStyle(
        font: ttf,
        fontSize: 16,
      ),
    );
  }

  pw.Widget _buildQuestionsHeader(pw.Font ttf) {
    return pw.Header(
      level: 1,
      child: pw.Text(
        "Questions",
        style: pw.TextStyle(
          font: ttf,
          fontSize: 20,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  List<pw.Widget> _buildQuestions(
    List<Question> questions,
    List<String?> selectedAnswers,
    List<bool> isCorrect,
    pw.Font ttf,
  ) {
    return questions.map((question) {
      int questionIndex = questions.indexOf(question);
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            question.question,
            style: pw.TextStyle(
              font: ttf,
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          ...question.options.map((option) {
            return pw.Text(
              "• $option",
              style: pw.TextStyle(
                font: ttf,
                fontSize: 14,
              ),
            );
          }),
          pw.SizedBox(height: 12),
          pw.Text(
            "Selected Answer: ${selectedAnswers[questionIndex] ?? 'Not answered'}",
            style: pw.TextStyle(
              font: ttf,
              fontSize: 12,
              color: isCorrect[questionIndex] ? PdfColors.green : PdfColors.red,
            ),
          ),
          pw.SizedBox(height: 16),
        ],
      );
    }).toList();
  }

  pw.Widget _buildResults(
    int totalQuestions,
    int correctCount,
    int incorrectCount,
    pw.Font ttf,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Header(
          level: 1,
          child: pw.Text(
            "Test Results",
            style: pw.TextStyle(
              font: ttf,
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Paragraph(
          text: "Total Questions: $totalQuestions",
          style: pw.TextStyle(
            font: ttf,
            fontSize: 14,
          ),
        ),
        pw.Paragraph(
          text: "Correct Answers: $correctCount",
          style: pw.TextStyle(
            font: ttf,
            fontSize: 14,
            color: PdfColors.green,
          ),
        ),
        pw.Paragraph(
          text: "Incorrect Answers: $incorrectCount",
          style: pw.TextStyle(
            font: ttf,
            fontSize: 14,
            color: PdfColors.red,
          ),
        ),
        pw.Paragraph(
          text:
              "Score: ${(correctCount / totalQuestions * 100).toStringAsFixed(2)}%",
          style: pw.TextStyle(
            font: ttf,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Future<void> _downloadPdf(pw.Document pdf) async {
    final bytes = await pdf.save();

    if (kIsWeb) {
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'reading_detail.pdf',
      );
    } else {
      final output = Platform.isIOS
          ? await getApplicationDocumentsDirectory()
          : await getDownloadsDirectory();

      if (output == null) {
        throw Exception('Could not get download directory');
      }

      final file = File("${output.path}/reading_detail.pdf");
      await file.writeAsBytes(bytes);
      await OpenFile.open(file.path);
    }
  }
}
