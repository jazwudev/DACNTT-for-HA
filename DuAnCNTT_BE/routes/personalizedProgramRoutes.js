const express = require('express');
const router = express.Router();
const {
  getProgram,
  createProgram,
  updateProgress,
  deleteProgram,
} = require('../controllers/personalizedProgramController');

// Lấy chương trình cá nhân của người dùng
router.get('/:userId', getProgram);

// Tạo chương trình cá nhân mới
router.post('/', createProgram);

// Cập nhật tiến độ chương trình
router.put('/:userId', updateProgress);

// Xóa chương trình của người dùng
router.delete('/:userId', deleteProgram);

module.exports = router;
