const db = require('../services/firebaseService');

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
