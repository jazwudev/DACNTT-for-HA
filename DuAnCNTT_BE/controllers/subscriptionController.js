const db = require('../services/firebaseService');
const admin = require('firebase-admin');

// Get user's active subscription
exports.getUserSubscription = async (req, res) => {
  const { userId } = req.params;

  try {
    const subscriptionRef = await db.collection('subscriptions')
      .where('userId', '==', userId)
      .where('status', '==', 'active')
      .get();

    if (subscriptionRef.empty) {
      return res.status(404).json({ message: 'No active subscription found for this user' });
    }

    const subscription = subscriptionRef.docs.map(doc => doc.data())[0];
    res.status(200).json(subscription);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch subscription', details: error.message });
  }
};

// Create a new subscription
exports.createSubscription = async (req, res) => {
  const { userId, packageId, startDate, endDate } = req.body;

  try {
    await db.collection('subscriptions').add({
      userId,
      packageId,
      startDate,
      endDate,
      status: 'active',
    });

    res.status(201).json({ message: 'Subscription created successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to create subscription', details: error.message });
  }
};

// Cancel subscription
exports.cancelSubscription = async (req, res) => {
  const { userId, packageId } = req.body;

  try {
    const subscriptionRef = await db.collection('subscriptions')
      .where('userId', '==', userId)
      .where('packageId', '==', packageId)
      .where('status', '==', 'active')
      .get();

    if (subscriptionRef.empty) {
      return res.status(404).json({ message: 'No active subscription found' });
    }

    await db.collection('subscriptions').doc(subscriptionRef.docs[0].id).update({
      status: 'canceled',
    });

    res.status(200).json({ message: 'Subscription canceled successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to cancel subscription', details: error.message });
  }
};
