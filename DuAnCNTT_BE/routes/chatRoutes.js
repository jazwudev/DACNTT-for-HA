const express = require('express');
const { getChatHistory, sendMessage } = require('../controllers/chatController');

const router = express.Router();

router.get('/:userId/:nativeSpeakerId', getChatHistory); // Lấy lịch sử trò chuyện
router.post('/send', sendMessage); // Gửi tin nhắn

module.exports = router;
