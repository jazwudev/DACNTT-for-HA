const express = require('express');
const { getReminders, createReminder, updateReminderStatus } = require('../controllers/reminderController');

const router = express.Router();

router.get('/:userId', getReminders); // Lấy danh sách nhắc nhở của người dùng
router.post('/create', createReminder); // Tạo nhắc nhở mới
router.post('/update-status/:reminderId', updateReminderStatus); // Cập nhật trạng thái nhắc nhở

module.exports = router;
