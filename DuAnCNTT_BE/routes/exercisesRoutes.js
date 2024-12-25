const express = require('express');
const router = express.Router();

const { upload } = require('../services/firebaseService');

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
router.post('/listening-exercises', upload.single('audioFile'), addListeningExercise);

// Speaking exercises routes
router.get('/speaking-exercises', getSpeakingExercises);
router.post('/speaking-exercises', upload.single('audioFile'), addSpeakingExercise);

// Simulated conversations routes
router.get('/simulated-conversations', getSimulatedConversation);
router.post('/simulated-conversations', addSimulatedConversations);

module.exports = router;
