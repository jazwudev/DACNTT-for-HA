const db = require('../services/firebaseService');
const admin = require('firebase-admin');

// Create a new payment transaction
exports.createPayment = async (req, res) => {
  const { userId, packageId, amount, paymentMethod, transactionId } = req.body;

  try {
    await db.collection('payment_transactions').add({
      userId,
      packageId,
      amount,
      paymentMethod,
      paymentStatus: 'pending', // Default status, will be updated after payment success
      transactionId,
      paymentDate: new Date().toISOString(),
    });

    res.status(201).json({ message: 'Payment transaction created successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to create payment transaction', details: error.message });
  }
};

// Update payment status after successful payment
exports.updatePaymentStatus = async (req, res) => {
  const { transactionId, paymentStatus } = req.body;

  try {
    const paymentRef = await db.collection('payment_transactions').where('transactionId', '==', transactionId).get();

    if (paymentRef.empty) {
      return res.status(404).json({ message: 'Transaction not found' });
    }

    await db.collection('payment_transactions').doc(paymentRef.docs[0].id).update({
      paymentStatus,
    });

    if (paymentStatus === 'success') {
      const paymentData = paymentRef.docs[0].data();
      const { userId, packageId } = paymentData;

      // Create a new subscription after successful payment
      await db.collection('subscriptions').add({
        userId,
        packageId,
        startDate: new Date().toISOString(),
        endDate: new Date(new Date().setFullYear(new Date().getFullYear() + 1)).toISOString(),
        status: 'active',
      });
    }

    res.status(200).json({ message: 'Payment status updated successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to update payment status', details: error.message });
  }
};
