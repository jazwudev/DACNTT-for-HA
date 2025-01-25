const express = require('express');
const bodyParser = require('body-parser');
const router = express.Router();

// Sử dụng body-parser middleware để parse JSON
router.use(bodyParser.json());

// Import controller
const chatbotController = require('../controllers/chatbotController');

// Đăng ký route
router.post('/', chatbotController.ChatBot);

module.exports = router;