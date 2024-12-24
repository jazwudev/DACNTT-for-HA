// Get leaderboard
exports.getLeaderboard = async (req, res) => {
  try {
    const leaderboardSnapshot = await firebase.db.collection('leaderboard')
      .orderBy('score', 'desc')
      .limit(10)
      .get();

    const leaderboard = leaderboardSnapshot.docs.map(doc => doc.data());

    res.status(200).json(leaderboard);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch leaderboard', details: error.message });
  }
};

// Update leaderboard
exports.updateLeaderboard = async (req, res) => {
  const { userId, score } = req.body;

  try {
    await firebase.db.collection('leaderboard').doc(userId).set(
      { score },
      { merge: true },
    );

    res.status(200).json({ message: 'Leaderboard updated successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update leaderboard', details: error.message });
  }
};
