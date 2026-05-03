const { pool } = require('../config/db');

exports.createStory = (userId, mediaUrl, mediaType) => {
  return pool.query(
    `INSERT INTO stories (user_id, media_url, media_type)
     VALUES ($1, $2, $3)
     RETURNING *`,
    [userId, mediaUrl, mediaType]
  );
};

exports.getStories = () => {
  return pool.query(
    `SELECT stories.*, users.email, users.username, users.profile_pic
     FROM stories
     JOIN users ON users.id = stories.user_id
     WHERE stories.created_at > NOW() - INTERVAL '24 hours'
     ORDER BY stories.created_at DESC`
  );
};

exports.deleteExpiredStories = () => {
  // For the demo request, we'll keep it as 1 minute as requested
  return pool.query(
    `DELETE FROM stories WHERE created_at < NOW() - INTERVAL '1 minute'`
  );
};
