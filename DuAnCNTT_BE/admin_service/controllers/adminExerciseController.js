const { admin, database, uploadFileToFirebase } = require('../../services/firebaseService');

class AdminExerciseController {
  static async addGrammarExercise(req, res) {
    try {
        const { instructions, questions, type, id } = req.body;

        if (!id || !instructions || !questions || questions.length === 0 || !type) {
            return res.status(400).json({ error: 'Missing required fields: id, instructions, questions, and type' });
        }

        for (const question of questions) {
            if (!question.id || !question.answer || !question.part1 || !question.part2) {
                return res.status(400).json({ error: 'Each question must have id, answer, part1, and part2' });
            }
        }

        const newExercise = {
            id,
            instructions,
            questions,
            type,
            timestamp: admin.database.ServerValue.TIMESTAMP,
        };

        const ref = database.ref(`grammar_exercises/${id}`);
        await ref.set(newExercise);

        res.status(201).json({ message: 'Grammar exercise added successfully', id });
    } catch (error) {
        console.error('Error adding grammar exercise:', error);
        res.status(500).json({ error: 'Failed to add grammar exercise', details: error.message });
    }
}


static async updateGrammarExercise(req, res) {
  try {
      const exerciseId = req.params.id;
      const { exercises } = req.body;

      const exerciseRef = database.ref(`grammar_exercises/${exerciseId}`);
      const snapshot = await exerciseRef.once('value');
      if (!snapshot.exists()) {
          return res.status(404).json({ error: 'Exercise not found' });
      }

      if (!exercises || exercises.length === 0) {
          return res.status(400).json({ error: 'Missing required fields: exercises' });
      }

      for (const exercise of exercises) {
          if (!exercise.id || !exercise.instructions || !exercise.type || !exercise.questions || exercise.questions.length === 0) {
              return res.status(400).json({ error: 'Each exercise must have id, instructions, type, and at least one question' });
          }

          for (const question of exercise.questions) {
              if (!question.id || !question.answer) {
                  return res.status(400).json({ error: 'Each question must have id and answer' });
              }
          }
      }

      const updatedExercise = {
          exercises,
          timestamp: admin.database.ServerValue.TIMESTAMP,
      };

      await exerciseRef.update(updatedExercise);

      res.status(200).json({ message: 'Grammar exercise updated successfully', id: exerciseId });
  } catch (error) {
      console.error('Error updating grammar exercise:', error);
      res.status(500).json({ error: 'Failed to update grammar exercise', details: error.message });
  }
}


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
      static async deleteExercise(req, res) {
        try {
            const exerciseId = req.params.id;
            const skill = req.params.skill;
            
            let exerciseRef;
    
            switch (skill) {
                case 'listening':
                    exerciseRef = database.ref(`listening_exercises/${exerciseId}`);
                    break;
                case 'reading':
                    exerciseRef = database.ref(`reading_exercises/${exerciseId}`);
                    break;
                case 'grammar':
                    exerciseRef = database.ref(`grammar_exercises/${exerciseId}`);
                    break;
                case 'speaking':
                    exerciseRef = database.ref(`speaking_exercises/${exerciseId}`);
                    break;
                case 'writing':
                    exerciseRef = database.ref(`writing_topics/${exerciseId}`);
                    break;
                default:
                    return res.status(400).json({ message: 'Invalid skill type' });
            }
    
            const snapshot = await exerciseRef.once('value');
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'Exercise not found' });
            }
    
            await exerciseRef.remove();
    
            res.status(200).json({ message: 'Exercise deleted successfully' });
        } catch (error) {
            console.error('Error deleting exercise:', error);
            res.status(500).json({ message: 'Internal server error' });
        }
    }
}

module.exports = AdminExerciseController;