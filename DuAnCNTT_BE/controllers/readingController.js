const db = require('../services/firebaseService');
const admin = require('firebase-admin');

// Get reading exercises by level
exports.getReadingExercises = async (req, res) => {
  const { level } = req.query;

  try {
    let query = db.collection('reading_exercises');
    if (level) query = query.where('level', '==', level);

    const exercisesSnapshot = await query.get();
    const exercises = exercisesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(exercises);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch reading exercises', details: error.message });
  }
};

// Add a new reading exercise
exports.addReadingExercise = async (req, res) => {
  const { title, content, questions } = req.body;

  try {
    const exerciseRef = await db.collection('reading_exercises').add({
      title,
      content,
      questions,
    });

    res.status(201).json({ message: 'Reading exercise added', id: exerciseRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add reading exercise', details: error.message });
  }
};
