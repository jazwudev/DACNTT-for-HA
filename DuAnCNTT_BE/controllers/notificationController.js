const firebase = require('../services/firebaseService');

exports.getNotifications = async (req, res) => {
  const userId = req.params.userId; // Lấy userId từ params
  try {
    const notifications = await firebase.db.collection('notifications')
      .where('userId', '==', userId)
      .get();

    if (notifications.empty) {
      return res.status(404).json({ message: 'No notifications found for this user.' });
    }

    const notificationList = notifications.docs.map(doc => doc.data());
    res.status(200).json(notificationList);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch notifications', details: error.message });
  }
};



  exports.sendNotification = async (req, res) => {
    const { title, message, userId } = req.body;
  
    if (!title || !message || !userId) {
      return res.status(400).json({ error: 'Missing required fields' });
    }
  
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
  