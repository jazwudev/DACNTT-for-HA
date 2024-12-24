const express = require('express');
const router = express.Router();
const quizController = require('../controllers/quizController');

router.get('/', quizController.getQuizzes);
router.get('/:quizId', quizController.getQuizById);
router.post('/:quizId', quizController.submitQuiz);

module.exports = router;
