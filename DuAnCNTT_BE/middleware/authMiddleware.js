const admin = require('firebase-admin');

const authenticateUser = async (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1]; // Lấy token từ header

  if (!token) {
    return res.status(401).json({ message: 'Token is required' });
  }

  try {
    const decodedToken = await admin.auth().verifyIdToken(token);
    req.user = decodedToken;  // Lưu thông tin người dùng đã xác thực
    next();  // Tiếp tục xử lý yêu cầu
  } catch (error) {
    return res.status(401).json({ message: 'Invalid or expired token', error });
  }
};

module.exports = {authenticateUser}
