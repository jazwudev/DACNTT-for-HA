const { admin, database, uploadFileToFirebase } = require('../../services/firebaseService');

class AdminExerciseController {
// Writing
static async addWritingTopic(req, res) {
  try {
    const { id, topic, category } = req.body;

    if (!id || !topic || !category) {
      return res.status(400).json({ error: 'Missing required fields: id, topic, and category' });
    }

    // Kiểm tra xem danh mục có hợp lệ không
    const validCategories = ['academic_writing', 'creative_writing', 'personal_writing'];
    if (!validCategories.includes(category)) {
      return res.status(400).json({ error: 'Invalid category' });
    }

    const newTopic = {
      id,
      topic,
      timestamp: admin.database.ServerValue.TIMESTAMP,
    };

    // Thêm chủ đề vào danh mục tương ứng
    const ref = database.ref(`writing_topics/${category}/${id}`);
    await ref.set(newTopic);

    res.status(201).json({ message: 'Writing topic added successfully', id, category });
  } catch (error) {
    console.error('Error adding writing topic:', error);
    res.status(500).json({ error: 'Failed to add writing topic', details: error.message });
  }
}

static async updateWritingTopic(req, res) {
  try {
    const topicId = req.params.id;
    const { topic, category } = req.body;

    if (!topic || !category) {
      return res.status(400).json({ error: 'Missing required fields: topic and category' });
    }

    // Kiểm tra xem danh mục có hợp lệ không
    const validCategories = ['academic_writing', 'creative_writing', 'personal_writing'];
    if (!validCategories.includes(category)) {
      return res.status(400).json({ error: 'Invalid category' });
    }

    const topicRef = database.ref(`writing_topics/${category}/${topicId}`);
    const snapshot = await topicRef.once('value');
    if (!snapshot.exists()) {
      return res.status(404).json({ error: 'Topic not found' });
    }

    const updatedTopic = {
      id: topicId,
      topic,
      timestamp: admin.database.ServerValue.TIMESTAMP,
    };

    await topicRef.set(updatedTopic);

    res.status(200).json({ message: 'Writing topic updated successfully', id: topicId, category });
  } catch (error) {
    console.error('Error updating writing topic:', error);
    res.status(500).json({ error: 'Failed to update writing topic', details: error.message });
  }
}

// Grammar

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
        const { difficulty, instructions, questions, type } = req.body;

        const exerciseRef = database.ref(`grammar_exercises/${exerciseId}`);
        const snapshot = await exerciseRef.once('value');
        if (!snapshot.exists()) {
          return res.status(404).json({ error: 'Exercise not found' });
        }

        if (!difficulty || !instructions || !type || !questions || !Array.isArray(questions) || questions.length === 0) {
          return res.status(400).json({ error: 'Missing or invalid required fields' });
        }

        for (const question of questions) {
          if (!question.id || !question.answer || !question.part1 || !question.part2) {
            return res.status(400).json({ error: 'Each question must have id, answer, part1, and part2' });
          }
        }

        const updatedExercise = {
          id: exerciseId,
          difficulty,
          instructions,
          type,
          questions,
          timestamp: admin.database.ServerValue.TIMESTAMP,
        };

        await exerciseRef.set(updatedExercise);

        res.status(200).json({ message: 'Grammar exercise updated successfully', id: exerciseId });
      } catch (error) {
        console.error('Error updating grammar exercise:', error);
        res.status(500).json({ error: 'Failed to update grammar exercise', details: error.message });
      }
  }


// Speaking
static async addSpeakingExercise(req, res) {
  try {
      const { title, subtitle, sample_sentences } = req.body;

      if (!title || !subtitle || !sample_sentences || sample_sentences.length === 0) {
          return res.status(400).json({ error: 'Missing required fields: title, subtitle, and sample_sentences' });
      }

      const newExercise = {
          title,
          subtitle,
          sample_sentences,
      };

      const ref = database.ref('speaking_exercises').push();
      await ref.set(newExercise);

      res.status(201).json({ message: 'Speaking exercise added successfully', id: ref.key });
  } catch (error) {
      console.error('Error adding speaking exercise:', error);
      res.status(500).json({ error: 'Failed to add speaking exercise', details: error.message });
  }
}

static async updateSpeakingExercise(req, res) {
  try {
      const exerciseId = req.params.id;
      const { title, subtitle, sample_sentences } = req.body;

      const exerciseRef = database.ref(`speaking_exercises/${exerciseId}`);
      const snapshot = await exerciseRef.once('value');
      if (!snapshot.exists()) {
          return res.status(404).json({ error: 'Exercise not found' });
      }

      if (!title || !subtitle || !sample_sentences || sample_sentences.length === 0) {
          return res.status(400).json({ error: 'Missing required fields: title, subtitle, and sample_sentences' });
      }

      const updatedExercise = {
          title,
          subtitle,
          sample_sentences,
          timestamp: admin.database.ServerValue.TIMESTAMP,
      };

      await exerciseRef.update(updatedExercise);

      res.status(200).json({ message: 'Speaking exercise updated successfully', id: exerciseId });
  } catch (error) {
      console.error('Error updating speaking exercise:', error);
      res.status(500).json({ error: 'Failed to update speaking exercise', details: error.message });
  }
}

// Listening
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