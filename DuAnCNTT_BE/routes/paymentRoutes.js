const express = require('express');
const { createPayment, updatePaymentStatus } = require('../controllers/paymentController');

const router = express.Router();

router.post('/create', createPayment); // Tạo giao dịch thanh toán
router.post('/update-status', updatePaymentStatus); // Cập nhật trạng thái thanh toán

module.exports = router;
