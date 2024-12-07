const express = require('express');
const router = express.Router();
const controller = require('../controllers/grammarController');

router.get('/', controller.getGrammarLessons);
router.get('/:id', controller.getGrammarLessonsById);
router.post('/auto-add', controller.autoAddGrammarLessons);
router.post('/', controller.addGrammarLesson);
router.post('/checkAnswer', controller.checkAnswer);
module.exports = router