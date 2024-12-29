const express = require('express');
const VocabController = require('../controllers/vocabularyController');

const router = express.Router();

router.get('/', VocabController.getVocabulary); 
router.post('/', VocabController.addVocabulary); 
router.put('/:id', VocabController.updateVocabulary); 
router.delete('/:id', VocabController.deleteVocabulary); 
router.get('/favorites', VocabController.getFavoriteVocabulary);
router.post('/favorites', VocabController.addToFavorites); 
router.delete('/favorites/:id', VocabController.removeFromFavorites); 

module.exports = router;