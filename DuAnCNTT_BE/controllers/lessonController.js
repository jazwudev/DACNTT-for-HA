const firebase = require('../services/firebaseService');

const admin = require('firebase-admin');

const getLessonById = async (req, res) => {
  const { lessonId } = req.params;

  try {
      const lessonRef = firebase.db.collection('lessons').doc(lessonId);
      const lessonDoc = await lessonRef.get();

      if (!lessonDoc.exists) {
          return res.status(404).json({ error: 'Lesson not found' });
      }

      res.status(200).json(lessonDoc.data());
  } catch (error) {
      res.status(500).json({ error: 'Failed to fetch lesson', details: error.message });
  }
};

const getAllLessons = async (req, res) => {
  const { page = 1, limit = 10 } = req.query;

  try {
    const lessonsSnapshot = await firebase.db.collection('lessons')
      .offset((page - 1) * limit)
      .limit(limit)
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
  };

  try {
    const lessonRef = await firebase.db.collection('lessons').add(newLesson);
    res.status(201).json({
      id: lessonRef.id,
      ...newLesson,
    });
  } catch (error) {
    console.log("Error saving lesson:", error);
    res.status(500).json({ error: 'Failed to create lesson', details: error.message });
  }
};

const updateLesson = async (req, res) => {
  const { lessonId } = req.params;
  const { title, content, videoUrl, exercises, quiz, images, additionalInfo } = req.body;

  try {
    const lessonRef = firebase.db.collection('lessons').doc(lessonId);
    const lessonDoc = await lessonRef.get();

    if (!lessonDoc.exists) {
      return res.status(404).json({ error: 'Lesson not found' });
    }

    const updatedData = {};

    if (title) updatedData.title = title;
    if (content) updatedData.content = content;
    if (videoUrl) updatedData.videoUrl = videoUrl;
    if (exercises) updatedData.exercises = exercises;
    if (quiz) updatedData.quiz = quiz;
    if (images) updatedData.images = images;
    if (additionalInfo) updatedData.additionalInfo = additionalInfo;

    await lessonRef.update(updatedData);
    res.status(200).json({ message: 'Lesson updated successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update lesson', details: error.message });
  }
};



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




module.exports = {
    getAllLessons,
    getLessonById,
    createLesson,
    updateLesson,
    deleteLesson
}