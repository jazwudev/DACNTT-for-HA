const express = require('express');
const { getStudyGroups, createStudyGroup, addMemberToGroup } = require('../controllers/studyGroupController');

const router = express.Router();

router.get('/', getStudyGroups); // Lấy danh sách nhóm học
router.post('/', createStudyGroup); // Tạo nhóm học mới
router.post('/add-member', addMemberToGroup); // Thêm thành viên vào nhóm học

module.exports = router;
