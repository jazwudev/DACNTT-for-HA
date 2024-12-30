const { admin, database } = require('../../services/firebaseService');
const bcrypt = require('bcryptjs');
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

    static async saveUserInfo(req, res) {
        const { uid, displayName, email, photoURL, userType } = req.body;

        if (!uid || !displayName || !email) {
            return res.status(400).send('Thiếu thông tin người dùng');
        }

        try {
            // Lưu thông tin người dùng vào Realtime Database
            await admin.database().ref('users/' + uid).set({
            displayName,
            email,
            photoURL,
            userType
            });

            res.status(200).send('Thông tin người dùng đã được lưu thành công');
        } catch (error) {
            res.status(500).send('Lỗi khi lưu thông tin người dùng: ' + error.message);
        }
    }
}

module.exports = LoginController;