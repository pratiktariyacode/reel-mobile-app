const { pool } = require('../config/db');

// add comment
exports.addComment = (userId, postId, comment) => {
  return pool.query(
    `INSERT INTO comments (user_id, post_id, comment)
     VALUES ($1, $2, $3)
     RETURNING *`,
    [userId, postId, comment]
  );
};

// get comments of post
exports.getComments = (postId) => {
  return pool.query(
    `SELECT comments.*, users.username, users.profile_pic
     FROM comments
     JOIN users ON users.id = comments.user_id
     WHERE post_id=$1
     ORDER BY comments.created_at ASC`,
    [postId]
  );
};

// delete comment
exports.deleteComment = (commentId, userId) => {
  return pool.query(
    `DELETE FROM comments
     WHERE id=$1 AND user_id=$2`,
    [commentId, userId]
  );
};