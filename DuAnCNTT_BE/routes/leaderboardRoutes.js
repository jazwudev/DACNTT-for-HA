const express = require('express');
const router = express.Router();
const leaderboardController = require('../controllers/leaderboardController'); // Kiểm tra đường dẫn và xem có controller này không

// Đảm bảo rằng các route có đúng controller và handler
router.get('/', leaderboardController.getLeaderboard);  // Get leaderboard
router.post('/', leaderboardController.updateLeaderboard);  // Update leaderboard

module.exports = router;
