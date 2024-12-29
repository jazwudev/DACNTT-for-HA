const express = require('express');
const router = express.Router();
const CourseController = require('../controllers/courseController');

// Tạo khóa học mới
router.post('/', CourseController.createCourse);

// Lấy danh sách tất cả khóa học
router.get('/', CourseController.getAllCourses);

// Lấy chi tiết khóa học theo ID
router.get('/:courseId', CourseController.getCourseById);

// Cập nhật khóa học
router.put('/:courseId', CourseController.updateCourse);

// Xóa khóa học
router.delete('/:courseId', CourseController.deleteCourse);

// Tìm kiếm khóa học
router.get('/search', CourseController.searchCourses);

module.exports = router;
