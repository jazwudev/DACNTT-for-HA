const admin = require("firebase-admin");
const { Storage } = require('@google-cloud/storage');

const multer = require('multer');
admin.initializeApp({
    credential: admin.credential.cert({
        projectId: process.env.FIREBASE_PROJECT_ID,
        privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n'),
        clientEmail: process.env.FIREBASE_CLIENT_EMAIL
    }),
    databaseURL: process.env.FIREBASE_DATABASE_URL,
    storageBucket: process.env.FIREBASE_STORAGE_BUCKET
});

// Khởi tạo bucket
const bucket = admin.storage().bucket();
const storage = multer.memoryStorage(); // Lưu trữ trong bộ nhớ
const upload = multer({
  storage: storage,
  limits: { fileSize: 100 * 1024 * 1024 }, // Giới hạn dung lượng tệp tối đa 50MB
});

const uploadFileToFirebase = async (file) => {
    if (!file) {
        throw new Error('No file uploaded');
    }

    try {
        // Tạo tên file duy nhất
        const originalFileName = file.originalname;
        const uniqueFileName = `audio/${Date.now()}_${originalFileName}`;

        // Tạo đối tượng file trong Firebase Storage
        const fileUpload = bucket.file(uniqueFileName);

        // Tạo stream để tải file lên Firebase Storage
        const stream = fileUpload.createWriteStream({
            metadata: {
                contentType: file.mimetype,
            },
        });

        return new Promise((resolve, reject) => {
            stream.on('finish', async () => {
                try {
                    // Tạo signed URL
                    const [url] = await fileUpload.getSignedUrl({
                        action: 'read',
                        expires: '03-09-2491', // Thời gian hết hạn của signed URL
                    });

                    resolve({
                        url: url,
                        fileName: uniqueFileName,
                    });
                } catch (error) {
                    console.error('Error generating signed URL:', error);
                    reject(new Error('Error generating signed URL'));
                }
            });

            stream.on('error', (error) => {
                console.error('Error during upload:', error);
                reject(new Error('Error during upload to Firebase Storage'));
            });

            stream.end(file.buffer); // Ghi dữ liệu vào Firebase Storage
        });
    } catch (error) {
        console.error('Upload failed:', error);
        throw new Error('Failed to upload file to Firebase');
    }
};


module.exports = {
    admin,
    database: admin.database(),
    uploadFileToFirebase,
    upload
};
