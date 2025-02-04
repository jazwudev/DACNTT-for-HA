const { admin, database } = require('../../services/firebaseService');

class PersonalizedController {
    static async addLearningHistory(userId, lessonType, lessonId, score, duration) {
        const historyRef = database.ref(`learningHistory/${userId}`);
        const newHistory = {
            lessonType: lessonType,
            lessonId: lessonId,
            timestamp: new Date().toISOString(),
            score: score,
            duration: duration
        };
        await historyRef.push(newHistory);
    }

    static async getLearningHistory(userId) {
        const historyRef = database.ref(`learningHistory/${userId}`);
        const snapshot = await historyRef.once('value');
        const history = snapshot.val();

        if (!history) {
            console.log('No learning history found for this user.');
            return [];
        }

        const historyArray = Object.keys(history).map(key => ({
            historyId: key,
            ...history[key]
        }));

        return historyArray;
    }

    
}

module.exports = PersonalizedController;