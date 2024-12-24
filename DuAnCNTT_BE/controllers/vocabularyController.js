const db = require('../services/firebaseService');

// Get vocabulary with filters
exports.getVocabulary = async (req, res) => {
  const { topic, level } = req.query;

  try {
    let query = db.collection('vocabularies');
    if (topic) query = query.where('topic', '==', topic);
    if (level) query = query.where('level', '==', level);

    const vocabSnapshot = await query.get();
    const vocabList = vocabSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(vocabList);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch vocabularies', details: error.message });
  }
};

// Add new vocabulary
exports.addVocabulary = async (req, res) => {
  const { word, topic, level, pronunciation, meaning, examples } = req.body;

  try {
    const vocabRef = await db.collection('vocabularies').add({
      word,
      topic,
      level,
      pronunciation,
      meaning,
      examples,
    });

    res.status(201).json({ message: 'Vocabulary added', id: vocabRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add vocabulary', details: error.message });
  }
};

// Update vocabulary
exports.updateVocabulary = async (req, res) => {
  const { id } = req.params;
  const updates = req.body;

  try {
    const vocabRef = db.collection('vocabularies').doc(id);
    await vocabRef.update(updates);
    res.status(200).json({ message: 'Vocabulary updated successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update vocabulary', details: error.message });
  }
};

// Delete vocabulary
exports.deleteVocabulary = async (req, res) => {
  const { id } = req.params;

  try {
    const vocabRef = db.collection('vocabularies').doc(id);
    await vocabRef.delete();
    res.status(200).json({ message: 'Vocabulary deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete vocabulary', details: error.message });
  }
};

// Get favorite vocabulary
exports.getFavoriteVocabulary = async (req, res) => {
  const userId = req.user.uid;

  try {
    const favSnapshot = await db.collection('favorites').where('userId', '==', userId).get();
    const favorites = favSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(favorites);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch favorite vocabularies', details: error.message });
  }
};

// Add vocabulary to favorites
exports.addToFavorites = async (req, res) => {
  const userId = req.user.uid;
  const { vocabId } = req.body;

  try {
    await db.collection('favorites').add({
      userId,
      vocabId,
      addedAt: new Date(),
    });

    res.status(201).json({ message: 'Vocabulary added to favorites' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add to favorites', details: error.message });
  }
};

// Remove vocabulary from favorites
exports.removeFromFavorites = async (req, res) => {
  const { id } = req.params;

  try {
    const favRef = db.collection('favorites').doc(id);
    await favRef.delete();
    res.status(200).json({ message: 'Vocabulary removed from favorites' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to remove from favorites', details: error.message });
  }
};
