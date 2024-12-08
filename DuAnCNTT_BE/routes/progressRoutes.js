const express = require('express');
const { getProgressReport, updateProgressReport } = require('../controllers/progressController');

const router = express.Router();

router.get('/:userId/:courseId', getProgressReport); // Lấy báo cáo tiến độ học tập
router.post('/update', updateProgressReport); // Cập nhật báo cáo tiến độ học tập

module.exports = router;
