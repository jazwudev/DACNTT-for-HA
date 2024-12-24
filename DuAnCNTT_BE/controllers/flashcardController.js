const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');

// Get all flashcards for a user
const getFlashcards = async (req, res) => {
  const userId = req.user.uid;

  try {
    const flashcardSnapshot = await firebase.db.collection('flashcards')
      .where('userId', '==', userId)
      .get();

    const flashcards = flashcardSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(flashcards);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch flashcards', details: error.message });
  }
};

// Add a new flashcard
const addFlashcard = async (req, res) => {
  const userId = req.user.uid;
  const { word, definition, example } = req.body;

  if (!word || !definition) {
    return res.status(400).json({ error: 'Word and definition are required' });
  }

  const newFlashcard = {
    userId,
    word,
    definition,
    example: example || '',
    createdAt: admin.firestore.Timestamp.now(),
  };

  try {
    const flashcardRef = await firebase.db.collection('flashcards').add(newFlashcard);
    res.status(201).json({ id: flashcardRef.id, ...newFlashcard });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add flashcard', details: error.message });
  }
};

// Delete a flashcard
const deleteFlashcard = async (req, res) => {
  const userId = req.user.uid;
  const { flashcardId } = req.params;

  try {
    const flashcardRef = firebase.db.collection('flashcards').doc(flashcardId);
    const flashcardDoc = await flashcardRef.get();

    if (!flashcardDoc.exists || flashcardDoc.data().userId !== userId) {
      return res.status(404).json({ error: 'Flashcard not found or not authorized to delete' });
    }

    await flashcardRef.delete();
    res.status(200).json({ message: 'Flashcard deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete flashcard', details: error.message });
  }
};

module.exports = {
  getFlashcards,
  addFlashcard,
  deleteFlashcard,
};
