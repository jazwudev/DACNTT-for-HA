const express = require('express');
const VocabController = require('../controllers/vocabularyController');

const router = express.Router();

router.get('/', VocabController.getVocabulary); 
router.get('/category/:category', VocabController.getVocabularyByCategory); 
router.delete('/:id', VocabController.deleteVocabulary); 
router.get('/favorites', VocabController.getFavoriteVocabulary);
router.post('/favorites', VocabController.addToFavorites); 
router.delete('/favorites/:id', VocabController.removeFromFavorites); 
router.get('/dictionary/:word', VocabController.DictionaryApi); 
module.exports = router;