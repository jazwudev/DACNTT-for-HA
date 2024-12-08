const admin = require('firebase-admin');
const db = admin.firestore();

// Get all reminders for a user
exports.getReminders = async (req, res) => {
  const { userId } = req.params;

  try {
    const remindersSnapshot = await db.collection('reminders')
      .where('userId', '==', userId)
      .get();

    const reminders = remindersSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(reminders);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch reminders', details: error.message });
  }
};

// Create a new reminder
exports.createReminder = async (req, res) => {
  const { userId, message, reminderTime } = req.body;

  try {
    await db.collection('reminders').add({
      userId,
      message,
      reminderTime,
      sent: false,
    });

    res.status(201).json({ message: 'Reminder created successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to create reminder', details: error.message });
  }
};

// Update reminder status (sent or not)
exports.updateReminderStatus = async (req, res) => {
  const { reminderId } = req.params;

  try {
    const reminderRef = await db.collection('reminders').doc(reminderId).get();

    if (!reminderRef.exists) {
      return res.status(404).json({ error: 'Reminder not found' });
    }

    await db.collection('reminders').doc(reminderId).update({ sent: true });

    res.status(200).json({ message: 'Reminder marked as sent' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update reminder status', details: error.message });
  }
};
