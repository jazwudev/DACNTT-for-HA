const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');

const createProgram = async (req, res) => {
  const { userId, level, goals, schedule } = req.body;

  try {
      const programRef = firebase.db.collection('personalized_programs').doc(userId);
      await programRef.set({
          level,
          goals,
          schedule: schedule || [],
          progress: { completedLessons: 0, totalLessons: 0 },
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      res.status(201).json({ message: 'Personalized program created successfully' });
  } catch (error) {
      res.status(500).json({ error: 'Failed to create personalized program', details: error.message });
  }
}

const UpdateLearningProgress = async (req, res) => {
  const { userId } = req.params;
  const { completedLessons, totalLessons } = req.body;

  try {
      const programRef = firebase.db.collection('personalized_programs').doc(userId);
      await programRef.update({
          'progress.completedLessons': completedLessons,
          'progress.totalLessons': totalLessons,
      });

      res.status(200).json({ message: 'Progress updated successfully' });
  } catch (error) {
      res.status(500).json({ error: 'Failed to update progress', details: error.message });
  }
}

const getProgramByUserId = async (req, res) => {
  const { userId } = req.params;

  try {
      const programRef = firebase.db.collection('personalized_programs').doc(userId);
      const doc = await programRef.get();

      if (!doc.exists) {
          return res.status(404).json({ error: 'Program not found' });
      }

      res.status(200).json(doc.data());
  } catch (error) {
      res.status(500).json({ error: 'Failed to retrieve program', details: error.message });
  }
}

const deleteProgramByUserId = async (req, res) => {
  const { userId } = req.params;

  try {
      const programRef = firebase.db.collection('personalized_programs').doc(userId);
      await programRef.delete();

      res.status(200).json({ message: 'Program deleted successfully' });
  } catch (error) {
      res.status(500).json({ error: 'Failed to delete program', details: error.message });
  }
}

module.exports = {
    createProgram,
    UpdateLearningProgress,
    getProgramByUserId,
    deleteProgramByUserId
}