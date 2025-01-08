const { database, uploadFileToFirebase } = require('../../services/firebaseService');

class FormController {
    static async uploadPost(req, res) {
        try {
            const { userId, content, file } = req.body;

            if (!userId || !content) {
              return res.status(400).json({ message: 'Missing required fields: userId and content' });
            }

            const newPost = {
              userId,
              content,
              timestamp: Date.now(),
            };

            if (file) {
              const fileUrl = await uploadFileToFirebase(file, `posts/${userId}/${Date.now()}`);
              newPost.fileUrl = fileUrl;
            }

            const postRef = database.ref('posts').push();
            await postRef.set(newPost);

            res.status(201).json({ id: postRef.key, ...newPost });
          } catch (error) {
            console.error('Error creating post:', error);
            res.status(500).json({ message: 'Internal server error' });
          }
    }
}

module.exports = FormController;