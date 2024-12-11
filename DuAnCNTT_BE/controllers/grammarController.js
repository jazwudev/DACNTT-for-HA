const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');

exports.getGrammarLessons = async (req, res) => {
  const { level } = req.query;

  try {
    let query = firebase.db.collection('grammar_lessons');
    if (level) query = query.where('level', '==', level);

    const grammarSnapshot = await query.get();
    const lessons = grammarSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(lessons);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch grammar lessons', details: error.message });
  }
};

exports.addGrammarLesson = async (req, res) => {
  const { title, description, content, level, exercises } = req.body;

  try {
    const lessonRef = await firebase.db.collection('grammar_lessons').add({
      title,
      description,
      content,
      level,
      exercises,
    });

    res.status(201).json({ message: 'Grammar lesson added', id: lessonRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add grammar lesson', details: error.message });
  }
};