const likeModel = require('../models/likeModel');

exports.like = async (userId, postId) => {
  await likeModel.likePost(userId, postId);
  return { msg: "Post liked ❤️" };
};

exports.unlike = async (userId, postId) => {
  await likeModel.unlikePost(userId, postId);
  return { msg: "Post unliked" };
};

exports.count = async (postId) => {
  const result = await likeModel.getLikesCount(postId);
  return result.rows[0];
};