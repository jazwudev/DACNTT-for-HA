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

    static async updateUserProfile(req, res) {
        try {
            const { userId, displayName, level, learningGoals, preferredTopics, preferredLearningStyle } = req.body;

            if (!userId) {
                return res.status(400).json({ message: 'Missing userId' });
            }

            const profileRef = database.ref(`users/${userId}/`);
            const profileData = {
                displayName: displayName || null,
                level: level || null,
                learningGoals: learningGoals || [],
                preferredTopics: preferredTopics || [],
                preferredLearningStyle: preferredLearningStyle || null,
                updatedAt: new Date().toISOString()
            };

            await profileRef.update(profileData);
            return res.status(200).json({ message: 'User profile updated successfully' });
        } catch (error) {
            console.error('Error updating user profile:', error);
            return res.status(500).json({ message: 'Internal Server Error' });
        }
    }

    static async getPersonalizedRecommendations(req, res) {
        try {
            const { userId } = req.params;
            if (!userId) {
                return res.status(400).json({ message: 'Missing userId' });
            }

            const profileRef = database.ref(`users/${userId}/`);
            const profileSnapshot = await profileRef.once('value');
            const profile = profileSnapshot.val();

            if (!profile) {
                return res.status(404).json({ message: 'User profile not found' });
            }

            const recommendedLessons = await generateRecommendedLessons(profile);

            return res.status(200).json({ recommendations: recommendedLessons });
        } catch (error) {
            console.error('Error fetching personalized recommendations:', error);
            return res.status(500).json({ message: 'Internal Server Error' });
        }
    }
}

async function generateRecommendedLessons(profile) {
    const { level, learningGoals, preferredTopics, preferredLearningStyle } = profile;

    let lessonsSnapshot = await database.ref('lessons').once('value');
    let lessonsData = lessonsSnapshot.val() || {};
    let potentialLessons = Object.values(lessonsData);

    if (level) {
        potentialLessons = potentialLessons.filter(lesson => lesson.level === level);
    }

    if (learningGoals && learningGoals.length > 0) {
        potentialLessons = potentialLessons.filter(lesson => {
            if (!lesson.tags) return false;
            return learningGoals.some(goal => lesson.tags.includes(goal));
        });
    }

    if (preferredTopics && preferredTopics.length > 0) {
        potentialLessons = potentialLessons.filter(lesson => {
            if (!lesson.tags) return false;
            return preferredTopics.some(topic => lesson.tags.includes(topic));
        });
    }

    if (preferredLearningStyle) {
        potentialLessons = potentialLessons.filter(lesson => lesson.learningStyle === preferredLearningStyle);
    }

    return potentialLessons.slice(0, 5);
}

module.exports = PersonalizedController;
