const express = require('express');
const { getUserSubscription, createSubscription, cancelSubscription } = require('../controllers/subscriptionController');

const router = express.Router();

router.get('/:userId', getUserSubscription); // Lấy thông tin gói học của người dùng
router.post('/create', createSubscription); // Tạo gói học mới
router.post('/cancel', cancelSubscription); // Hủy gói học

module.exports = router;
