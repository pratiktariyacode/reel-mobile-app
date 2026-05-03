const authService = require('../services/authService');
const uploadToCloud = require('../utils/uploadToCloud');

// ✅ Register
exports.register = async (req, res) => {
  try {
    const { email, password, username, bio } = req.body;
    let profile_pic = req.body.profile_pic; // Default to body if provided as string

    if (req.file) {
      const result = await uploadToCloud(req.file.buffer);
      profile_pic = result.secure_url;
    }

    const data = await authService.registerUser(email, password, username, profile_pic, bio);

    res.status(201).json(data);
  } catch (err) {
    res.status(400).json({ msg: err.message });
  }
};

// ✅ Login
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    const data = await authService.loginUser(email, password);

    res.json(data);
  } catch (err) {
    res.status(400).json({ msg: err.message });
  }
};