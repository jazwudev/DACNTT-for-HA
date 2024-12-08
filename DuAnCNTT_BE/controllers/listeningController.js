const db = require('../services/firebaseService');

// Get listening exercises by level
exports.getListeningExercises = async (req, res) => {
  const { level } = req.query;

  try {
    let query = db.collection('listening_exercises');
    if (level) query = query.where('level', '==', level);

    const exercisesSnapshot = await query.get();
    const exercises = exercisesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(exercises);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch listening exercises', details: error.message });
  }
};

// Add a new listening exercise
exports.addListeningExercise = async (req, res) => {
  const { title, audioUrl, level, transcript, questions } = req.body;

  try {
    const exerciseRef = await db.collection('listening_exercises').add({
      title,
      audioUrl,
      level,
      transcript,
      questions,
    });

    res.status(201).json({ message: 'Listening exercise added', id: exerciseRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add listening exercise', details: error.message });
  }
};
