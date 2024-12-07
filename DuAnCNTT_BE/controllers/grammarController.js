const db = require('../services/firebaseService');
const admin = require('firebase-admin');

const getGrammarLessons = async (req, res) => {
    try {
        const snapshot = await db.collection('GrammarLessons').get();
        const lessons = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
        res.status(200).json(lessons);
      } catch (error) {
        res.status(500).send('Error fetching lessons');
      }
}

const getGrammarLessonsById = async (req, res) => {
    try {
        const doc = await db.collection('GrammarLessons').doc(req.params.id).get();
        if (!doc.exists) {
          res.status(404).send('Lesson not found');
        } else {
          res.status(200).json(doc.data());
        }
      } catch (error) {
        res.status(500).send('Error fetching lesson');
      }
}

const addGrammarLesson = async (req, res) => {
  const { id, title, content, exercise, answer } = req.body;

  if (!id || !title || !content || !exercise || !answer) {
    return res.status(400).send('Invalid request: Missing id, title, content, exercise or answer');
  }

  try {
    await db.collection('GrammarLessons').doc(id).set({
      title: title,
      content: content,
      exercise: exercise,
      answer: answer,
    });
    res.status(201).send(`Lesson "${title}" added successfully.`);
  } catch (error) {
    res.status(500).send('Error adding lesson');
  }
}

const checkAnswer = async (req, res) => {
  const { lessonId, userAnswer } = req.body;

  if (!lessonId || !userAnswer) {
      return res.status(400).send('Invalid request: Missing lessonId or userAnswer');
  }

  try {
      const doc = await db.collection('GrammarLessons').doc(lessonId).get();
      if (!doc.exists) {
          return res.status(404).send('Lesson not found');
      }

      const correctAnswer = doc.data().answer;

      if (userAnswer === correctAnswer) {
          res.status(200).send('Correct answer!');
      } else {
          res.status(200).send('Incorrect answer, please try again.');
      }
  } catch (error) {
      res.status(500).send('Error checking answer');
  }
}

const autoAddGrammarLessons = async (req, res) => {
  const lessons = req.body.lessons;

  if (!lessons || !Array.isArray(lessons)) {
    return res.status(400).send('Invalid lessons data');
  }

  try {
    const batch = db.batch();
    lessons.forEach(lesson => {
      const docRef = db.collection('GrammarLessons').doc(lesson.id);
      batch.set(docRef, lesson);
    });
    await batch.commit();
    res.status(201).send('Lessons added successfully.');
  } catch (error) {
    res.status(500).send('Error adding lessons.');
  }
};

module.exports = {
    getGrammarLessons,
    getGrammarLessonsById,
    addGrammarLesson,
    autoAddGrammarLessons,
    checkAnswer
}