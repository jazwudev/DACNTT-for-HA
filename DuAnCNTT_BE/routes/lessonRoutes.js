const express = require('express');
const controller = require('../controllers/lessonController');
const router = express.Router();

router.get('/', controller.getAllLessons);
router.get('/:lessonId', controller.getLessonById);
router.post('/', controller.createLesson);
router.put('/:lessonId', controller.updateLesson);
router.delete('/:lessonId', controller.deleteLesson);
module.exports = router;
