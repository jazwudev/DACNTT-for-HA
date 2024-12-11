const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');

// Get all forums
exports.getForums = async (req, res) => {
  try {
    const forumsSnapshot = await firebase.db.collection('forums').get();
    const forums = forumsSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(forums);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch forums', details: error.message });
  }
};

// Create a new forum post
exports.createForumPost = async (req, res) => {
  const { forumId, userId, content } = req.body;

  try {
    const forumRef = await firebase.db.collection('forums').doc(forumId).get();
    if (!forumRef.exists) {
      return res.status(404).json({ error: 'Forum not found' });
    }

    const newPost = {
      userId,
      content,
      createdAt: new Date().toISOString(),
    };

    await db.collection('forums').doc(forumId).update({
      posts: admin.firestore.FieldValue.arrayUnion(newPost),
    });

    res.status(200).json({ message: 'Post created successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to create post', details: error.message });
  }
};
