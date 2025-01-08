const { database, uploadPost } = require('../../services/firebaseService');

class ForumController {
    // 1. API để đăng bài
    static async uploadPost(req, res) {
      try {
          const { userId, content, hashtags } = req.body;
          const file = req.file;
  
          if (!userId || !content) {
              return res.status(400).json({ message: 'Missing required fields: userId and content' });
          }
  
          const newPost = {
              userId,
              content,
              hashtags: hashtags ? hashtags.split(',') : [],
              timestamp: Date.now(),
          };
  
          if (file) {
              // Tạo đường dẫn với userId và timestamp
              const destinationPath = `posts/${userId}/${Date.now()}_${file.originalname}`;
              const fileUrl = await uploadPost(file, destinationPath);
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
    // 2. API để lấy danh sách bài đăng
    static async getPosts(req, res) {
        try {
            const postsRef = database.ref('posts');
            const snapshot = await postsRef.once('value'); // Lấy dữ liệu từ Firebase

            // Kiểm tra xem có bài đăng nào không
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'No posts found' });
            }

            // Xử lý dữ liệu và trả về danh sách bài đăng
            const posts = [];
            snapshot.forEach((childSnapshot) => {
                const post = childSnapshot.val();
                posts.push({
                    id: childSnapshot.key, // ID của bài đăng
                    ...post, // Thông tin bài đăng
                });
            });

            res.status(200).json(posts);
        } catch (error) {
            console.error('Error fetching posts:', error);
            res.status(500).json({ message: 'Internal server error' });
        }
    }

    // 3. API để lấy bài đăng theo ID
    static async getPostById(req, res) {
        try {
            const postId = req.params.id; // Lấy ID bài đăng từ URL
            const postRef = database.ref(`posts/${postId}`);
            const snapshot = await postRef.once('value'); // Lấy dữ liệu từ Firebase

            // Kiểm tra xem bài đăng có tồn tại không
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'Post not found' });
            }

            // Trả về thông tin bài đăng
            const post = snapshot.val();
            res.status(200).json({ id: postId, ...post });
        } catch (error) {
            console.error('Error fetching post:', error);
            res.status(500).json({ message: 'Internal server error' });
        }
    }

    // 4. API để cập nhật bài đăng
    static async updatePost(req, res) {
        try {
            const postId = req.params.id; // Lấy ID bài đăng từ URL
            const { content, file } = req.body;

            // Kiểm tra xem bài đăng có tồn tại không
            const postRef = database.ref(`posts/${postId}`);
            const snapshot = await postRef.once('value');
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'Post not found' });
            }

            // Cập nhật thông tin bài đăng
            const updatedPost = {
                ...snapshot.val(),
                content: content || snapshot.val().content, // Giữ nguyên nếu không có content mới
                timestamp: Date.now(), // Cập nhật thời gian
            };

            // Nếu có file, upload file mới và cập nhật URL
            if (file) {
                const fileUrl = await uploadPost(file, `posts/${snapshot.val().userId}/${Date.now()}`);
                updatedPost.fileUrl = fileUrl;
            }

            // Lưu thông tin cập nhật vào Firebase
            await postRef.update(updatedPost);

            // Trả về thông tin bài đăng đã cập nhật
            res.status(200).json({ id: postId, ...updatedPost });
        } catch (error) {
            console.error('Error updating post:', error);
            res.status(500).json({ message: 'Internal server error' });
        }
    }

    // 5. API để xóa bài đăng
    static async deletePost(req, res) {
        try {
            const postId = req.params.id; // Lấy ID bài đăng từ URL

            // Kiểm tra xem bài đăng có tồn tại không
            const postRef = database.ref(`posts/${postId}`);
            const snapshot = await postRef.once('value');
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'Post not found' });
            }

            // Xóa bài đăng
            await postRef.remove();

            // Trả về thông báo thành công
            res.status(200).json({ message: 'Post deleted successfully' });
        } catch (error) {
            console.error('Error deleting post:', error);
            res.status(500).json({ message: 'Internal server error' });
        }
    }
}

module.exports = ForumController;