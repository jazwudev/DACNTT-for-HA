const express = require('express');
const { getSpeakingExercises, addSpeakingExercise } = require('../controllers/speakingController');

const router = express.Router();

router.get('/', getSpeakingExercises); // Lấy danh sách bài tập nói
router.post('/', addSpeakingExercise); // Thêm bài tập nói mới

module.exports = router;
