const express = require('express');
const router = express.Router();
const notificationController = require('../controllers/notificationController');

// Route lấy thông báo của người dùng
router.get('/:userId', notificationController.getNotifications);

// Route gửi thông báo
router.post('/', notificationController.sendNotification);

// Route xóa thông báo theo ID
router.delete('/:id', notificationController.deleteNotification);

module.exports = router;
