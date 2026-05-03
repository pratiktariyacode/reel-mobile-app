const commentModel = require('../models/commentModel');

// add comment
exports.add = async (userId, postId, comment) => {
  const result = await commentModel.addComment(userId, postId, comment);
  return result.rows[0];
};

// get comments
exports.get = async (postId) => {
  const result = await commentModel.getComments(postId);
  return result.rows;
};

// delete comment
exports.remove = async (commentId, userId) => {
  await commentModel.deleteComment(commentId, userId);
  return { msg: "Comment deleted" };
};