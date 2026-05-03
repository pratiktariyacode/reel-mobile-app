const userModel = require('../models/userModel');
const { hashPassword, comparePassword } = require('../utils/hashPassword');
const generateToken = require('../utils/generateToken');

// ✅ Register
exports.registerUser = async (email, password, username, profile_pic, bio) => {
  if (!email || !password) {
    throw new Error('Email and password required');
  }

  const existing = await userModel.getUserByEmail(email);

  if (existing.rows.length > 0) {
    throw new Error('User already exists');
  }

  const hashed = await hashPassword(password);

  const result = await userModel.createUser(email, hashed, username, profile_pic, bio);

  const user = result.rows[0];

  const token = generateToken(user);

  return { user, token };
};

// ✅ Login
exports.loginUser = async (email, password) => {
  if (!email || !password) {
    throw new Error('Email and password required');
  }

  const result = await userModel.getUserByEmail(email);

  if (result.rows.length === 0) {
    throw new Error('User not found');
  }

  const user = result.rows[0];

  const isMatch = await comparePassword(password, user.password);

  if (!isMatch) {
    throw new Error('Invalid password');
  }

  const token = generateToken(user);

  return {
    user: {
      id: user.id,
      email: user.email,
      username: user.username,
      profile_pic: user.profile_pic,
      bio: user.bio,
      created_at: user.created_at
    },
    token
  };
};