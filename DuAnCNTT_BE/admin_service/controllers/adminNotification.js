const { admin, database } = require('../../services/firebaseService');

class AdminNotificationController {
    static async sendNotification(req, res) {
        try {
            const { token, title, body } = req.body;

            if (!token || !title || !body) {
                return res.status(400).json({ message: 'Thiếu thông tin cần thiết' });
            }

            const message = {
                notification: {
                    title: title,
                    body: body
                },
                token: token
            };

            await admin.messaging().send(message);
            
            return res.status(200).json({ message: 'Thông báo đã được gửi' });
        } catch (error) {
            console.error('Lỗi gửi thông báo:', error);
            return res.status(500).json({ message: 'Lỗi server', error: error.message });
        }
    }
}

module.exports = AdminNotificationController;
