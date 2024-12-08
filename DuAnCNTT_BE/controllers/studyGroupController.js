const db = require('../services/firebaseService');
const admin = require('firebase-admin');

// Get all study groups
exports.getStudyGroups = async (req, res) => {
  try {
    const groupsSnapshot = await db.collection('study_groups').get();
    const groups = groupsSnapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data(),
    }));

    res.status(200).json(groups);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch study groups', details: error.message });
  }
};

// Create a new study group
exports.createStudyGroup = async (req, res) => {
  const { groupName, description, createdBy } = req.body;

  try {
    const groupRef = await db.collection('study_groups').add({
      groupName,
      description,
      createdBy,
      members: [createdBy],
      createdAt: new Date().toISOString(),
    });

    res.status(201).json({ message: 'Study group created', id: groupRef.id });
  } catch (error) {
    res.status(500).json({ error: 'Failed to create study group', details: error.message });
  }
};

// Add a user to a study group
exports.addMemberToGroup = async (req, res) => {
  const { groupId, userId } = req.body;

  try {
    const groupRef = await db.collection('study_groups').doc(groupId).get();
    if (!groupRef.exists) {
      return res.status(404).json({ error: 'Study group not found' });
    }

    const groupData = groupRef.data();
    if (!groupData.members.includes(userId)) {
      groupData.members.push(userId);
      await db.collection('study_groups').doc(groupId).update({
        members: groupData.members,
      });

      res.status(200).json({ message: 'User added to group' });
    } else {
      res.status(400).json({ message: 'User is already a member of the group' });
    }
  } catch (error) {
    res.status(500).json({ error: 'Failed to add member to group', details: error.message });
  }
};
