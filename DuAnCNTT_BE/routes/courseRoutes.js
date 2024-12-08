const express = require('express');
const controller = require('../controllers/courseController');
const router = express.Router();

router.get('/', controller.getCourses);
router.post('/add', controller.addCourse);
module.exports = router;
