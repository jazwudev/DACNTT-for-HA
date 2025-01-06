const { admin, database } = require('../../services/firebaseService');

class TestController {
    static async getTests(req, res) {
        try {
            const snapshot = await database.ref("tests").once("value");
            const tests = snapshot.val();
            res.status(200).json(tests);
          } catch (error) {
            res.status(500).json({ error: "Lỗi khi lấy danh sách bài kiểm tra" });
          }
    }

    static async getTestQuestion(req, res) {
      const testId = req.params.testId;
      const snapshot = await database
        .ref("questions")
        .orderByChild("testId")
        .equalTo(testId)
        .once("value");
    
      const questions = snapshot.val();
    
      if (!questions || Object.keys(questions).length === 0) {
        return res.status(404).json({ error: "Không tìm thấy câu hỏi cho bài kiểm tra này" });
      }
    
      res.status(200).json(questions);
    }

    static async submitTest(req, res) {
      try {
        const testId = req.params.testId;
        const { userId, answers } = req.body;

        if (!testId || !userId || !answers || !Array.isArray(answers)) {
          return res.status(400).json({ error: "Dữ liệu đầu vào không hợp lệ" });
        }

        const questionsSnapshot = await database
          .ref("questions")
          .orderByChild("testId")
          .equalTo(testId)
          .once("value");
        const questions = questionsSnapshot.val();

        if (!questions) {
          return res.status(404).json({ error: "Không tìm thấy câu hỏi cho bài kiểm tra này" });
        }

        let score = 0;
        Object.values(questions).forEach((question, index) => {
          if (question.correctAnswer === answers[index]) {
            score++;
          }
        });

        const resultRef = database.ref("testResults").push();
        await resultRef.set({
          userId,
          testId,
          score,
          totalQuestions: Object.keys(questions).length,
          timestamp: new Date().toISOString(),
        });

        res.status(200).json({ score, totalQuestions: Object.keys(questions).length });
      } catch (error) {
        console.error("Lỗi khi nộp bài kiểm tra:", error);
        res.status(500).json({ error: "Lỗi khi nộp bài kiểm tra" });
      }
    }

    static async getTestResult(req, res) {
        try {
            const userId = req.params.userId;
            const snapshot = await database
              .ref("testResults")
              .orderByChild("userId")
              .equalTo(userId)
              .once("value");
            const results = snapshot.val();
            res.status(200).json(results);
          } catch (error) {
            res.status(500).json({ error: "Lỗi khi lấy kết quả bài kiểm tra" });
          }
    }
}

module.exports = TestController;