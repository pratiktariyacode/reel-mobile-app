const userModel = require('../models/userModel');

// ✅ Get profile
exports.getUserProfile = async (userId) => {
  const result = await userModel.getUserById(userId);

  if (result.rows.length === 0) {
    throw new Error('User not found');
  }

  return result.rows[0];
};