const followService = require('../services/followService');

exports.followUser = async (req, res) => {
  try {
    const result = await followService.follow(req.user.id, req.params.id);
    res.json(result);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.unfollowUser = async (req, res) => {
  try {
    const result = await followService.unfollow(req.user.id, req.params.id);
    res.json(result);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.getFollowers = async (req, res) => {
  try {
    const data = await followService.followers(req.params.id);
    res.json(data);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.getFollowing = async (req, res) => {
  try {
    const data = await followService.following(req.params.id);
    res.json(data);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};