const followModel = require('../models/followModel');

exports.follow = async (followerId, followingId) => {
  await followModel.followUser(followerId, followingId);
  return { msg: "Followed successfully" };
};

exports.unfollow = async (followerId, followingId) => {
  await followModel.unfollowUser(followerId, followingId);
  return { msg: "Unfollowed successfully" };
};

exports.followers = async (userId) => {
  const result = await followModel.getFollowers(userId);
  return result.rows;
};

exports.following = async (userId) => {
  const result = await followModel.getFollowing(userId);
  return result.rows;
};