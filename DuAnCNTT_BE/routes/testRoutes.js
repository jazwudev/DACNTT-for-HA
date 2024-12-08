const express = require('express');
const { getTests, addTest, submitTest } = require('../controllers/testController');

const router = express.Router();

router.get('/', getTests);
router.post('/', addTest);
router.post('/submit', submitTest);

module.exports = router;
