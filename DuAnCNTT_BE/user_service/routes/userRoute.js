const express = require('express');
const UserController = require('../controllers/userController');
const AuthController = require('../controllers/authController');
const LoginController = require('../controllers/loginController');
const authMiddleware = require('../../middleware/authMiddleware');

const router = express.Router();

// Login Controller
router.post('/login', LoginController.login);
router.post('/saveUserInfo', LoginController.saveUserInfo);

// Auth Controller
router.post('/register', AuthController.register);
router.post('/verify-email', AuthController.verifyEmail);
router.post('/forgot-password', AuthController.forgotPassword);
router.post('/request-reset-password', AuthController.requestResetPassword);
router.post('/verify-reset-code', AuthController.verifyResetPasswordCode);
router.post('/reset-password', AuthController.resetPassword);
router.post('/change-password', authMiddleware, AuthController.changePassword);

// User Controller
router.get('/profile', authMiddleware, UserController.getUserProfile);
router.put('/profile', authMiddleware, UserController.updateUserProfile);
router.post('/send-notification', UserController.sendNotification);
router.post('/logout', authMiddleware, UserController.logout);
router.get('/users', UserController.listUsers);

module.exports = router;
