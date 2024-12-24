const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');
const FieldValue = admin.firestore.FieldValue;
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
  try {
    const { userId, level, goals, schedule, lessonIds } = req.body;

    if (!userId || !level || !goals || !schedule || !lessonIds) {
      console.error('Missing fields:', req.body);
      return res.status(400).json({ message: 'Missing required fields' });
    }

    const programData = {
      userId,
      level,
      goals,
      schedule: schedule.map((item) => ({
        day: item.day,
        lesson: item.lesson,
        lessonTime: item.lessonTime || FieldValue.serverTimestamp(),
      })),
      lessonIds,
      progress: {
        completedLessons: 0,
        totalLessons: lessonIds.length,
      },
      createdAt: FieldValue.serverTimestamp(),
    };

    console.log('Program data:', programData);  // In ra dữ liệu chuẩn bị lưu

    // Lưu vào Firestore
    await firebase.db.collection('programs').doc(userId).set(programData);

    res.status(201).json({ message: 'Program created successfully' });
  } catch (error) {
    console.error('Error creating program:', error);  // In ra lỗi chi tiết
    res.status(500).json({ message: 'Error creating program', error: error.message });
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

    if (completedLessons > program.progress.completedLessons && completedLessons <= totalLessons) {
      program.progress.completedLessons = completedLessons;

      await programRef.update({
        'progress.completedLessons': completedLessons
      });

      res.status(200).json({ message: 'Progress updated successfully' });
    } else if (completedLessons === totalLessons) {
      res.status(400).json({ message: 'All lessons are already completed' });
    } else {
      res.status(400).json({ message: 'Invalid progress update' });
    }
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
