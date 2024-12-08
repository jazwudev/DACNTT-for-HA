const express = require('express');
const controller = require('../controllers/programController');
const router = express.Router();

router.get('/', controller.createProgram);

module.exports = router;
