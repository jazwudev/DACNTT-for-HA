const db = require('../services/firebaseService');
const admin = require('firebase-admin');
const addVocabulary = async (req, res) => {
  const { word, meaning, category } = req.body;

  if (!word || !meaning || !category) {
    return res.status(400).send('Please provide all required fields (word, meaning, category)');
  }

  try {
    const vocabularyRef = await db.collection('vocabulary').add({
      word,
      meaning,
      category,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    res.status(201).send({ message: 'Vocabulary added successfully!', id: vocabularyRef.id });
  } catch (error) {
    console.error('Error adding vocabulary: ', error.message);
    res.status(500).send('Failed to add vocabulary');
  }
};

const addAutoVocabulary = async (req, res) => {
  const vocabularies = req.body.vocabulary;

  if (!Array.isArray(vocabularies) || vocabularies.length === 0) {
    return res.status(400).send('Please provide a list of vocabularies');
  }

  try {
    for (const vocab of vocabularies) {
      const { word, meaning, category } = vocab;

      if (!word || !meaning || !category) {
        return res.status(400).send('Each vocabulary must have word, meaning, and category');
      }

      await db.collection('vocabulary').add({
        word,
        meaning,
        category,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    res.status(201).send({ message: 'Multiple vocabularies added successfully!' });
  } catch (error) {
    console.error('Error adding vocabularies: ', error.message);
    res.status(500).send('Failed to add vocabularies');
  }
};

module.exports = {
  addVocabulary,
  addAutoVocabulary,
};
