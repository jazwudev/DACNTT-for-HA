const express = require('express');
const { getConversationSimulations, addConversationSimulation } = require('../controllers/conversationController');

const router = express.Router();

router.get('/', getConversationSimulations); // Lấy danh sách hội thoại mô phỏng
router.post('/', addConversationSimulation); // Thêm hội thoại mô phỏng mới

module.exports = router;
