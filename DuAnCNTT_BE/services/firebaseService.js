const admin = require('firebase-admin');
const express = require('express');
const multer = require('multer');
const path = require('path');

// Khởi tạo Firebase Admin SDK
const serviceAccount = require('../finalsoa-fae05-firebase-adminsdk-w7pyy-9bdbae8806.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: 'https://finalsoa-fae05-default-rtdb.asia-southeast1.firebasedatabase.app/',
  storageBucket: 'gs://finalsoa-fae05.appspot.com', // Đảm bảo bucket đúng
});

const db = admin.firestore();
const bucket = admin.storage().bucket();

// Cấu hình multer để xử lý tệp âm thanh
const storage = multer.memoryStorage(); // Lưu trữ trong bộ nhớ
const upload = multer({ storage: storage, limits: { fileSize: 50 * 1024 * 1024 } }); // Giới hạn dung lượng tệp tối đa 50MB

// Xử lý tải lên tệp âm thanh và lưu vào Firebase Storage
const uploadFileToFirebase = async (file) => {
  try {
    if (!file) {
      throw new Error('No file uploaded');
    }

    const originalFileName = file.originalname;
    const fileName = originalFileName;

    const filePath = `audio/${fileName}`;

    const fileUpload = bucket.file(filePath);
    const stream = fileUpload.createWriteStream({
      metadata: {
        contentType: file.mimetype,
      },
    });

    return new Promise((resolve, reject) => {
      stream.on('finish', async () => {
        const publicUrl = `https://storage.googleapis.com/${bucket.name}/${filePath}`;
        resolve(publicUrl);  // Return the public URL of the uploaded file
      });

      stream.on('error', (error) => {
        reject(error);  // Return error if upload fails
      });

      stream.end(file.buffer);
    });
  } catch (error) {
    console.error('Upload failed:', error);
    throw new Error('Failed to upload file to Firebase');
  }
};


module.exports = {
  db,
  bucket,
  uploadFileToFirebase,
};
