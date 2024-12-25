const admin = require('firebase-admin');
const fs = require('fs');

const serviceAccount = require('../finalsoa-fae05-firebase-adminsdk-w7pyy-9bdbae8806.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: 'https://finalsoa-fae05-default-rtdb.asia-southeast1.firebasedatabase.app/',
  storageBucket: 'gs://finalsoa-fae05.appspot.com',
});

const db = admin.firestore();
const bucket = admin.storage().bucket();

const getUserData = async (userId) => {
  const userDoc = await db.collection('users').doc(userId).get();
  if (!userDoc.exists) {
    throw new Error('User not found');
  }
  return userDoc.data();
};

const updateGoals = async (userId, goals) => {
  await db.collection('users').doc(userId).set({ goals }, { merge: true });
};

const uploadFile = async (filePath, destination, contentType) => {
  try {
    // Upload file from local path to Firebase Storage
    const [file] = await bucket.upload(filePath, {
      destination, // Specify the destination path in the bucket
      public: true, // Make the file publicly accessible
      metadata: {
        contentType, // Specify content type (e.g., 'image/jpeg', 'audio/mpeg')
      },
    });

    // Get the public URL of the file
    const publicUrl = `https://storage.googleapis.com/${bucket.name}/${destination}`;
    return publicUrl;
  } catch (error) {
    throw new Error(`Failed to upload file: ${error.message}`);
  }
};

// Helper functions for specific file types
const uploadImage = async (filePath, destination) => {
  return await uploadFile(filePath, destination, 'image/jpeg');
};

const uploadAudio = async (filePath, destination) => {
  return await uploadFile(filePath, destination, 'audio/mpeg');
};

module.exports = {
  db,
  bucket,
  getUserData,
  updateGoals,
  uploadImage,
  uploadAudio,
};
