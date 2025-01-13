const express = require('express');
const router = express.Router();

const { upload } = require('../../services/firebaseService');

const ExerciseController = require('../controllers/exerciseController')

router.get('/grammar-exercises', ExerciseController.getGrammarExercises);

router.get('/writing-exercises', ExerciseController.getWritingExercises);

router.get('/listening-exercises', ExerciseController.getListeningExercises);
router.post('/listening-exercises', upload.single('audioFile'), ExerciseController.addListeningExercise);

router.get('/speaking-exercises', ExerciseController.getSpeakingExercises);
router.post('/speaking-exercises', ExerciseController.addSpeakingExercise);

router.get('/simulated-conversations', ExerciseController.getSimulatedConversation);
router.post('/simulated-conversations', ExerciseController.addSimulatedConversations);

router.get('/reading-exercises', ExerciseController.getReadingExercises);
router.get('/reading-exercises/:id', ExerciseController.getReadingExerciseById);

router.post('/analyze-sentiment', ExerciseController.AnalyzeSentiment);

module.exports = router;