const firebase = require('../services/firebaseService');

// Get conversation simulations by level
exports.getConversationSimulations = async (req, res) => {
  const { level } = req.query;

  try {
    let query = firebase.db.collection('conversation_simulations');
    if (level) query = query.where('level', '==', level);

    const simulationsSnapshot = await query.get();
    const simulations = simulationsSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(simulations);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch conversation simulations', details: error.message });
  }
};

// Add a new conversation simulation
exports.addConversationSimulation = async (req, res) => {
  const { title, level, script } = req.body;

  try {
    const simulationRef = await firebase.db.collection('conversation_simulations').add({
      title,
      level,
      script,
    });

    res.status(201).json({ message: 'Conversation simulation added', id: simulationRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add conversation simulation', details: error.message });
  }
};
