const { pool } = require('../config/db');

exports.createPost = (userId, media_url, caption, thumbnail_url, media_type = 'video') => {
  return pool.query(
    `INSERT INTO posts (user_id, video_url, caption, thumbnail_url, media_type)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING *`,
    [userId, media_url, caption, thumbnail_url, media_type]
  );
};

exports.getPosts = (currentUserId) => {
  return pool.query(
    `SELECT posts.*, users.email, users.username, users.profile_pic,
            (SELECT COUNT(*) FROM likes WHERE post_id = posts.id) :: INTEGER as like_count,
            (SELECT COUNT(*) FROM comments WHERE post_id = posts.id) :: INTEGER as comment_count,
            EXISTS(SELECT 1 FROM likes WHERE post_id = posts.id AND user_id = $1) as is_liked
     FROM posts
     JOIN users ON posts.user_id = users.id
     ORDER BY posts.created_at DESC`,
    [currentUserId]
  );
};


// 🔥 FEED WITH PAGINATION
exports.getFeed = (userId, limit, offset) => {
  return pool.query(
    `
    SELECT posts.*, users.email, users.username, users.profile_pic,
           (SELECT COUNT(*) FROM likes WHERE post_id = posts.id) :: INTEGER as like_count,
           (SELECT COUNT(*) FROM comments WHERE post_id = posts.id) :: INTEGER as comment_count,
           EXISTS(SELECT 1 FROM likes WHERE post_id = posts.id AND user_id = $1) as is_liked
    FROM posts
    JOIN users ON users.id = posts.user_id
    WHERE posts.user_id = $1
       OR posts.user_id IN (
          SELECT following_id
          FROM followers
          WHERE follower_id = $1
       )
    ORDER BY posts.created_at DESC
    LIMIT $2 OFFSET $3
    `,
    [userId, limit, offset]
  );
};


exports.deletePost = (postId, userId) => {
  return pool.query(`DELETE FROM posts WHERE id = $1 AND user_id = $2 RETURNING *`, [postId, userId]);
};

exports.updatePost = (postId, userId, caption) => {
  return pool.query(`UPDATE posts SET caption = $1 WHERE id = $2 AND user_id = $3 RETURNING *`, [caption, postId, userId]);
};