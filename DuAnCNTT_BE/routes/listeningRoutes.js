const express = require('express');
const { getListeningExercises, addListeningExercise } = require('../controllers/listeningController');

const router = express.Router();

router.get('/', getListeningExercises); // Lấy danh sách bài tập nghe
router.post('/', addListeningExercise); // Thêm bài tập nghe mới

module.exports = router;
