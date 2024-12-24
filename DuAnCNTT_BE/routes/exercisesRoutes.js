const express = require('express');
const upload = require('../services/upload');
const { 
    getListeningExercises, 
    addListeningExercise, 
    getSpeakingExercises, 
    addSpeakingExercise,
    getSimulatedConversation,
    addSimulatedConversations } = require('../controllers/exercisesController');

const router = express.Router();

router.get('/listening-exercises', getListeningExercises);
router.post('/listening-exercises', upload.single('audioFile'), addListeningExercise);
router.get('/speaking-exercises', getSpeakingExercises);
router.post('/speaking-exercises', addSpeakingExercise);
router.get('/simulated-conversations', getSimulatedConversation);
router.post('/simulated-conversations', addSimulatedConversations);

module.exports = router;
