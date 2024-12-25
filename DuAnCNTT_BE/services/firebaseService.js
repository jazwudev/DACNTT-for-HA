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

    // Tạo stream để tải file lên Firebase Storage
    const stream = fileUpload.createWriteStream({
      metadata: {
        contentType: file.mimetype,
      },
    });

    return new Promise((resolve, reject) => {
      stream.on('finish', async () => {
        // Tạo signed URL cho file đã upload
        try {
          const [url] = await fileUpload.getSignedUrl({
            action: 'read',
            expires: '03-09-2491', // Chỉ định thời gian hết hạn của signed URL
          });
          resolve(url); // Trả về signed URL có thể truy cập
        } catch (error) {
          console.error('Error generating signed URL:', error);
          reject(error);
        }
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
