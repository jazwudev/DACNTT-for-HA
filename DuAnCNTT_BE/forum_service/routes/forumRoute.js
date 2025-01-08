const express = require('express');
const FormController = require('../controllers/forumContorller');
const router = express.Router();

router.get('/', FormController.uploadPost);

module.exports = router;