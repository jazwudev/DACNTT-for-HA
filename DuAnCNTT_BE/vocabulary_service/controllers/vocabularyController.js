const { admin, database } = require('../../services/firebaseService');
const axios = require('axios');
class VocabController {
    static async getVocabulary(req, res) {
        try {
            const page = parseInt(req.query.page) || 1;
            const limit = parseInt(req.query.limit) || 10;
            const startAt = (page - 1) * limit;
            const endAt = startAt + limit;
    
            const vocabRef = database.ref('words');
            const vocabSnapshot = await vocabRef.once('value');
            const allVocab = vocabSnapshot.val() || {};
    
            // Get unique categories with pagination
            const uniqueCategories = Object.keys(allVocab)
                .map(key => allVocab[key].category)
                .filter(category => category && category !== 'unknown')
                .filter((value, index, self) => self.indexOf(value) === index)
                .slice(startAt, endAt);
    
            res.status(200).json({
                categories: uniqueCategories,
                hasMore: endAt < uniqueCategories.length
            });
        } catch (error) {
            res.status(500).json({ 
                error: 'Failed to fetch categories', 
                details: error.message,
            });
        }
    }
    
    
    static async getVocabularyByCategory(req, res) {
        const { category } = req.params;
        const limit = parseInt(req.query.limit) || 10;
        const startAfter = req.query.startAfter; 
    
        try {
            const db = admin.database();
            const vocabRef = db.ref('words');
    
            let query = vocabRef
                .orderByChild('category')
                .equalTo(category);
    
            if (startAfter) {
                // Fetch the start point first
                const startPointRef = vocabRef.child(startAfter);
                const startPointSnapshot = await startPointRef.once('value');
                
                if (!startPointSnapshot.exists()) {
                    return res.status(400).json({ message: 'Invalid startAfter key' });
                }
    
                // Create a query that starts after the last item's category and key
                query = vocabRef
                    .orderByChild('category')
                    .startAfter(
                        startPointSnapshot.val().category, 
                        startAfter
                    )
                    .limitToFirst(limit);
            } else {
                // If no startAfter, just limit the first results
                query = query.limitToFirst(limit);
            }
    
            const snapshot = await query.once('value');
    
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'No vocabulary found for this category' });
            }
    
            // Convert snapshot to array
            const vocabList = snapshot.val();
            const vocabArray = Object.keys(vocabList).map(key => ({
                id: key,
                ...vocabList[key]
            }));
    
            // Determine the last key for pagination
            const lastKey = vocabArray.length > 0 
                ? vocabArray[vocabArray.length - 1].id 
                : null;
    
            res.status(200).json({
                data: vocabArray,
                lastKey: lastKey,
            });
        } catch (error) {
            console.error(error);
            res.status(500).json({ message: 'Server Error', error: error.message });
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

    static async DictionaryApi(req, res) {
        try {
            const word = req.params.word;
    
            // Gọi API từ dictionaryapi.dev
            const response = await axios.get(`https://api.dictionaryapi.dev/api/v2/entries/en/${word}`);
    
            // Kiểm tra dữ liệu trả về
            if (!response.data || response.data.length === 0) {
                throw new Error('No data found');
            }
    
            const wordData = response.data[0];
    
            // Xử lý dữ liệu trả về
            const result = {
                word: wordData.word || 'N/A',
                phonetic: wordData.phonetic || 'N/A',
                meanings: wordData.meanings
                    ? wordData.meanings.map(meaning => ({
                        partOfSpeech: meaning.partOfSpeech || 'N/A',
                        definitions: meaning.definitions
                            ? meaning.definitions.map(def => def.definition || 'N/A')
                            : []
                    }))
                    : []
            };
    
            res.json(result);
    
        } catch (error) {
            // Kiểm tra lỗi từ phía API hoặc lỗi khác
            if (error.response && error.response.status === 404) {
                res.status(404).json({ error: 'Từ không tìm thấy' });
            } else {
                res.status(500).json({ error: 'Lỗi máy chủ hoặc API không hoạt động' });
            }
        }
    }
    
}

module.exports = VocabController;
