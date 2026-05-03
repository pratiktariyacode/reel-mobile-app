const userModel = require('../models/userModel');

exports.getProfile = async (req, res) => {
  try {
    const userId = req.params.id || req.user.id;
    const userRes = await userModel.getUserById(userId);
    if (userRes.rows.length === 0) return res.status(404).json({ msg: "User not found" });

    const statsRes = await userModel.getStats(userId);
    const followRes = await userModel.isFollowing(req.user.id, userId);

    res.json({
      ...userRes.rows[0],
      stats: statsRes.rows[0],
      is_following: followRes.rows.length > 0
    });
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.updateProfile = async (req, res) => {
  try {
    const { username, bio, profile_pic } = req.body;
    const result = await userModel.updateProfile(req.user.id, username, bio, profile_pic);
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.searchUsers = async (req, res) => {
    try {
        const { query } = req.query;
        const result = await userModel.searchUsers(query);
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ msg: err.message });
    }
};
