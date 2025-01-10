const mongoose = require('mongoose');

const messageSchema = new mongoose.Schema({
  group: { type: mongoose.Schema.Types.ObjectId, ref: 'Group', required: true }, // Nhóm mà tin nhắn thuộc về
  sender: { type: String, required: true }, // Firebase User ID của người gửi tin nhắn
  content: { type: String, required: true }, // Nội dung tin nhắn
  timestamp: { type: Date, default: Date.now }, // Thời gian gửi tin nhắn
});

module.exports = mongoose.model('Message', messageSchema);