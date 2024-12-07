const express = require('express');
const router = express.Router();
const vocabularyController = require('../controllers/vocabularyController');

router.get('/', vocabularyController.getAllVocab);
router.post('/add', vocabularyController.addVocabulary);

router.post('/add-auto', vocabularyController.addAutoVocabulary);

module.exports = router;