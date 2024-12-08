const db = require('../services/firebaseService');
const admin = require('firebase-admin');

const createProgram = async (req, res) => {
    const { userId, level, goals } = req.body;

    try {
      const programRef = db.collection('personalized_programs').doc(userId);
      await programRef.set({ level, goals, createdAt: admin.firestore.FieldValue.serverTimestamp() });
      res.status(201).json({ message: 'Personalized program created successfully' });
    } catch (error) {
      res.status(500).json({ error: 'Failed to create personalized program', details: error.message });
    }
}

module.exports = {
    createProgram,
}