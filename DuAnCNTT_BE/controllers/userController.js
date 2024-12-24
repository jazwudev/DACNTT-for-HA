const firebase = require('../services/firebaseService');
// Get user profile
const getUserProfile = async (req, res) => {
    const userId = req.params.userId; // Lấy userId từ param
    try {
        const userProfile = await firebase.getUserData(userId); // Gọi hàm getUserData
        res.json(userProfile);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

// Update user goals
const updateUserGoals = async (req, res) => {
    const userId = req.user.uid; // Lấy userId từ middleware authenticateUser
    const { goals } = req.body; // Lấy thông tin goals từ body request
    try {
        await firebase.updateGoals(userId, goals); // Gọi hàm updateGoals
        res.json({ message: 'Goals updated successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

module.exports = {
    getUserProfile,
    updateUserGoals
};
