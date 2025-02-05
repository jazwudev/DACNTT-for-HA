const { admin, database } = require('../../services/firebaseService');

class PersonalizedController {
    static async addLearningHistory(req, res) {
        try {
            const { userId, lessonType, lessonId, score, duration } = req.body;

            if (!userId || !lessonType || !lessonId || score === undefined || duration === undefined) {
                return res.status(400).json({ message: 'Missing required fields' });
            }

            const historyRef = database.ref(`learningHistory/${userId}`);
            const newHistory = {
                lessonType,
                lessonId,
                timestamp: new Date().toISOString(),
                score,
                duration
            };

            await historyRef.push(newHistory);
            return res.status(201).json({ message: 'Learning history added successfully' });

        } catch (error) {
            console.error('Error adding learning history:', error);
            return res.status(500).json({ message: 'Internal Server Error' });
        }
    }

    static async getLearningHistory(req, res) {
        try {
            const { userId } = req.params;
            const historyRef = database.ref(`learningHistory/${userId}`);
            const snapshot = await historyRef.once('value');
            const history = snapshot.val();

            if (!history) {
                return res.status(404).json({ message: 'No learning history found' });
            }

            const historyArray = Object.keys(history).map(key => ({
                historyId: key,
                ...history[key]
            }));

            return res.status(200).json(historyArray);

        } catch (error) {
            console.error('Error fetching learning history:', error);
            return res.status(500).json({ message: 'Internal Server Error' });
        }
    }
}

module.exports = PersonalizedController;
