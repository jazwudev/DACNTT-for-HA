const firebase = require('../services/firebaseService');
exports.getNotifications = async (req, res) => {
    const userId = req.user.uid;
  
    try {
      const notificationSnapshot = await firebase.db.collection('notifications')
        .where('userId', '==', userId)
        .get();
  
      const notifications = notificationSnapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data(),
      }));
  
      res.status(200).json(notifications);
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch notifications', details: error.message });
    }
  };
  
  // Send a new notification
  exports.sendNotification = async (req, res) => {
    const { title, message, userId } = req.body;
  
    try {
      await firebase.db.collection('notifications').add({
        userId,
        title,
        message,
        createdAt: new Date(),
      });
  
      res.status(201).json({ message: 'Notification sent successfully' });
    } catch (error) {
      res.status(500).json({ error: 'Failed to send notification', details: error.message });
    }
  };
  
  // Delete a notification
  exports.deleteNotification = async (req, res) => {
    const { id } = req.params;
  
    try {
      const notificationRef = firebase.db.collection('notifications').doc(id);
      const notificationDoc = await notificationRef.get();
  
      if (!notificationDoc.exists) {
        return res.status(404).json({ error: 'Notification not found' });
      }
  
      await notificationRef.delete();
      res.status(200).json({ message: 'Notification deleted successfully' });
    } catch (error) {
      res.status(500).json({ error: 'Failed to delete notification', details: error.message });
    }
  };
  