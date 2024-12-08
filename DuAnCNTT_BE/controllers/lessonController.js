const db = require('../services/firebaseService');
const admin = require('firebase-admin');

const getLessonsByCourseId = async (req, res) => {
    const { courseId } = req.params;

    try {
      const lessonsSnapshot = await db.collection('courses').doc(courseId).collection('lessons').get();
      const lessons = lessonsSnapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data(),
      }));
      res.status(200).json(lessons);
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch lessons', details: error.message });
    }
}

module.exports = {
    getLessonsByCourseId,
}