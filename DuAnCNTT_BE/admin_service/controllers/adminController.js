const { admin, database } = require('../../services/firebaseService');

class AdminController {
  static async listUsers(req, res) {
    try {
      const usersSnapshot = await admin.database().ref('users').once('value');
      const users = usersSnapshot.val();
      if (!users) {
        return res.status(404).json({
          message: 'No users found',
        });
      }
      res.status(200).json(users);
    } catch (error) {
      console.error('List users error:', error);
      res.status(500).json({
        message: 'Failed to fetch users',
        error: error.message,
      });
    }
  }

  static async getUserById(req, res) {
    try {
      const { id } = req.params;
      const userRef = database.ref(`users/${id}`);
      const snapshot = await userRef.once('value');
      const user = snapshot.val();
      if (!user) {
        return res.status(404).json({ message: 'User not found' });
      }
      res.status(200).json(user);
    } catch (error) {
      res.status(500).json({ message: 'Failed to fetch user', error });
    }
  }

  static async createUser(req, res) {
    try {
      const { displayName, email, photoUrl, role } = req.body;

      if (!displayName || !email) {
        return res.status(400).json({
          message: 'Missing required fields: displayName and email are required',
        });
      }

      const userRecord = await admin.auth().createUser({
        email,
        password: 'defaultPassword',
        displayName,
        photoURL: photoUrl || 'https://via.placeholder.com/150',
      });

      const userData = {
        uid: userRecord.uid,
        displayName,
        email,
        photoUrl: photoUrl || 'https://via.placeholder.com/150',
        role: role || 'user',
        isVerified: false,
        createdAt: Date.now(),
      };
  
      await database.ref(`users/${userRecord.uid}`).set(userData);

      res.status(201).json(userData);
    } catch (error) {
      console.error('Create user error:', error);
      res.status(500).json({
        message: 'Failed to create user',
        error: error.message,
      });
    }
  }

  static async updateUser(req, res) {
    try {
      const { id } = req.params;
      const { displayName, email, photoUrl, role } = req.body;
  
      // Kiểm tra xem người dùng có tồn tại không
      const userRef = database.ref(`users/${id}`);
      const snapshot = await userRef.once('value');
      const user = snapshot.val();
  
      if (!user) {
        return res.status(404).json({ message: 'User not found' });
      }
  
      // Tạo một object chứa các trường cần cập nhật
      const updates = {};
  
      // Nếu trường được cung cấp trong request body, thêm vào object updates
      if (displayName !== undefined) updates.displayName = displayName;
      if (email !== undefined) updates.email = email;
      if (photoUrl !== undefined) updates.photoUrl = photoUrl;
      if (role !== undefined) updates.role = role;
  
      // Thêm trường updatedAt
      updates.updatedAt = Date.now();
  
      // Cập nhật các trường trong database
      await userRef.update(updates);
  
      // Trả về thông tin người dùng đã cập nhật
      const updatedUser = { ...user, ...updates }; // Kết hợp thông tin cũ và mới
      res.status(200).json({ id, ...updatedUser });
    } catch (error) {
      console.error('Update user error:', error);
      res.status(500).json({ message: 'Failed to update user', error: error.message });
    }
  }

  static async deleteUser(req, res) {
    try {
      const { id } = req.params;

      // Bước 1: Xóa người dùng khỏi Realtime Database
      const userRef = admin.database().ref(`users/${id}`);
      const snapshot = await userRef.once('value');
      const user = snapshot.val();

      if (!user) {
        return res.status(404).json({ message: 'User not found' });
      }

      await userRef.remove();

      // Bước 2: Xóa người dùng khỏi Firebase Authentication
      await admin.auth().deleteUser(id);

      // Bước 3: Xóa các dữ liệu liên quan khác (nếu có)
      // Ví dụ: Xóa các bài viết của người dùng trong Realtime Database
      const postsRef = admin.database().ref('posts');
      const postsSnapshot = await postsRef.orderByChild('userId').equalTo(id).once('value');
      const posts = postsSnapshot.val();

      if (posts) {
        const updates = {};
        Object.keys(posts).forEach((postId) => {
          updates[`posts/${postId}`] = null; // Đánh dấu để xóa
        });
        await admin.database().ref().update(updates);
      }

      // Trả về phản hồi thành công
      res.status(200).json({ message: 'User and all related data deleted successfully' });
    } catch (error) {
      console.error('Error deleting user:', error);
      res.status(500).json({ message: 'Failed to delete user', error: error.message });
    }
  }

  static async toggleUserStatus(req, res) {
    try {
      const { id } = req.params;
      const userRef = database.ref(`users/${id}`);
      const snapshot = await userRef.once('value');
      const user = snapshot.val();
      if (!user) {
        return res.status(404).json({ message: 'User not found' });
      }
      await userRef.update({ isVerified: !user.isVerified });
      res.status(200).json({ id, isVerified: !user.isVerified });
    } catch (error) {
      res.status(500).json({ message: 'Failed to toggle user status', error });
    }
  }

  static async updateUserRole(req, res) {
    try {
      const { id } = req.params;
      const { role } = req.body;
      const userRef = database.ref(`users/${id}`);
      const snapshot = await userRef.once('value');
      const user = snapshot.val();
      if (!user) {
        return res.status(404).json({ message: 'User not found' });
      }
      await userRef.update({ role });
      res.status(200).json({ id, role });
    } catch (error) {
      res.status(500).json({ message: 'Failed to update user role', error });
    }
  }
}

module.exports = AdminController;