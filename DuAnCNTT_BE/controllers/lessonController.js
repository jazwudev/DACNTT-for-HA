const firebase = require('../services/firebaseService');
const firebaseUpload = require('../services/firebaseUpload');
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
  try {
      const lessonsSnapshot = await firebase.db.collection('lessons').get();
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
  const { title, content, videoUrl, exercises, quizzes, images, additionalInfo } = req.body;

  // Kiểm tra các trường bắt buộc
  if (!title || !content) {
    return res.status(400).json({ error: 'Title and content are required' });
  }

  try {
    // Xử lý video nếu có
    let uploadedVideoUrl = '';
    if (videoUrl) {
      uploadedVideoUrl = await firebaseUpload.uploadVideo(videoUrl.path, videoUrl.filename);
    }

    // Xử lý hình ảnh nếu có
    let uploadedImagesUrls = [];
    if (images && images.length > 0) {
      uploadedImagesUrls = await Promise.all(
        images.map(async (image) => {
          const imageUrl = await firebaseUpload.uploadImage(image.path, image.filename);
          return imageUrl;
        })
      );
    }

    // Tạo bài học mới
    const newLesson = {
      title,
      content,
      videoUrl: uploadedVideoUrl || '',
      exercises: exercises || [],
      quizzes: quizzes || [],
      images: uploadedImagesUrls || [],
      additionalInfo: additionalInfo || '',
    };

    const lessonRef = await firebase.db.collection('lessons').add(newLesson);

    // Trả về kết quả
    res.status(201).json({
      id: lessonRef.id,
      ...newLesson,
    });
  } catch (error) {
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

      await lessonRef.update({
          title,
          content,
          videoUrl,
          exercises,
          quiz,
          images,
          additionalInfo,
      });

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