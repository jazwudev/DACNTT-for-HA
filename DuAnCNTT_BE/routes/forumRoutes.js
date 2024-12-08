const express = require('express');
const { getForums, createForumPost } = require('../controllers/forumController');

const router = express.Router();

router.get('/', getForums); // Lấy danh sách diễn đàn
router.post('/post', createForumPost); // Thêm bài viết vào diễn đàn

module.exports = router;
