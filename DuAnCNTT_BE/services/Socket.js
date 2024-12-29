const express = require('express');
const http = require('http');
const socketIo = require('socket.io');

// Khởi tạo express và server HTTP
const app = express();
const server = http.createServer(app);

// Khởi tạo Socket.io
const io = socketIo(server);

// Lắng nghe sự kiện kết nối từ client
io.on('connection', (socket) => {
    console.log('A user connected: ' + socket.id);

    // Lắng nghe sự kiện gửi thông báo từ admin
    socket.on('send-notification', (data) => {
        const { userId, title, body } = data;
        
        // Gửi thông báo đến người dùng
        socket.emit('notification', { title, body });
        console.log('Notification sent to userId:', userId);
    });

    // Lắng nghe khi người dùng ngắt kết nối
    socket.on('disconnect', () => {
        console.log('User disconnected: ' + socket.id);
    });
});

// Lắng nghe trên port 3000
server.listen(3000, () => {
    console.log('Server is running on http://localhost:3000');
});
