const express = require('express');
const router = express.Router();
const PersonalizedController = require('../controllers/personalizedController')

router.post('/', PersonalizedController.addLearningHistory);
router.get('/:userId', PersonalizedController.getLearningHistory);

module.exports = router;