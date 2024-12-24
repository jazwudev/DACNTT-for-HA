const firebase = require('../services/firebaseService');
exports.getSettings = async (req, res) => {
    const userId = req.user.uid;
  
    try {
      const settingsRef = firebase.db.collection('settings').doc(userId);
      const settingsDoc = await settingsRef.get();
  
      if (!settingsDoc.exists) {
        return res.status(404).json({ error: 'Settings not found' });
      }
  
      res.status(200).json(settingsDoc.data());
    } catch (error) {
      res.status(500).json({ error: 'Failed to fetch settings', details: error.message });
    }
  };
  
  // Update user settings
  exports.updateSettings = async (req, res) => {
    const userId = req.user.uid;
    const updates = req.body;
  
    try {
      await firebase.db.collection('settings').doc(userId).set(updates, { merge: true });
      res.status(200).json({ message: 'Settings updated successfully' });
    } catch (error) {
      res.status(500).json({ error: 'Failed to update settings', details: error.message });
    }
  };
  