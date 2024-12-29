const { admin, database } = require('../../services/firebaseService');
const nodemailer = require('nodemailer');
const bcrypt = require('bcryptjs');
require('dotenv').config();


class UserController {
    static async getUserProfile(req, res) {
        const userId = req.user.uid;

        try {
            const userSnapshot = await admin.database()
                .ref(`users/${userId}`)
                .once('value');

            const user = userSnapshot.val();
            if (!user) {
                return res.status(404).json({ 
                    message: 'User not found' 
                });
            }

            const { password, ...safeUserData } = user;

            res.status(200).json(safeUserData);
        } catch (error) {
            console.error('Get profile error:', error);
            res.status(500).json({ 
                message: 'Failed to fetch user profile', 
                error: error.message 
            });
        }
    }

    static async updateUserProfile(req, res) {
        const userId = req.user.uid;
        const { fullName, username } = req.body;

        try {
            const userRef = admin.database().ref(`users/${userId}`);
            
            await userRef.update({
                fullName,
                username,
                updatedAt: admin.database.ServerValue.TIMESTAMP
            });

            await admin.auth().updateUser(userId, {
                displayName: username
            });

            res.status(200).json({ 
                message: 'Profile updated successfully' 
            });
        } catch (error) {
            console.error('Update profile error:', error);
            res.status(500).json({ 
                message: 'Failed to update profile', 
                error: error.message 
            });
        }
    }

    static async sendNotification(req, res) {
        const { userIds, title, body, data } = req.body;
        
        try {
            if (!userIds || userIds.length === 0) {
                return res.status(400).json({
                    message: 'No users specified'
                });
            }

            const usersSnapshot = await admin.database().ref('users').once('value');
            const users = usersSnapshot.val();
    
            if (!users) {
                return res.status(404).json({
                    message: 'No users found'
                });
            }
    
            const fcmTokens = userIds.map(userId => {
                const user = users[userId];
                return user ? user.fcmToken : null;
            }).filter(token => token !== null);
    
            if (fcmTokens.length === 0) {
                return res.status(400).json({
                    message: 'No valid FCM tokens found for specified users'
                });
            }

            const message = {
                notification: {
                    title: title,
                    body: body
                },
                data: data || {},
                tokens: fcmTokens
            };

            await admin.messaging().sendMulticast(message);

            const notificationsRef = admin.database().ref('notifications');
            userIds.forEach(userId => {
                const newNotificationRef = notificationsRef.child(userId).push();
                newNotificationRef.set({
                    title: title,
                    body: body,
                    data: data || {},
                    createdAt: admin.database.ServerValue.TIMESTAMP,
                    isRead: false
                });
            });
    
            res.status(200).json({
                message: 'Notification sent and saved successfully'
            });
    
        } catch (error) {
            console.error('Send notification error:', error);
            res.status(500).json({
                message: 'Failed to send notification',
                error: error.message
            });
        }
    }
    
  static async logout(req, res) {
    const userId = req.user.uid;

    try {
        // (Tùy chọn) Xóa token của người dùng khỏi database nếu bạn lưu nó
        await admin.database().ref(`users/${userId}/fcmToken`).remove();

        res.status(200).json({
            message: 'Logged out successfully'
        });
    } catch (error) {
        console.error('Logout error:', error);
        res.status(500).json({
            message: 'Failed to logout',
            error: error.message
        });
    }
  }

  static async listUsers(req, res) {
    try {
        const usersSnapshot = await admin.database()
            .ref('users')
            .once('value');

        const users = usersSnapshot.val();
        if (!users) {
            return res.status(404).json({
                message: 'No users found'
            });
        }

        res.status(200).json(users);
    } catch (error) {
        console.error('List users error:', error);
        res.status(500).json({
            message: 'Failed to fetch users',
            error: error.message
        });
    }
  }
  
}

module.exports = UserController;
