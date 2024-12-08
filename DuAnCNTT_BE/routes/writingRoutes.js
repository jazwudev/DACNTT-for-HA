const express = require('express');
const { getWritingExercises, addWritingExercise } = require('../controllers/writingController');

const router = express.Router();

router.get('/', getWritingExercises); // Lấy danh sách bài tập viết
router.post('/', addWritingExercise); // Thêm bài tập viết mới

module.exports = router;
