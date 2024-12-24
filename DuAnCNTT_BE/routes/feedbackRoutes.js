const express = require('express');
const router = express.Router();
const feedbackController = require('../controllers/feedbackController');

router.post('/feedback', feedbackController.sendFeedback);
router.post('/reports', feedbackController.sendReport);

module.exports = router;
