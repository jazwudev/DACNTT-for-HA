const firebase = require('../services/firebaseService');

// Get all quizzes
exports.getQuizzes = async (req, res) => {
  try {
    const quizSnapshot = await firebase.db.collection('quizzes').get();
    const quizzes = quizSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));
    res.status(200).json(quizzes);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch quizzes', details: error.message });
  }
};

// Get quiz details
exports.getQuizById = async (req, res) => {
  const { quizId } = req.params;
  try {
    const quizRef = firebase.db.collection('quizzes').doc(quizId);
    const quizDoc = await quizRef.get();

    if (!quizDoc.exists) {
      return res.status(404).json({ error: 'Quiz not found' });
    }

    res.status(200).json({ id: quizDoc.id, ...quizDoc.data() });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch quiz details', details: error.message });
  }
};

// Submit quiz results
exports.submitQuiz = async (req, res) => {
  const { quizId } = req.params;
  const { userAnswers } = req.body; // Expected: { questionId: answerId }
  const userId = req.user.uid;

  try {
    const quizRef = firebase.db.collection('quizzes').doc(quizId);
    const quizDoc = await quizRef.get();

    if (!quizDoc.exists) {
      return res.status(404).json({ error: 'Quiz not found' });
    }

    const quiz = quizDoc.data();
    let score = 0;

    quiz.questions.forEach((question) => {
      if (userAnswers[question.id] === question.correctAnswer) {
        score += question.points || 1;
      }
    });

    await firebase.db.collection('quizResults').add({
      userId,
      quizId,
      score,
      submittedAt: new Date(),
    });

    res.status(200).json({ message: 'Quiz submitted successfully', score });
  } catch (error) {
    res.status(500).json({ error: 'Failed to submit quiz results', details: error.message });
  }
};
