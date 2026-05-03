const { pool } = require('../config/db');

// create notification
exports.createNotification = (userId, fromUserId, type, postId, message) => {
  return pool.query(
    `
    INSERT INTO notifications (user_id, from_user_id, type, post_id, message)
    VALUES ($1, $2, $3, $4, $5)
    RETURNING *
    `,
    [userId, fromUserId, type, postId, message]
  );
};

// get notifications
exports.getNotifications = (userId) => {
  return pool.query(
    `
    SELECT * FROM notifications
    WHERE user_id = $1
    ORDER BY created_at DESC
    `,
    [userId]
  );
};