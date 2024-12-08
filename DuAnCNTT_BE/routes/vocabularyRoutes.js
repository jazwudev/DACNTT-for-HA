const express = require('express');
const { getVocabulary, addVocabulary } = require('../controllers/vocabularyController');

const router = express.Router();

router.get('/', getVocabulary);
router.post('/', addVocabulary);

module.exports = router;
