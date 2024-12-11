const firebase = require('../services/firebaseService');
const admin = require('firebase-admin');

const getCourses = async (req, res) => {
    try {
        const coursesSnapshot = await firebase.db.collection('courses').get();
        const courses = coursesSnapshot.docs.map(doc => ({
          id: doc.id,
          ...doc.data(),
        }));
        res.status(200).json(courses);
      } catch (error) {
        res.status(500).json({ error: 'Failed to fetch courses', details: error.message });
      }
}

const addCourse = async (req, res) => {
  const { name, description, level, duration, price, lessons } = req.body;

  try {
    const courseRef = firebase.db.collection('courses').doc();

    await courseRef.set({
      name: name,
      description: description,
      level: level,
      duration: duration,
      price: price,
      lessons: lessons,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    res.status(201).json({ message: 'Course added successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to add course', details: error.message });
  }
};


module.exports = {
    getCourses,
    addCourse
}