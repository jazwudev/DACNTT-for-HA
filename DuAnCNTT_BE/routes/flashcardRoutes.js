const express = require('express');
const { authenticateUser } = require('../middleware/authMiddleware');
const {
  getFlashcards,
  addFlashcard,
  deleteFlashcard,
} = require('../controllers/flashcardController');

const router = express.Router();

router.get('/', authenticateUser, getFlashcards); // Lấy danh sách flashcards
router.post('/', authenticateUser, addFlashcard); // Thêm flashcard mới
router.delete('/:flashcardId', authenticateUser, deleteFlashcard); // Xóa flashcard

module.exports = router;
