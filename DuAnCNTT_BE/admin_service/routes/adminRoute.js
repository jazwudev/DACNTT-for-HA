const express = require('express');
const AdminUserController = require('../controllers/adminUserController');
const AdminCourseController = require('../controllers/adminCourseController');

const router = express.Router();

// User Controller
router.get('/users', AdminUserController.listUsers);
router.post('/users', AdminUserController.createUser);
router.get('/users/:id', AdminUserController.getUserById);
router.put('/users/:id', AdminUserController.updateUser);
router.delete('/users/:id', AdminUserController.deleteUser);
router.patch('/users/:id/status', AdminUserController.toggleUserStatus);
router.patch('/users/:id/role', AdminUserController.updateUserRole);

// Course Controller
router.get('/courses', AdminCourseController.getAllCourses);
router.post('/courses', AdminCourseController.addCourse);
router.put('/courses/:id', AdminCourseController.updateCourse);
router.delete('/courses/:id', AdminCourseController.deleteCourse);
router.get('/courses/:id', AdminCourseController.getCourseDetails);

module.exports = router;