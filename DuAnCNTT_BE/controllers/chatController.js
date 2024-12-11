const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');

// Get chat history between user and native speaker
exports.getChatHistory = async (req, res) => {
  const { userId, nativeSpeakerId } = req.params;

  try {
    const chatRef = await firebase.db.collection('chats')
      .where('userId', '==', userId)
      .where('nativeSpeakerId', '==', nativeSpeakerId)
      .get();

    const chat = chatRef.docs.map(doc => doc.data());

    res.status(200).json(chat);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch chat history', details: error.message });
  }
};

// Send a message to a native speaker
exports.sendMessage = async (req, res) => {
  const { userId, nativeSpeakerId, message } = req.body;

  try {
    let chatRef = await firebase.db.collection('chats')
      .where('userId', '==', userId)
      .where('nativeSpeakerId', '==', nativeSpeakerId)
      .get();

    if (chatRef.empty) {
      // Create a new chat session if none exists
      chatRef = await db.collection('chats').add({
        userId,
        nativeSpeakerId,
        messages: [{
          senderId: userId,
          message,
          timestamp: new Date().toISOString(),
        }],
      });
    } else {
      const chatData = chatRef.docs[0].data();
      chatData.messages.push({
        senderId: userId,
        message,
        timestamp: new Date().toISOString(),
      });

      await db.collection('chats').doc(chatRef.docs[0].id).update({
        messages: chatData.messages,
      });
    }

    res.status(200).json({ message: 'Message sent successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to send message', details: error.message });
  }
};
