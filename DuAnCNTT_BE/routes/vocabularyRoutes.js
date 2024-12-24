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

router.get('/', authenticateUser, getVocabulary); // Lấy danh sách từ vựng có thể lọc theo topic/level
router.post('/', authenticateUser, addVocabulary); // Thêm từ vựng mới
router.put('/:id', authenticateUser, updateVocabulary); // Cập nhật từ vựng
router.delete('/:id', authenticateUser, deleteVocabulary); // Xóa từ vựng
router.get('/favorites', authenticateUser, getFavoriteVocabulary); // Lấy danh sách từ vựng yêu thích
router.post('/favorites', authenticateUser, addToFavorites); // Thêm từ vựng vào danh sách yêu thích
router.delete('/favorites/:id', authenticateUser, removeFromFavorites); // Xóa từ vựng khỏi danh sách yêu thích

module.exports = router;
