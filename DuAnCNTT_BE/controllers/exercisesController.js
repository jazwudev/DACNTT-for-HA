const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');


// Get listening exercises by level
exports.getListeningExercises = async (req, res) => {
  try {
    // Truy vấn tất cả các bài tập nghe từ collection 'listening_exercises'
    const snapshot = await firebase.db.collection('listening_exercises').get();

    if (snapshot.empty) {
      return res.status(404).json({ message: 'No exercises found' });
    }

    // Lấy dữ liệu từ snapshot và chuyển thành dạng mảng
    const exercises = snapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    // Trả về danh sách bài tập
    res.status(200).json({ exercises });
  } catch (error) {
    console.error('Error retrieving exercises:', error);
    res.status(500).json({ error: 'Failed to retrieve exercises' });
  }
};

// Add a new listening exercise
exports.addListeningExercise = async (req, res) => {
  try {
    // Kiểm tra nếu không có file audio trong request
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    // Gọi hàm upload file lên Firebase Storage
    const audioUrl = await firebase.uploadFileToFirebase(req.file);

    // Lưu thông tin bài tập vào Firestore
    await firebase.db.collection('listening_exercises').add({
      title: req.body.title, // Tiêu đề bài tập
      level: req.body.level, // Mức độ bài tập
      transcript: req.body.transcript, // Nội dung transcript
      questions: req.body.questions, // Danh sách câu hỏi
      audioUrl: audioUrl, // URL file audio đã upload
      timestamp: admin.firestore.FieldValue.serverTimestamp(), // Thời gian tạo
    });

    // Trả về thông tin thành công và URL của audio
    res.status(200).json({
      message: 'Listening exercise added successfully',
      url: audioUrl,
    });
  } catch (error) {
    console.error('Error adding listening exercise:', error);
    res.status(500).json({ error: 'Failed to add listening exercise' });
  }
};

exports.getSpeakingExercises = async (req, res) => {
  try {
    let query = firebase.db.collection('speaking_exercises');

    // Kiểm tra nếu có tham số title trong query, sử dụng để lọc
    if (req.query.title) {
      query = query.where('title', '==', req.query.title);
    }

    const exercisesSnapshot = await query.get();
    
    // Kiểm tra nếu không có bài tập nào
    if (exercisesSnapshot.empty) {
      return res.status(404).json({ error: 'No exercises found' });
    }

    const exercises = exercisesSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(exercises);
  } catch (error) {
    console.error('Error fetching exercises: ', error); // Log lỗi để dễ dàng kiểm tra
    res.status(500).json({ error: 'Failed to fetch speaking exercises', details: error.message });
  }
};


// Add a new speaking exercise
exports.addSpeakingExercise = async (req, res) => {
  const { title, subtitle, sample_sentences } = req.body;

  // Kiểm tra xem có đầy đủ dữ liệu không
  if (!title || !subtitle || !sample_sentences || sample_sentences.length === 0) {
    return res.status(400).json({ error: 'Missing required fields: title, subtitle, and sample_sentences' });
  }

  try {
    // Thêm bài tập speaking vào Firestore
    const exerciseRef = await firebase.db.collection('speaking_exercises').add({
      title,
      subtitle,
      sample_sentences, // Lưu mảng các câu hội thoại mẫu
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
