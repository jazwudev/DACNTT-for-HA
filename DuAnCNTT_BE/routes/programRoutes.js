const express = require('express');
const controller = require('../controllers/programController');
const router = express.Router();

router.post('/', controller.createProgram);
router.patch('/progress/:userId', controller.UpdateLearningProgress);
router.get('/:userId', controller.getProgramByUserId);
router.delete('/:userId', controller.deleteProgramByUserId);
module.exports = router;
