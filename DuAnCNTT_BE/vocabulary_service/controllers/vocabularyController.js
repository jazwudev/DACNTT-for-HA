const { admin, database } = require('../../services/firebaseService');

class VocabController {
    static async getVocabulary(req, res) {
        const { topic, level } = req.query;

        try {
            const vocabRef = database.ref('vocabularies');
            const vocabSnapshot = await vocabRef.once('value');
            const allVocab = vocabSnapshot.val() || {};

            const vocabList = Object.keys(allVocab)
                .filter(key => {
                    const vocab = allVocab[key];
                    return (!topic || vocab.topic === topic) &&
                           (!level || vocab.level === level);
                })
                .map(key => ({
                    id: key,
                    ...allVocab[key]
                }));

            res.status(200).json(vocabList);
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to fetch vocabularies', 
                details: error.message 
            });
        }
    }

    static async addVocabulary(req, res) {
        const { word, topic, level, pronunciation, meaning, examples } = req.body;

        try {
            const vocabRef = database.ref('vocabularies').push();
            await vocabRef.set({
                word,
                topic,
                level,
                pronunciation,
                meaning,
                examples,
                createdAt: admin.database.ServerValue.TIMESTAMP
            });

            res.status(201).json({ 
                message: 'Vocabulary added', 
                id: vocabRef.key 
            });
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to add vocabulary', 
                details: error.message 
            });
        }
    }

    static async updateVocabulary(req, res) {
        const { id } = req.params;
        const updates = req.body;

        try {
            const vocabRef = database.ref(`vocabularies/${id}`);
            const vocabSnapshot = await vocabRef.once('value');

            if (!vocabSnapshot.exists()) {
                return res.status(404).json({ message: 'Vocabulary not found' });
            }

            await vocabRef.update({
                ...updates,
                updatedAt: admin.database.ServerValue.TIMESTAMP
            });

            res.status(200).json({ 
                message: 'Vocabulary updated successfully' 
            });
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to update vocabulary', 
                details: error.message 
            });
        }
    }

    static async deleteVocabulary(req, res) {
        const { id } = req.params;

        try {
            const vocabRef = database.ref(`vocabularies/${id}`);
            const vocabSnapshot = await vocabRef.once('value');

            if (!vocabSnapshot.exists()) {
                return res.status(404).json({ message: 'Vocabulary not found' });
            }

            await vocabRef.remove();
            res.status(200).json({ 
                message: 'Vocabulary deleted successfully' 
            });
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to delete vocabulary', 
                details: error.message 
            });
        }
    }

    static async getFavoriteVocabulary(req, res) {
        const userId = req.user.uid;

        try {
            const favRef = database.ref(`favorites/${userId}`);
            const favSnapshot = await favRef.once('value');
            const favorites = favSnapshot.val() || {};

            const favoritesList = await Promise.all(
                Object.keys(favorites).map(async (favId) => {
                    const vocabRef = database.ref(`vocabularies/${favorites[favId].vocabId}`);
                    const vocabSnapshot = await vocabRef.once('value');
                    
                    return {
                        id: favId,
                        ...favorites[favId],
                        vocabulary: vocabSnapshot.val()
                    };
                })
            );

            res.status(200).json(favoritesList);
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to fetch favorite vocabularies', 
                details: error.message 
            });
        }
    }

    static async addToFavorites(req, res) {
        const userId = req.user.uid;
        const { vocabId } = req.body;

        try {
            const favRef = database.ref(`favorites/${userId}`);
            const existingFavSnapshot = await favRef
                .orderByChild('vocabId')
                .equalTo(vocabId)
                .once('value');

            if (existingFavSnapshot.exists()) {
                return res.status(400).json({ 
                    message: 'Vocabulary already in favorites' 
                });
            }

            const newFavRef = favRef.push();
            await newFavRef.set({
                vocabId,
                addedAt: admin.database.ServerValue.TIMESTAMP,
            });

            res.status(201).json({ 
                message: 'Vocabulary added to favorites',
                id: newFavRef.key
            });
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to add to favorites', 
                details: error.message 
            });
        }
    }

    static async removeFromFavorites(req, res) {
        const { id } = req.params;
        const userId = req.user.uid;

        try {
            const favRef = database.ref(`favorites/${userId}/${id}`);
            const favSnapshot = await favRef.once('value');
            
            if (!favSnapshot.exists()) {
                return res.status(404).json({ 
                    message: 'Favorite not found' 
                });
            }

            await favRef.remove();
            
            res.status(200).json({ 
                message: 'Vocabulary removed from favorites' 
            });
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to remove from favorites', 
                details: error.message 
            });
        }
    }
}

module.exports = VocabController;
