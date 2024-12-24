const firebase = require('../services/firebaseService');

// Get lesson by ID
const getLessonById = async (req, res) => {
  const { lessonId } = req.params;

  try {
    const lessonRef = firebase.db.collection('lessons').doc(lessonId);
    const lessonDoc = await lessonRef.get();

    if (!lessonDoc.exists) {
      return res.status(404).json({ error: 'Lesson not found' });
    }

    res.status(200).json({ id: lessonDoc.id, ...lessonDoc.data() });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch lesson', details: error.message });
  }
};

// Get all lessons with pagination
const getAllLessons = async (req, res) => {
  const { page = 1, limit = 10 } = req.query;

  try {
    const lessonsSnapshot = await firebase.db.collection('lessons')
      .offset((page - 1) * limit)
      .limit(Number(limit))
      .get();

    const lessons = lessonsSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(lessons);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch lessons', details: error.message });
  }
};

// Create a new lesson
const createLesson = async (req, res) => {
  const { title, content, exercises, quizzes, additionalInfo } = req.body;

  if (!title || !content) {
    return res.status(400).json({ error: 'Title and content are required' });
  }

  const newLesson = {
    title,
    content,
    exercises: exercises || [],
    quizzes: quizzes || [],
    additionalInfo: additionalInfo || '',
    createdAt: admin.firestore.Timestamp.now(),
  };

  try {
    const lessonRef = await firebase.db.collection('lessons').add(newLesson);
    res.status(201).json({ id: lessonRef.id, ...newLesson });
  } catch (error) {
    res.status(500).json({ error: 'Failed to create lesson', details: error.message });
  }
};

// Update lesson
const updateLesson = async (req, res) => {
  const { lessonId } = req.params;
  const updates = req.body;

  try {
    const lessonRef = firebase.db.collection('lessons').doc(lessonId);
    const lessonDoc = await lessonRef.get();

    if (!lessonDoc.exists) {
      return res.status(404).json({ error: 'Lesson not found' });
    }

    await lessonRef.update(updates);
    res.status(200).json({ message: 'Lesson updated successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update lesson', details: error.message });
  }
};

// Delete lesson
const deleteLesson = async (req, res) => {
  const { lessonId } = req.params;

  try {
    const lessonRef = firebase.db.collection('lessons').doc(lessonId);
    const lessonDoc = await lessonRef.get();

    if (!lessonDoc.exists) {
      return res.status(404).json({ error: 'Lesson not found' });
    }

    await lessonRef.delete();
    res.status(200).json({ message: 'Lesson deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete lesson', details: error.message });
  }
};

// Mark lesson as completed
const completeLesson = async (req, res) => {
  const { lessonId } = req.params;
  const userId = req.user.uid;

  try {
    const completionRef = firebase.db.collection('lessonCompletions').doc(`${userId}_${lessonId}`);
    await completionRef.set({
      userId,
      lessonId,
      completedAt: admin.firestore.Timestamp.now(),
    });

    res.status(200).json({ message: 'Lesson marked as completed' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to mark lesson as completed', details: error.message });
  }
};

// Get all completed lessons for a user
const getCompletedLessons = async (req, res) => {
  const userId = req.user.uid;

  try {
    const completedSnapshot = await firebase.db.collection('lessonCompletions')
      .where('userId', '==', userId)
      .get();

    const completedLessons = completedSnapshot.docs.map(doc => doc.data());
    res.status(200).json(completedLessons);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch completed lessons', details: error.message });
  }
};

module.exports = {
  getAllLessons,
  getLessonById,
  createLesson,
  updateLesson,
  deleteLesson,
  completeLesson,
  getCompletedLessons,
};
