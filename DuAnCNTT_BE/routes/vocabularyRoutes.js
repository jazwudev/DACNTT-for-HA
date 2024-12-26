const express = require('express');
const { authenticateUser } = require('../middleware/authMiddleware');
const {
  getVocabulary,
  addVocabulary,
  updateVocabulary,
  deleteVocabulary,
  getFavoriteVocabulary,
  addToFavorites,
  removeFromFavorites,
} = require('../controllers/vocabularyController');

const router = express.Router();

router.get('/', authenticateUser, getVocabulary); 
router.post('/', authenticateUser, addVocabulary); 
router.put('/:id', authenticateUser, updateVocabulary); 
router.delete('/:id', authenticateUser, deleteVocabulary); 
router.get('/favorites', authenticateUser, getFavoriteVocabulary);
router.post('/favorites', authenticateUser, addToFavorites); 
router.delete('/favorites/:id', authenticateUser, removeFromFavorites); 

module.exports = router;
