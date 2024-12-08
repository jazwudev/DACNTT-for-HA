const db = require('../services/firebaseService');
const admin = require('firebase-admin');

// Get writing exercises by level
exports.getWritingExercises = async (req, res) => {
  const { level } = req.query;

  try {
    let query = db.collection('writing_exercises');
    if (level) query = query.where('level', '==', level);

    const exercisesSnapshot = await query.get();
    const exercises = exercisesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(exercises);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch writing exercises', details: error.message });
  }
};

// Add a new writing exercise
exports.addWritingExercise = async (req, res) => {
  const { title, prompt, example, level } = req.body;

  try {
    const exerciseRef = await db.collection('writing_exercises').add({
      title,
      prompt,
      example,
      level,
    });

    res.status(201).json({ message: 'Writing exercise added', id: exerciseRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add writing exercise', details: error.message });
  }
};
