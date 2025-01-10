const mongoose = require('mongoose');

const groupSchema = new mongoose.Schema({
  name: { type: String, required: true }, // Tên nhóm
  createdBy: { type: String, required: true }, // Firebase User ID của người tạo nhóm
  members: [{ type: String }], // Danh sách Firebase User ID của thành viên
  createdAt: { type: Date, default: Date.now }, // Thời gian tạo nhóm
});

module.exports = mongoose.model('Group', groupSchema);