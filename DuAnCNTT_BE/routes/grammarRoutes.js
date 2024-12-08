const express = require('express');
const { getGrammarLessons, addGrammarLesson } = require('../controllers/grammarController');

const router = express.Router();

router.get('/', getGrammarLessons);
router.post('/', addGrammarLesson);

module.exports = router;
