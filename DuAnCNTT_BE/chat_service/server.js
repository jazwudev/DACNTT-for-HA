const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
require('dotenv').config();

// Import hàm kết nối MongoDB
const connectDB = require('./config/db');

const app = express();
const port = process.env.CHAT_PORT || 8009;

// Middleware
app.use(cors());
app.use(helmet());
app.use(morgan('combined'));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
const ChatRouter = require('./routes/chatRoute');
app.use('/api/chat', ChatRouter);

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    message: 'Something went wrong!',
    error: process.env.NODE_ENV === 'production' ? {} : err.stack,
  });
});

// 404 middleware
app.use((req, res, next) => {
  res.status(404).json({
    message: 'Route not found',
  });
});

// Kết nối MongoDB trước khi khởi động server
const startServer = async () => {
  try {
    await connectDB(); // Kết nối MongoDB
    app.listen(port, () => {
      console.log(`Chat Service running on port ${port}`);
    });
  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
};

// Xử lý tín hiệu SIGTERM để đóng server đúng cách
process.on('SIGTERM', () => {
  console.log('SIGTERM signal received: closing HTTP server');
  app.close(() => {
    console.log('HTTP server closed');
    process.exit(0);
  });
});

// Khởi động server
startServer();

module.exports = app;