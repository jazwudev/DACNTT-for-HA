const express = require('express');
const bodyParser = require('body-parser');
const router = express.Router();

// Import chatbotController
const chatbotController = require('../controllers/chatbotController');

// Sử dụng bodyParser để phân tích JSON
router.use(bodyParser.json());

// Định tuyến POST request đến phương thức ChatBot
router.post('/', chatbotController.ChatBot);

module.exports = router;