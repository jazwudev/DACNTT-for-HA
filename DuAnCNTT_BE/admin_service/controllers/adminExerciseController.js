const { admin, database, uploadFileToFirebase } = require('../../services/firebaseService');

class AdminExerciseController {
    static async addListeningExercise(req, res) {
        try {
          if (!req.file) {
            return res.status(400).json({ error: 'No file uploaded' });
          }
    
          const audioUrl = await uploadFileToFirebase(req.file);
    
          const newExercise = {
            title: req.body.title,
            level: req.body.level,
            transcript: req.body.transcript,
            questions: req.body.questions,
            audioUrl: audioUrl,
            timestamp: admin.database.ServerValue.TIMESTAMP,
          };
    
          const ref = database.ref('listening_exercises').push();
          await ref.set(newExercise);
    
          res.status(200).json({
            message: 'Listening exercise added successfully',
            url: audioUrl,
          });
        } catch (error) {
          console.error('Error adding listening exercise:', error);
          res.status(500).json({ error: 'Failed to add listening exercise' });
        }
      }


      static async addSpeakingExercise(req, res) {
        const { title, subtitle, sample_sentences, favorite } = req.body;
    
        if (!title || !subtitle || !sample_sentences || sample_sentences.length === 0) {
          return res.status(400).json({ error: 'Missing required fields: title, subtitle, and sample_sentences' });
        }
    
        try {
          const newExercise = {
            title,
            subtitle,
            sample_sentences,
            favorite,
          };
    
          const ref = database.ref('speaking_exercises').push();
          await ref.set(newExercise);
    
          res.status(201).json({ message: 'Speaking exercise added', id: ref.key });
        } catch (error) {
          console.error('Error adding speaking exercise:', error);
          res.status(500).json({ error: 'Failed to add speaking exercise', details: error.message });
        }
      }
    
      static async addSimulatedConversations(req, res) {
        try {
          const { title, participants, script } = req.body;
          const newConversation = { title, participants, script, createdAt: new Date() };
          
          const ref = database.ref('simulatedConversations').push();
          await ref.set(newConversation);
    
          res.status(201).json({ id: ref.key, message: 'Simulated conversation added successfully!' });
        } catch (error) {
          console.error('Error adding simulated conversation:', error);
          res.status(500).json({ error: error.message });
        }
      }
}

module.exports = AdminExerciseController;