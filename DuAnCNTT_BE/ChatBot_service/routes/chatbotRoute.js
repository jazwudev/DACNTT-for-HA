const express = require('express');
const bodyParser = require('body-parser');
const router = express.Router();
const cors = require('cors');
const chatbotController = require('../controllers/chatbotController');

router.use(cors());

router.use(bodyParser.json());

router.post('/', chatbotController.ChatBot);

module.exports = router;