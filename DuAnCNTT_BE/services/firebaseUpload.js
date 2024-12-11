const firebase = require('./firebaseService');
const uploadImage = async (filePath, fileName) => {
    try {
      const file = firebase.bucket.file(`images/${fileName}`);
      await file.save(fs.readFileSync(filePath), {
        contentType: 'image/jpeg',
      });
      const publicUrl = `https://storage.googleapis.com/${firebase.bucket.name}/images/${fileName}`;
      return publicUrl;
    } catch (error) {
      throw new Error('Failed to upload image: ' + error.message);
    }
  };

  const uploadVideo = async (filePath, fileName) => {
    try {
      const file = firebase.bucket.file(`videos/${fileName}`);
      await file.save(fs.readFileSync(filePath), {
        contentType: 'video/mp4',
      });
      const publicUrl = `https://storage.googleapis.com/${firebase.bucket.name}/videos/${fileName}`;
      return publicUrl;
    } catch (error) {
      throw new Error('Failed to upload video: ' + error.message);
    }
  };
  
  module.exports = {
    uploadImage,
    uploadVideo,
  };