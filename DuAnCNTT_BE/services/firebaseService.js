const admin = require('firebase-admin');
const multer = require('multer');
const { v4: uuidv4 } = require('uuid'); // Import uuid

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
const upload = multer({
  storage: storage,
  limits: { fileSize: 50 * 1024 * 1024 }, // Giới hạn dung lượng tệp tối đa 50MB
});

// Hàm xử lý upload file lên Firebase Storage
const uploadFileToFirebase = async (file) => {
  if (!file) {
    throw new Error('No file uploaded');
  }

  console.log('File received:', file); // Thêm log kiểm tra

  try {
    const originalFileName = file.originalname;
    const filePath = `audio/${originalFileName}`;

    const fileUpload = bucket.file(filePath);
    
    // Sử dụng uuid để tạo token duy nhất cho file
    const token = uuidv4(); // Tạo token duy nhất

    const stream = fileUpload.createWriteStream({
      metadata: {
        contentType: file.mimetype,
        metadata: {
          firebaseStorageDownloadTokens: token, // Thêm token truy cập
        },
      },
    });

    return new Promise((resolve, reject) => {
      stream.on('finish', () => {
        // Tạo URL có token truy cập
        const publicUrl = `https://storage.googleapis.com/${bucket.name}/${filePath}?alt=media&token=${token}`;
        resolve(publicUrl); // Trả về URL có thể truy cập
      });

      stream.on('error', (error) => {
        console.error('Error during upload:', error);
        reject(error);
      });

      stream.end(file.buffer); // Ghi dữ liệu vào Firebase Storage
    });
  } catch (error) {
    console.error('Upload failed:', error);
    throw new Error('Failed to upload file to Firebase');
  }
};

module.exports = {
  db, // Firestore
  bucket, // Storage Bucket
  upload, // Multer instance
  uploadFileToFirebase, // Hàm upload file
};
