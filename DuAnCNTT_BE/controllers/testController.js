const db = require('../services/firebaseService');
const admin = require('firebase-admin');
// Get all tests
exports.getTests = async (req, res) => {
  try {
    const testsSnapshot = await db.collection('tests').get();
    const tests = testsSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(tests);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch tests', details: error.message });
  }
};

// Add a new test
exports.addTest = async (req, res) => {
  const { title, questions, level } = req.body;

  try {
    const testRef = await db.collection('tests').add({
      title,
      questions,
      level,
    });

    res.status(201).json({ message: 'Test added', id: testRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add test', details: error.message });
  }
};

// Submit answers for a test and get evaluation
exports.submitTest = async (req, res) => {
  const { userId, testId, answers } = req.body;

  try {
    const testRef = await db.collection('tests').doc(testId).get();
    if (!testRef.exists) {
      return res.status(404).json({ error: 'Test not found' });
    }

    const test = testRef.data();
    let score = 0;
    let feedback = '';
    
    // Calculate score based on answers
    answers.forEach(answer => {
      const question = test.questions.find(q => q.question === answer.question);
      if (question && question.answer === answer.userAnswer) {
        score++;
      }
    });

    // Determine feedback based on score
    if (score === test.questions.length) {
      feedback = 'Excellent! You passed the test.';
    } else if (score > 0) {
      feedback = 'Good job! Keep improving.';
    } else {
      feedback = 'Try again. You can do better!';
    }

    // Save the result
    await db.collection('test_results').add({
      testId,
      userId,
      answers,
      score,
      feedback,
    });

    res.status(200).json({ score, feedback });
  } catch (error) {
    res.status(500).json({ error: 'Failed to submit test', details: error.message });
  }
};
