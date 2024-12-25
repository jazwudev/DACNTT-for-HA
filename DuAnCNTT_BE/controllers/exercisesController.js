const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');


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
exports.addListeningExercise = async (req, res) => {
  try {
    // Kiểm tra nếu tệp không có
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    // Gọi hàm upload tệp lên Firebase Storage và lấy URL
    const audioUrl = await firebase.uploadFileToFirebase(req.file);

    // Lưu thông tin bài tập vào Firestore
    await firebase.db.collection('listening_exercises').add({
      title: req.body.title,
      level: req.body.level,
      transcript: req.body.transcript,
      questions: req.body.questions,
      audioUrl: audioUrl, // Lưu URL của tệp âm thanh
      timestamp: admin.firestore.FieldValue.serverTimestamp(), // Thời gian tạo
    });

    // Trả về kết quả thành công và URL của file
    res.status(200).json({ message: 'File uploaded successfully', url: audioUrl });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to upload file' });
  }
};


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
