const express = require('express');
const { getReadingExercises, addReadingExercise } = require('../controllers/readingController');

const router = express.Router();

router.get('/', getReadingExercises); // Lấy danh sách bài tập đọc
router.post('/', addReadingExercise); // Thêm bài tập đọc mới

module.exports = router;
