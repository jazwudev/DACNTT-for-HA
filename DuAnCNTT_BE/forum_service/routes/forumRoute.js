const express = require('express');
const ForumController = require('../controllers/forumContorller');
const { upload } = require('../../services/firebaseService');
const router = express.Router();

router.post('/', upload.single('post'), ForumController.uploadPost);

router.get('/', ForumController.getPosts);

router.get('/:id', ForumController.getPostById);

router.put('/:id', ForumController.updatePost);

router.delete('/:id', ForumController.deletePost);

module.exports = router;