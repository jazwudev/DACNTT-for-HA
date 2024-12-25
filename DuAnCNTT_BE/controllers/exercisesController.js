const firebase = require('../services/firebaseService');
const multer = require('multer');
const path = require('path');

// Multer configuration for file uploads
const upload = multer({ dest: 'uploads/' });

// Get listening exercises by level
exports.getListeningExercises = async (req, res) => {
  const { level } = req.query;

  try {
    let query = firebase.db.collection('listening_exercises');
    if (level) query = query.where('level', '==', level);

    const exercisesSnapshot = await query.get();
    const exercises = exercisesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(exercises);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch listening exercises', details: error.message });
  }
};

// Add a new listening exercise
exports.addListeningExercise = [
  upload.single('audio'), // Middleware to handle single audio file upload
  async (req, res) => {
    const { title, level, transcript, questions } = req.body;

    // Check if a file was uploaded
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    try {
      // Generate a unique destination path for the uploaded file in Firebase Storage
      const fileName = `${Date.now()}_${path.basename(req.file.originalname)}`;
      const destination = `listening_exercises/${fileName}`;

      // Upload file to Firebase Storage
      const [file] = await firebase.bucket.upload(req.file.path, {
        destination,
        public: true,
        metadata: {
          contentType: req.file.mimetype,
        },
      });

      // Get the public URL of the uploaded file
      const audioUrl = `https://storage.googleapis.com/${firebase.bucket.name}/${destination}`;

      // Add listening exercise data to Firestore
      const exerciseRef = await firebase.db.collection('listening_exercises').add({
        title,
        audioUrl, // Store the URL of the uploaded audio file
        level,
        transcript,
        questions,
      });

      // Respond to the client
      res.status(201).json({ message: 'Listening exercise added successfully', id: exerciseRef.id });
    } catch (error) {
      res.status(500).json({ error: 'Failed to add listening exercise', details: error.message });
    }
  },
];

// Get speaking exercises by level
exports.getSpeakingExercises = async (req, res) => {
  const { level } = req.query;

  try {
    let query = firebase.db.collection('speaking_exercises');
    if (level) query = query.where('level', '==', level);

    const exercisesSnapshot = await query.get();
    const exercises = exercisesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(exercises);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch speaking exercises', details: error.message });
  }
};

// Add a new speaking exercise
exports.addSpeakingExercise = async (req, res) => {
  const { title, sentence, level } = req.body;

  try {
    const exerciseRef = await firebase.db.collection('speaking_exercises').add({
      title,
      sentence,
      level,
    });

    res.status(201).json({ message: 'Speaking exercise added', id: exerciseRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add speaking exercise', details: error.message });
  }
};

// Add simulated conversation
exports.addSimulatedConversations = async (req, res) => {
  try {
    const { title, participants, script } = req.body;
    const newConversation = { title, participants, script, createdAt: new Date() };
    const docRef = await firebase.db.collection('simulatedConversations').add(newConversation);
    res.status(201).json({ id: docRef.id, message: 'Simulated conversation added successfully!' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// Get simulated conversations
exports.getSimulatedConversation = async (req, res) => {
  try {
    const snapshot = await firebase.db.collection('simulatedConversations').get();
    const conversations = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    res.status(200).json(conversations);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
