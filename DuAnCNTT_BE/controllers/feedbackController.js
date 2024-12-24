const firebase = require('../services/firebaseService');
exports.sendFeedback = async (req, res) => {
    const userId = req.user.uid;
    const { feedback } = req.body;
  
    try {
      await firebase.db.collection('feedback').add({
        userId,
        feedback,
        createdAt: new Date(),
      });
  
      res.status(201).json({ message: 'Feedback submitted successfully' });
    } catch (error) {
      res.status(500).json({ error: 'Failed to submit feedback', details: error.message });
    }
  };
  
  // Send report
  exports.sendReport = async (req, res) => {
    const userId = req.user.uid;
    const { report } = req.body;
  
    try {
      await firebase.db.collection('reports').add({
        userId,
        report,
        createdAt: new Date(),
      });
  
      res.status(201).json({ message: 'Report submitted successfully' });
    } catch (error) {
      res.status(500).json({ error: 'Failed to submit report', details: error.message });
    }
  };
  