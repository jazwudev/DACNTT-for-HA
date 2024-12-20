const firebase = require('../services/firebaseService');

const getProgram = async (req, res) => {
  const userId = req.params.userId;

  try {
    const programRef = firebase.db.collection('programs').doc(userId);
    const doc = await programRef.get();

    if (!doc.exists) {
      return res.status(404).json({ message: 'Program not found' });
    }

    res.status(200).json(doc.data());
  } catch (error) {
    res.status(500).json({ message: 'Error fetching program data', error });
  }
};

const createProgram = async (req, res) => {
  const { userId, level, goals, schedule, lessonIds } = req.body;

  if (!userId || !level || !goals || !schedule || !lessonIds) {
    return res.status(400).json({ message: 'Missing required fields' });
  }

  if (!Array.isArray(schedule)) {
    return res.status(400).json({ message: 'Schedule must be an array' });
  }

  try {
    const programData = {
      userId,
      level,
      goals,
      schedule: schedule.map((item) => ({
        day: item.day,
        lesson: item.lesson,
      })),
      lessonIds,
      progress: { 
        completedLessons: 0,
        totalLessons: lessonIds.length,
      },
    };

    await firebase.db.collection('programs').doc(userId).set(programData);

    res.status(201).json({ message: 'Program created successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error creating program', error });
  }
};

const updateProgress = async (req, res) => {
  const userId = req.params.userId;
  const { completedLessons, totalLessons } = req.body;

  if (completedLessons === undefined || totalLessons === undefined) {
    return res.status(400).json({ message: 'Missing required fields for progress' });
  }

  try {
    const programRef = firebase.db.collection('programs').doc(userId);
    const doc = await programRef.get();

    if (!doc.exists) {
      return res.status(404).json({ message: 'Program not found' });
    }

    const program = doc.data();
    program.progress.completedLessons = completedLessons;
    program.progress.totalLessons = totalLessons;

    await programRef.update(program);

    res.status(200).json({ message: 'Progress updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error updating progress', error });
  }
};

const deleteProgram = async (req, res) => {
  const userId = req.params.userId;

  try {
    const programRef = firebase.db.collection('programs').doc(userId);
    const doc = await programRef.get();

    if (!doc.exists) {
      return res.status(404).json({ message: 'Program not found' });
    }

    await programRef.delete();
    res.status(200).json({ message: 'Program deleted successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error deleting program', error });
  }
};

module.exports = {
  getProgram,
  createProgram,
  updateProgress,
  deleteProgram,
};
