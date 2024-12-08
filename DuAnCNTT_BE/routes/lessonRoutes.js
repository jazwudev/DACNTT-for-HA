const express = require('express');
const controller = require('../controllers/lessonController');
const router = express.Router();

router.get('/', controller.getLessonsByCourseId);

module.exports = router;
