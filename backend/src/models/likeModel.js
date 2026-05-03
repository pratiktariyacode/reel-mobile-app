const { pool } = require('../config/db');

// like post
exports.likePost = (userId, postId) => {
  return pool.query(
    `INSERT INTO likes (user_id, post_id)
     VALUES ($1, $2)
     ON CONFLICT DO NOTHING`,
    [userId, postId]
  );
};

// unlike post
exports.unlikePost = (userId, postId) => {
  return pool.query(
    `DELETE FROM likes
     WHERE user_id=$1 AND post_id=$2`,
    [userId, postId]
  );
};

// get like count
exports.getLikesCount = (postId) => {
  return pool.query(
    `SELECT COUNT(*) FROM likes WHERE post_id=$1`,
    [postId]
  );
};