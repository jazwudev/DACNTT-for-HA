const { admin, database } = require('../../services/firebaseService');
const nodemailer = require('nodemailer');

class LoginController {
    static async login(req, res) {
        const { email, password } = req.body;
    
        try {
            const userSnapshot = await admin.database()
                .ref('users')
                .orderByChild('email')
                .equalTo(email)
                .once('value');
    
            const users = userSnapshot.val();
            if (!users) {
                return res.status(401).json({ message: 'Invalid email or password' });
            }
    
            const userId = Object.keys(users)[0];
            const user = users[userId];
    
            const isMatch = await bcrypt.compare(password, user.password);
            if (!isMatch) {
                return res.status(401).json({ message: 'Invalid email or password' });
            }

            const customToken = await admin.auth().createCustomToken(userId);
    
            res.status(200).json({
                token: customToken,
                user: {
                    uid: userId,
                    email: user.email,
                    username: user.username
                }
            });
    
        } catch (error) {
            console.error('Login error:', error);
            res.status(500).json({ message: 'Login failed', error: error.message });
        }
    }
    
  static async googleLogin(req, res) {
    const { idToken } = req.body;  // Lấy idToken từ request body

    try {
      // Xác thực idToken từ Google
      const decodedToken = await admin.auth().verifyIdToken(idToken);
      const { email, name, picture, uid: googleUid } = decodedToken;
  
      // Kiểm tra xem người dùng đã tồn tại trong Firebase Database chưa
      const userRef = admin.database().ref(`users/${googleUid}`);
      const userSnapshot = await userRef.once('value');
  
      let user;
      if (!userSnapshot.exists()) {
        // Nếu người dùng chưa tồn tại, tạo mới tài khoản
        user = {
          uid: googleUid,
          email: email,
          username: name,
          fullName: name,
          profilePicture: picture,
          createdAt: admin.database.ServerValue.TIMESTAMP,
          role: 'user',  // Bạn có thể thay đổi role nếu cần
          loginMethod: 'google',
        };
  
        // Lưu thông tin người dùng vào Firebase Realtime Database
        await userRef.set(user);
      } else {
        // Nếu người dùng đã tồn tại, lấy thông tin người dùng
        user = userSnapshot.val();
      }
  
      // Tạo custom token để trả về cho client
      const token = await admin.auth().createCustomToken(googleUid);
  
      // Trả về thông tin người dùng và token
      res.status(200).json({
        message: 'Google login successful',
        token: token,
        user: {
          uid: googleUid,
          email: user.email,
          username: user.username,
          profilePicture: user.profilePicture,
        },
      });
    } catch (error) {
      // Xử lý lỗi nếu có
      console.error('Google login error:', error);
      res.status(500).json({
        message: 'Google login failed',
        error: error.message,
      });
    }
  }
}

module.exports = LoginController;