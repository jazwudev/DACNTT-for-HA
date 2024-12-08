const db = require('../services/firebaseService');
const admin = require('firebase-admin');
// Get progress report for a user
exports.getProgressReport = async (req, res) => {
  const { userId, courseId } = req.params;

  try {
    const reportRef = await db.collection('progress_reports')
      .where('userId', '==', userId)
      .where('courseId', '==', courseId)
      .get();

    if (reportRef.empty) {
      return res.status(404).json({ message: 'Progress report not found for this user and course' });
    }

    const report = reportRef.docs.map(doc => doc.data())[0];
    res.status(200).json(report);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch progress report', details: error.message });
  }
};

// Create or update progress report
exports.updateProgressReport = async (req, res) => {
  const { userId, courseId, completedLessons, totalLessons } = req.body;
  const completionPercentage = (completedLessons / totalLessons) * 100;

  try {
    const progressRef = await db.collection('progress_reports')
      .where('userId', '==', userId)
      .where('courseId', '==', courseId)
      .get();

    if (progressRef.empty) {
      await db.collection('progress_reports').add({
        userId,
        courseId,
        completedLessons,
        totalLessons,
        completionPercentage,
        lastUpdated: new Date().toISOString(),
      });
    } else {
      await db.collection('progress_reports').doc(progressRef.docs[0].id).update({
        completedLessons,
        totalLessons,
        completionPercentage,
        lastUpdated: new Date().toISOString(),
      });
    }

    res.status(200).json({ message: 'Progress report updated successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update progress report', details: error.message });
  }
};
