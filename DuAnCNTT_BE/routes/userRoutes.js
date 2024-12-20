const express = require('express');
const router = express.Router();
const { authenticateUser } = require('../middleware/authMiddleware');
const { getUserProfile, updateUserGoals } = require('../controllers/userController');

router.get('/profile/:userId', authenticateUser, getUserProfile);
router.put('/goals', authenticateUser, updateUserGoals);

module.exports = router;