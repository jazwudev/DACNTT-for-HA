const db = require('../services/firebaseService');

// Get speaking exercises by level
exports.getSpeakingExercises = async (req, res) => {
  const { level } = req.query;

  try {
    let query = db.collection('speaking_exercises');
    if (level) query = query.where('level', '==', level);

    const exercisesSnapshot = await query.get();
    const exercises = exercisesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(exercises);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch speaking exercises', details: error.message });
  }
};

// Add a new speaking exercise
exports.addSpeakingExercise = async (req, res) => {
  const { title, sentence, level } = req.body;

  try {
    const exerciseRef = await db.collection('speaking_exercises').add({
      title,
      sentence,
      level,
    });

    res.status(201).json({ message: 'Speaking exercise added', id: exerciseRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add speaking exercise', details: error.message });
  }
};
