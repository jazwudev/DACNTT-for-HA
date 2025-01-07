const express = require('express');
const TestController = require('../controllers/testController');
const router = express.Router();

router.get("", TestController.getTests);

router.get("/:testId/questions", TestController.getTestQuestion);

router.post("/:testId/submit", TestController.submitTest);

router.get("/users/:userId/test-results", TestController.getTestResult);

module.exports = router;