const admin = require('firebase-admin');
const multer = require('multer');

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

  try {
    const originalFileName = file.originalname; // Lấy tên gốc của file
    const filePath = `audio/${originalFileName}`; // Đường dẫn lưu trữ trong bucket

    const fileUpload = bucket.file(filePath);

    // Tạo stream ghi dữ liệu lên Firebase Storage
    const stream = fileUpload.createWriteStream({
      metadata: {
        contentType: file.mimetype, // Lưu loại file (MIME type)
      },
    });

    return new Promise((resolve, reject) => {
      stream.on('finish', () => {
        // Tạo URL công khai sau khi upload hoàn tất
        const publicUrl = `https://storage.googleapis.com/${bucket.name}/${filePath}`;
        resolve(publicUrl);
      });

      stream.on('error', (error) => {
        console.error('Error during upload:', error);
        reject(error);
      });

      stream.end(file.buffer); // Kết thúc stream và ghi dữ liệu vào
    });
  } catch (error) {
    console.error('Upload failed:', error);
    throw new Error('Failed to upload file to Firebase');
  }
};

// Export các module
module.exports = {
  db, // Firestore
  bucket, // Storage Bucket
  upload, // Multer instance
  uploadFileToFirebase, // Hàm upload file
};
