const express = require('express');
const router = express.Router();
const multer = require('multer');

// Multer configuration for temporary file uploads
const upload = multer({ dest: 'uploads/' });

// Import controllers
const { 
    getListeningExercises, 
    addListeningExercise, 
    getSpeakingExercises, 
    addSpeakingExercise,
    getSimulatedConversation,
    addSimulatedConversations 
} = require('../controllers/exercisesController');

// Listening exercises routes
router.get('/listening-exercises', getListeningExercises);
router.post('/listening-exercises', upload.single('audio'), addListeningExercise);

// Speaking exercises routes
router.get('/speaking-exercises', getSpeakingExercises);
router.post('/speaking-exercises', addSpeakingExercise);

// Simulated conversations routes
router.get('/simulated-conversations', getSimulatedConversation);
router.post('/simulated-conversations', addSimulatedConversations);

module.exports = router;
