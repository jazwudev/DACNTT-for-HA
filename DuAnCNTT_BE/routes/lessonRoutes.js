const express = require('express');
const { authenticateUser } = require('../middleware/authMiddleware');
const {
  getAllLessons,
  getLessonById,
  createLesson,
  updateLesson,
  deleteLesson,
  completeLesson,
  getCompletedLessons,
} = require('../controllers/lessonController');

const router = express.Router();

router.get('/', authenticateUser, getAllLessons); // Lấy danh sách bài học
router.get('/:lessonId', authenticateUser, getLessonById); // Lấy chi tiết bài học
router.post('/', authenticateUser, createLesson); // Tạo bài học mới
router.put('/:lessonId', authenticateUser, updateLesson); // Cập nhật bài học
router.delete('/:lessonId', authenticateUser, deleteLesson); // Xóa bài học
router.post('/:lessonId/complete', authenticateUser, completeLesson); // Đánh dấu bài học hoàn thành
router.get('/completed', authenticateUser, getCompletedLessons); // Lấy bài học đã hoàn thành

module.exports = router;
